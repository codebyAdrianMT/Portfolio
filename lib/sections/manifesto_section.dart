import 'package:flutter/material.dart';

import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/reveal.dart';
import '../widgets/scroll_fill_text.dart';

class ManifestoSection extends StatelessWidget {
  const ManifestoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final size = fluid(context, 30, 84);
    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                  child: const SizedBox(width: 8, height: 8),
                ),
                const SizedBox(width: 12),
                Text(s.manifestoLabel.toUpperCase(), style: AppType.label(context)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          ScrollFillText(
            text: s.manifestoText,
            style: AppType.display(context, size, height: 1.12),
            baseColor: palette.ink.withValues(alpha: 0.16),
            fillColor: palette.ink,
            highlightColor: palette.accentText,
            highlightEvery: 6,
          ),
        ],
      ),
    );
  }
}
