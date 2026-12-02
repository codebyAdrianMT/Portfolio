import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/links.dart';
import '../core/theme.dart';
import '../widgets/cursor.dart';
import '../widgets/reveal.dart';
import '../widgets/scroll_activity.dart';
import '../widgets/section_header.dart';

class CredentialsSection extends StatelessWidget {
  const CredentialsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final items = s.credentials;
    final width = Layout.width(context);
    final columns = width >= 1000 ? 3 : (width >= 640 ? 2 : 1);
    final gap = fluid(context, 16, 28);

    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(index: SiteConfig.sectionIndex(5), title: s.credentialsTitle),
          SizedBox(height: fluid(context, 32, 64)),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth =
                  ((constraints.maxWidth - gap * (columns - 1)) / columns).floorToDouble();
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < items.length; i++)
                    SizedBox(
                      width: itemWidth,
                      child: Reveal(
                        delay: Duration(milliseconds: 80 * (i % columns)),
                        child: _CredentialCard(data: items[i]),
                      ),
                    ),
                ],
              );
            },
          ),
          SizedBox(height: fluid(context, 48, 80)),
          Reveal(
            child: Text(
              s.otherCourses.toUpperCase(),
              style: AppType.label(context, color: context.palette.muted),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < SiteContent.courses.length; i++)
            _CourseRow(data: SiteContent.courses[i], index: i),
          Container(height: 1, color: context.palette.line),
        ],
      ),
    );
  }
}

class _CourseRow extends StatefulWidget {
  const _CourseRow({required this.data, required this.index});

  final CredentialData data;
  final int index;

  @override
  State<_CourseRow> createState() => _CourseRowState();
}

class _CourseRowState extends State<_CourseRow> with HoverGate<_CourseRow> {
  bool _focus = false;

  void _open() {
    final url = widget.data.url;
    if (url != null) openUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final data = widget.data;
    final linked = data.url != null;
    final active = (hovered || _focus) && linked;
    final wide = Layout.width(context) >= 760;

    final title = AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 300),
      style: AppType.display(
        context,
        fluid(context, 17, 22),
        color: active ? palette.accentText : palette.ink,
      ),
      child: Text(data.title),
    );
    final issuer = Text(data.issuer, style: AppType.body(context, size: 14));
    final date = Text(data.year, style: AppType.label(context, color: palette.muted));

    final Widget trailing;
    if (linked) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: AppType.label(
              context,
              color: active ? palette.accentText : palette.muted,
              size: 12,
            ),
            child: Text(s.credentialView.toUpperCase()),
          ),
          const SizedBox(width: 8),
          AnimatedSlide(
            offset: active ? const Offset(0.2, -0.2) : Offset.zero,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: Icon(
              Icons.arrow_outward_rounded,
              size: 16,
              color: active ? palette.accentText : palette.muted,
            ),
          ),
        ],
      );
    } else {
      trailing = Text(
        '${s.credentialId} ${data.id ?? ''}',
        style: AppType.label(context, color: palette.muted, size: 12),
      );
    }

    final Widget body;
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, const SizedBox(height: 4), issuer],
            ),
          ),
          SizedBox(width: 120, child: date),
          Expanded(flex: 3, child: Align(alignment: Alignment.centerRight, child: trailing)),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: 4),
          issuer,
          const SizedBox(height: 12),
          Row(children: [date, const Spacer(), trailing]),
        ],
      );
    }

    final row = DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.line))),
      child: Padding(padding: EdgeInsets.symmetric(vertical: fluid(context, 18, 24)), child: body),
    );

    final content = Reveal(delay: Duration(milliseconds: 60 * widget.index), child: row);

    if (!linked) return content;

    return CursorTarget(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _open();
              return null;
            },
          ),
        },
        child: Semantics(
          link: true,
          label: '${data.title}. ${data.issuer}. ${s.credentialView}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _open,
            child: ExcludeSemantics(child: content),
          ),
        ),
      ),
    );
  }
}

class _CredentialCard extends StatefulWidget {
  const _CredentialCard({required this.data});

  final CredentialData data;

  @override
  State<_CredentialCard> createState() => _CredentialCardState();
}

class _CredentialCardState extends State<_CredentialCard> with HoverGate<_CredentialCard> {
  bool _focus = false;

  void _open() {
    final url = widget.data.url;
    if (url != null) openUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final data = widget.data;
    final linked = data.url != null;
    final active = (hovered || _focus) && linked;
    final degree = data.kind == CredentialKind.degree;
    final progress = data.kind == CredentialKind.inProgress;
    final chipLabel = switch (data.kind) {
      CredentialKind.degree => s.credentialDegree,
      CredentialKind.certificate => s.credentialCertificate,
      CredentialKind.inProgress => s.credentialInProgress,
    };
    final chipColor = degree ? palette.onAccent : (progress ? palette.accentText : palette.muted);
    final chipBorder = degree ? palette.accent : (progress ? palette.accentText : palette.line);

    final chip = DecoratedBox(
      decoration: BoxDecoration(
        color: degree ? palette.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: chipBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          chipLabel.toUpperCase(),
          style: AppType.label(context, color: chipColor, size: 11),
        ),
      ),
    );

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      constraints: const BoxConstraints(minHeight: 210),
      padding: EdgeInsets.all(fluid(context, 22, 30)),
      decoration: BoxDecoration(
        color: active ? palette.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: active ? palette.accentText : palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              chip,
              const Spacer(),
              if (data.year.isNotEmpty)
                Text(data.year, style: AppType.label(context, color: palette.ink)),
            ],
          ),
          SizedBox(height: fluid(context, 28, 44)),
          Text(data.title, style: AppType.display(context, fluid(context, 21, 27))),
          const SizedBox(height: 8),
          Text(data.issuer, style: AppType.body(context, size: 15)),
          if (linked) ...[
            const SizedBox(height: 22),
            Row(
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: AppType.label(
                    context,
                    color: active ? palette.accentText : palette.muted,
                    size: 12,
                  ),
                  child: Text(s.credentialView.toUpperCase()),
                ),
                const SizedBox(width: 8),
                AnimatedSlide(
                  offset: active ? const Offset(0.2, -0.2) : Offset.zero,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  child: Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: active ? palette.accentText : palette.muted,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    if (!linked) return card;

    return CursorTarget(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _open();
              return null;
            },
          ),
        },
        child: Semantics(
          link: true,
          label: '${data.title}. ${data.issuer}. ${s.credentialView}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _open,
            child: ExcludeSemantics(child: card),
          ),
        ),
      ),
    );
  }
}
