import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/app_image.dart';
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
    final projects = SiteContent.projects;
    final desktop = Layout.width(context) >= 640;
    final gap = fluid(context, 36, 72);
    final columnGap = fluid(context, 20, 72);
    final stagger = fluid(context, 40, 100);

    Widget card(int i) => ProjectCard(project: projects[i], index: i);

    final Widget grid;
    if (desktop) {
      grid = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Column(children: [card(0), SizedBox(height: gap), card(2)])),
          SizedBox(width: columnGap),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: stagger),
              child: Column(children: [card(1), SizedBox(height: gap), card(3)]),
            ),
          ),
        ],
      );
    } else {
      grid = Column(
        children: [
          for (var i = 0; i < projects.length; i++) ...[
            card(i),
            if (i != projects.length - 1) SizedBox(height: gap),
          ],
        ],
      );
    }

    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(index: '02', title: s.projectsTitle),
          SizedBox(height: fluid(context, 40, 80)),
          grid,
        ],
      ),
    );
  }
}

class ProjectCard extends StatefulWidget {
  const ProjectCard({super.key, required this.project, required this.index});

  final ProjectData project;
  final int index;

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> with HoverGate<ProjectCard> {
  bool get _hover => hovered;
  bool _focus = false;

  bool get _touch => const {
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.fuchsia,
  }.contains(defaultTargetPlatform);

  static List<double> _saturation(double s) {
    return <double>[
      0.213 + 0.787 * s,
      0.715 - 0.715 * s,
      0.072 - 0.072 * s,
      0,
      0,
      0.213 - 0.213 * s,
      0.715 + 0.285 * s,
      0.072 - 0.072 * s,
      0,
      0,
      0.213 - 0.213 * s,
      0.715 - 0.715 * s,
      0.072 + 0.928 * s,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final project = widget.project;
    final active = _hover || _focus;
    final number = (widget.index + 1).toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CursorTarget(
          kind: CursorKind.view,
          label: s.cursorView,
          child: FocusableActionDetector(
            onShowHoverHighlight: setHover,
            onShowFocusHighlight: (v) => setState(() => _focus = v),
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  showProjectDialog(context, project);
                  return null;
                },
              ),
            },
            child: Semantics(
              button: true,
              label: '${s.viewProject}: ${project.title}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showProjectDialog(context, project),
                child: ExcludeSemantics(
                  child: MaskReveal(
                    child: TiltCard(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _focus ? palette.accentText : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LayoutBuilder(
                            builder:
                                (context, constraints) => SizedBox(
                                  width: constraints.maxWidth,
                                  height: math.min(
                                    constraints.maxWidth * 0.8,
                                    (Layout.height(context) * 0.4).clamp(190.0, 340.0).toDouble(),
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      AnimatedScale(
                                        scale: active ? 1.07 : 1,
                                        duration: const Duration(milliseconds: 900),
                                        curve: Curves.easeOutCubic,
                                        child: TweenAnimationBuilder<double>(
                                          tween: Tween<double>(
                                            end: (active || _touch) ? 1.0 : 0.08,
                                          ),
                                          duration: const Duration(milliseconds: 700),
                                          curve: Curves.easeOutCubic,
                                          builder:
                                              (context, value, child) => ColorFiltered(
                                                colorFilter: ColorFilter.matrix(_saturation(value)),
                                                child: child,
                                              ),
                                          child: AppImage(project.image),
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 500),
                                          color: Colors.black.withValues(alpha: active ? 0.18 : 0),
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
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 7,
                                            ),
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
          ),
        ),
        const SizedBox(height: 20),
        Reveal(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 300),
                  style: AppType.display(
                    context,
                    fluid(context, 22, 30),
                    color: active ? palette.accentText : palette.ink,
                  ),
                  child: Text(project.title),
                ),
              ),
              Text(project.year, style: AppType.label(context)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Reveal(
          delay: const Duration(milliseconds: 100),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final tag in project.tags) _Tag(label: tag)],
          ),
        ),
      ],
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

Future<void> showProjectDialog(BuildContext context, ProjectData project) {
  final s = Strings.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: s.close,
    barrierColor: Colors.black.withValues(alpha: 0.62),
    transitionDuration: const Duration(milliseconds: 520),
    pageBuilder: (context, animation, secondary) => _ProjectDialog(project: project),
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

class _ProjectDialog extends StatelessWidget {
  const _ProjectDialog({required this.project});

  final ProjectData project;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 860;

    final details = Padding(
      padding: EdgeInsets.all(wide ? 44 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            project.category.toUpperCase(),
            style: AppType.label(context, color: palette.accentText),
          ),
          const SizedBox(height: 16),
          Text(project.title, style: AppType.display(context, wide ? 56 : 40)),
          const SizedBox(height: 24),
          Text(project.description, style: AppType.body(context)),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(child: _Meta(label: s.year, value: project.year)),
              Expanded(child: _Meta(label: s.category, value: project.category)),
            ],
          ),
          const SizedBox(height: 28),
          Text(s.technologies.toUpperCase(), style: AppType.label(context)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final tag in project.tags) _Tag(label: tag)],
          ),
        ],
      ),
    );

    final image = AspectRatio(aspectRatio: 4 / 5, child: AppImage(project.image));

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 1040, maxHeight: size.height * 0.92),
            child: Material(
              color: palette.background,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    child:
                        wide
                            ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: image),
                                Expanded(flex: 6, child: details),
                              ],
                            )
                            : Column(children: [image, details]),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Semantics(
                      button: true,
                      label: s.close,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: AppType.label(context)),
        const SizedBox(height: 6),
        Text(value, style: AppType.display(context, 22)),
      ],
    );
  }
}
