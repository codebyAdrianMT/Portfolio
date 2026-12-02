import 'dart:math' as math;

import 'package:flutter/material.dart';

double fluid(BuildContext context, double min, double max, {double from = 360, double to = 1600}) {
  final width = MediaQuery.sizeOf(context).width;
  final t = ((width - from) / (to - from)).clamp(0.0, 1.0);
  return min + (max - min) * t;
}

class Layout {
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isMobile(BuildContext context) => width(context) < 640;

  static bool isTablet(BuildContext context) => width(context) < 1024;

  static bool isWide(BuildContext context) => width(context) >= 1024;

  static bool isXWide(BuildContext context) => width(context) >= 1440;

  static double maxWidth(BuildContext context) {
    final w = width(context);
    final t = ((w - 1440) / (1920 - 1440)).clamp(0.0, 1.0);
    return 1360 + (1680 - 1360) * t;
  }

  static double gutter(BuildContext context) {
    final w = width(context);
    if (w < 480) return 20;
    if (w < 640) return 28;
    if (w < 1024) return 40;
    if (w < 1440) return 56;
    return 72;
  }

  static double sectionGap(BuildContext context) => fluid(context, 88, 200);

  static double contentWidth(BuildContext context) {
    return math.min(width(context) - gutter(context) * 2, maxWidth(context));
  }

  static int columns(BuildContext context, {int compact = 1, int medium = 2, int wide = 4}) {
    final w = width(context);
    if (w < 640) return compact;
    if (w < 1100) return medium;
    return wide;
  }
}

class SectionFrame extends StatelessWidget {
  const SectionFrame({super.key, required this.child, this.top, this.bottom});

  final Widget child;
  final double? top;
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    final gap = Layout.sectionGap(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Layout.gutter(context),
        top ?? gap,
        Layout.gutter(context),
        bottom ?? 0,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Layout.maxWidth(context)),
          child: child,
        ),
      ),
    );
  }
}
