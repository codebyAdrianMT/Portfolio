import 'package:flutter/material.dart';

import '../core/i18n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/marquee.dart';
import '../widgets/spin_star.dart';

class AvailabilityBand extends StatelessWidget {
  const AvailabilityBand({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final size = fluid(context, 52, 150);
    final width = Layout.width(context);
    final bandHeight = size * 1.5;

    return ClipRect(
      child: SizedBox(
        height: bandHeight + size * 0.9,
        child: OverflowBox(
          minWidth: width * 1.2,
          maxWidth: width * 1.2,
          child: Transform.rotate(
            angle: -0.022,
            child: ColoredBox(
              color: palette.accent,
              child: Center(
                child: Marquee(
                  height: bandHeight,
                  itemCount: 1,
                  scrollFactor: 0.9,
                  itemBuilder:
                      (context, index) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: size * 0.4),
                            child: Center(
                              child: Text(
                                s.bandText,
                                style: AppType.display(context, size, color: palette.onAccent),
                              ),
                            ),
                          ),
                          Center(
                            child: SpinStar(
                              size: size * 0.6,
                              color: palette.onAccent,
                              waitForIntro: false,
                              scrollFactor: 0.006,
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
    );
  }
}
