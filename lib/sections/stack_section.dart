import 'package:flutter/material.dart';

import '../core/content.dart';
import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/marquee.dart';
import '../widgets/reveal.dart';

class StackSection extends StatelessWidget {
  const StackSection({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final size = fluid(context, 52, 150);
    final words = [...SiteContent.stack.take(8), s.aiName, ...SiteContent.stack.skip(8)];

    Widget row({required bool reverse, required bool outlineFirst}) {
      return Marquee(
        height: size * 1.3,
        itemCount: words.length,
        reverse: reverse,
        scrollFactor: 0.55,
        itemBuilder: (context, index) {
          final outlined = (index.isEven) == outlineFirst;
          return Row(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.35),
                child: Text(
                  words[index],
                  style: outlined ? AppType.outline(context, size) : AppType.display(context, size),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                child: SizedBox(width: size * 0.14, height: size * 0.14),
              ),
            ],
          );
        },
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: Layout.sectionGap(context) * 0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionFrame(
            top: 0,
            child: Reveal(
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                    child: const SizedBox(width: 8, height: 8),
                  ),
                  const SizedBox(width: 12),
                  Text(s.stackTitle.toUpperCase(), style: AppType.label(context)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.symmetric(horizontal: BorderSide(color: palette.line)),
            ),
            child: Column(
              children: [
                row(reverse: false, outlineFirst: false),
                row(reverse: true, outlineFirst: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
