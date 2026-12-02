import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/reveal.dart';
import '../widgets/section_header.dart';

class ProcessSection extends StatelessWidget {
  const ProcessSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final steps = s.steps;
    final columns = Layout.columns(context);
    final gap = fluid(context, 24, 40);

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 56,
          children: [
            for (var i = 0; i < steps.length; i++)
              SizedBox(width: itemWidth.floorToDouble(), child: _Step(index: i, step: steps[i])),
          ],
        );
      },
    );

    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(index: SiteConfig.sectionIndex(4), title: s.processTitle),
          SizedBox(height: fluid(context, 40, 72)),
          content,
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.step});

  final int index;
  final StepData step;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final delay = Duration(milliseconds: 180 * index);
    final number = (index + 1).toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 12,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 6,
                child: LineReveal(color: palette.ink, delay: delay),
              ),
              Positioned(
                left: 0,
                top: 2,
                child: Reveal(
                  delay: delay,
                  offset: Offset.zero,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                    child: const SizedBox(width: 10, height: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Reveal(
          delay: delay,
          child: Text(number, style: AppType.outline(context, fluid(context, 64, 120))),
        ),
        const SizedBox(height: 16),
        Reveal(
          delay: delay + const Duration(milliseconds: 80),
          child: Text(step.title, style: AppType.display(context, fluid(context, 28, 40))),
        ),
        const SizedBox(height: 12),
        Reveal(
          delay: delay + const Duration(milliseconds: 160),
          child: Text(step.description, style: AppType.body(context)),
        ),
      ],
    );
  }
}
