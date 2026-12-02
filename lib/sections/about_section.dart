import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_image.dart';
import '../widgets/counter.dart';
import '../widgets/reveal.dart';
import '../widgets/scroll_scope.dart';
import '../widgets/section_header.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.onContact});

  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final wide = Layout.width(context) >= 900;

    final photo = MaskReveal(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: const AspectRatio(
          aspectRatio: 4 / 5,
          child: Parallax(
            strength: 0.06,
            scale: 1.15,
            child: AppImage(
              Media.about,
              alignment: Alignment(0, -0.75),
              semanticLabel: SiteConfig.name,
            ),
          ),
        ),
      ),
    );

    final statLabels = [s.statCoding, s.statProjects, s.statResponse, s.statLanguages];
    final stats = LayoutBuilder(
      builder: (context, constraints) {
        const gap = 28.0;
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        final itemWidth = ((constraints.maxWidth - gap * (columns - 1)) / columns).floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: 32,
          children: [
            for (var i = 0; i < SiteContent.stats.length; i++)
              Reveal(
                delay: Duration(milliseconds: 100 * i),
                child: SizedBox(
                  width: itemWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Counter(
                          value: SiteContent.stats[i].value,
                          suffix: SiteContent.stats[i].suffix,
                          style: AppType.display(context, fluid(context, 48, 76)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(statLabels[i], style: AppType.body(context, size: 14, height: 1.3)),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WordReveal(
          s.aboutHeadline,
          style: AppType.display(context, fluid(context, 32, 64), height: 1.0),
        ),
        const SizedBox(height: 28),
        Reveal(
          child: Text(
            s.aboutParagraph1,
            style: AppType.body(context, size: fluid(context, 16, 19)),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          delay: const Duration(milliseconds: 100),
          child: Text(
            s.aboutParagraph2,
            style: AppType.body(context, size: fluid(context, 16, 19)),
          ),
        ),
        const SizedBox(height: 44),
        stats,
        const SizedBox(height: 44),
        Reveal(child: AppButton(label: s.letsTalk, onPressed: onContact)),
      ],
    );

    return SectionFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(index: '01', title: s.aboutTitle),
          SizedBox(height: fluid(context, 40, 80)),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: photo),
                SizedBox(width: fluid(context, 40, 96)),
                Expanded(flex: 6, child: text),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: photo),
                const SizedBox(height: 40),
                text,
              ],
            ),
          SizedBox(height: Layout.sectionGap(context) * 0.2),
          DecoratedBox(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.line))),
            child: const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
