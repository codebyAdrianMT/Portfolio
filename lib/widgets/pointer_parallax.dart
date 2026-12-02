import 'package:flutter/material.dart';

import 'cursor.dart';

class PointerParallax extends StatelessWidget {
  const PointerParallax({super.key, required this.child, required this.depth});

  final Widget child;
  final double depth;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final controller = CursorScope.of(context);
    final size = MediaQuery.sizeOf(context);
    return ValueListenableBuilder<Offset?>(
      valueListenable: controller.position,
      builder: (context, position, _) {
        final target =
            position == null
                ? Offset.zero
                : Offset(
                  (position.dx / size.width - 0.5) * 2 * depth,
                  (position.dy / size.height - 0.5) * 2 * depth * 0.6,
                );
        return TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(end: target),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Transform.translate(offset: value, child: child),
          child: child,
        );
      },
    );
  }
}
