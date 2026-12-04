import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../demos/attendance_demo.dart';
import '../demos/candlestick_demo.dart';
import '../demos/landings_demo.dart';
import '../demos/quote_demo.dart';
import '../widgets/app_button.dart';
import '../widgets/cursor.dart';
import '../widgets/reveal.dart';
import '../widgets/scroll_activity.dart';
import '../widgets/section_header.dart';
import '../widgets/tilt_card.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final demos = s.demos;
    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(index: SiteConfig.sectionIndex(2), title: s.projectsTitle),
          SizedBox(height: fluid(context, 24, 40)),
          Reveal(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Text(s.projectsIntro, style: AppType.body(context, size: 18)),
            ),
          ),
          SizedBox(height: fluid(context, 12, 32)),
          for (var i = 0; i < demos.length; i++) _DemoRow(index: i, demo: demos[i]),
          Container(height: 1, color: palette.line),
        ],
      ),
    );
  }
}

class _DemoRow extends StatefulWidget {
  const _DemoRow({required this.index, required this.demo});

  final int index;
  final DemoData demo;

  @override
  State<_DemoRow> createState() => _DemoRowState();
}

class _DemoRowState extends State<_DemoRow> with HoverGate<_DemoRow> {
  bool _focus = false;

  void _open() => showDemo(context, widget.demo.kind);

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final demo = widget.demo;
    final wide = Layout.width(context) >= 900;
    final active = hovered || _focus;
    final number = (widget.index + 1).toString().padLeft(2, '0');

    final preview = CursorTarget(
      kind: CursorKind.view,
      label: s.cursorView,
      child: FocusableActionDetector(
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (value) => setState(() => _focus = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _open();
              return null;
            },
          ),
        },
        child: Semantics(
          button: true,
          label: '${s.openDemo}: ${demo.title}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _open,
            child: ExcludeSemantics(
              child: MaskReveal(
                child: TiltCard(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _focus ? palette.accentText : palette.line,
                        width: _focus ? 2 : 1,
                      ),
                      color: palette.surface,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                fluid(context, 14, 30),
                                fluid(context, 50, 58),
                                fluid(context, 14, 30),
                                fluid(context, 14, 30),
                              ),
                              child: AnimatedScale(
                                scale: active ? 1.04 : 1,
                                duration: const Duration(milliseconds: 900),
                                curve: Curves.easeOutCubic,
                                child: switch (demo.kind) {
                                  DemoKind.candlestick => const CandlePreview(),
                                  DemoKind.quote => const QuotePreview(),
                                  DemoKind.attendance => const AttendancePreview(),
                                  DemoKind.landings => const LandingsPreview(),
                                },
                              ),
                            ),
                            Positioned(
                              top: 16,
                              left: 16,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: palette.background,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  child: Text(
                                    number,
                                    style: AppType.label(context, color: palette.ink),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Reveal(
          child: Text(
            '${demo.category} · ${demo.year}'.toUpperCase(),
            style: AppType.label(context, color: palette.accentText),
          ),
        ),
        const SizedBox(height: 12),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: AppType.display(
              context,
              fluid(context, 28, 44),
              color: active ? palette.accentText : palette.ink,
              height: 1.05,
            ),
            child: Text(demo.title),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          delay: const Duration(milliseconds: 160),
          child: Text(demo.description, style: AppType.body(context)),
        ),
        const SizedBox(height: 16),
        Reveal(
          delay: const Duration(milliseconds: 220),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final tag in demo.tags) _Tag(label: tag)],
          ),
        ),
        const SizedBox(height: 22),
        Reveal(
          delay: const Duration(milliseconds: 280),
          child: AppButton(label: s.openDemo, onPressed: _open),
        ),
      ],
    );

    final Widget body;
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 6, child: preview),
          SizedBox(width: fluid(context, 40, 88)),
          Expanded(flex: 5, child: details),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [preview, SizedBox(height: fluid(context, 20, 28)), details],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.line))),
      child: Padding(padding: EdgeInsets.symmetric(vertical: fluid(context, 24, 40)), child: body),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(label, style: AppType.body(context, size: 13, height: 1.2)),
      ),
    );
  }
}

Future<void> showDemo(BuildContext context, DemoKind kind) async {
  final s = Strings.of(context);
  final cursor = CursorScope.of(context);
  cursor.hidden.value = true;
  try {
    await _openDemo(context, s, kind);
  } finally {
    cursor.hidden.value = false;
  }
}

Future<void> _openDemo(BuildContext context, Strings s, DemoKind kind) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: s.close,
    barrierColor: Colors.black.withValues(alpha: 0.62),
    transitionDuration: const Duration(milliseconds: 520),
    pageBuilder: (context, animation, secondary) => _DemoDialog(kind: kind),
    transitionBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutExpo,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

class _DemoDialog extends StatelessWidget {
  const _DemoDialog({required this.kind});

  final DemoKind kind;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final size = MediaQuery.sizeOf(context);
    final margin = size.width >= 700 ? 24.0 : 8.0;
    final width = math.min(1180.0, size.width - margin * 2);
    final height = math.min(800.0, size.height - margin * 2);

    final Widget body;
    switch (kind) {
      case DemoKind.candlestick:
        body = const CandlestickDemo();
      case DemoKind.quote:
        body = const QuoteDemo();
      case DemoKind.attendance:
        body = const AttendanceDemo();
      case DemoKind.landings:
        body = const LandingsDemo();
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: SafeArea(
          child: Center(
            child: SizedBox(
              width: width,
              height: height,
              child: Material(
                color: palette.background,
                borderRadius: BorderRadius.circular(10),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(child: body),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Semantics(
                        button: true,
                        label: s.close,
                        child: CursorTarget(
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: ExcludeSemantics(
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: palette.background,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: palette.line),
                                  ),
                                  child: Icon(Icons.close_rounded, color: palette.ink),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
