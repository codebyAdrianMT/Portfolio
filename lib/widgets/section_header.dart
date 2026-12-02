import 'package:flutter/material.dart';

import '../core/layout.dart';
import '../core/theme.dart';
import 'reveal.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.index,
    required this.title,
    this.color,
    this.lineColor,
  });

  final String index;
  final String title;
  final Color? color;
  final Color? lineColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = color ?? palette.ink;
    final line = lineColor ?? palette.line;
    final size = fluid(context, 40, 112);
    final showNumber = Layout.width(context) >= 900;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          offset: const Offset(0, 0.4),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                child: const SizedBox(width: 8, height: 8),
              ),
              const SizedBox(width: 12),
              Text('($index)', style: AppType.label(context, color: color?.withValues(alpha: 0.7))),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: WordReveal(title, style: AppType.display(context, size, color: ink))),
            if (showNumber)
              Reveal(
                offset: const Offset(0, 0.3),
                duration: const Duration(milliseconds: 1200),
                child: Padding(
                  padding: const EdgeInsets.only(left: 24, bottom: 8),
                  child: Text(
                    index,
                    style: AppType.outline(
                      context,
                      size * 1.15,
                      color: ink.withValues(alpha: 0.4),
                      stroke: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 32),
        LineReveal(color: line),
      ],
    );
  }
}
