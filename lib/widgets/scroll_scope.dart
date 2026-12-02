import 'package:flutter/material.dart';

class ScrollScope extends InheritedWidget {
  const ScrollScope({super.key, required this.controller, required super.child});

  final ScrollController controller;

  static ScrollController of(BuildContext context) {
    return context.getInheritedWidgetOfExactType<ScrollScope>()!.controller;
  }

  static ScrollController? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<ScrollScope>()?.controller;
  }

  @override
  bool updateShouldNotify(ScrollScope oldWidget) => controller != oldWidget.controller;
}

class Parallax extends StatefulWidget {
  const Parallax({super.key, required this.child, this.strength = 0.1, this.scale = 1.3});

  final Widget child;
  final double strength;
  final double scale;

  @override
  State<Parallax> createState() => _ParallaxState();
}

class _ParallaxState extends State<Parallax> {
  final GlobalKey _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return ClipRect(child: widget.child);
    }
    final controller = ScrollScope.of(context);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    return ClipRect(
      key: _key,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          var dy = 0.0;
          final box = _key.currentContext?.findRenderObject() as RenderBox?;
          if (box != null && box.attached && box.hasSize) {
            final center = box.localToGlobal(Offset(0, box.size.height / 2)).dy;
            dy = (center - viewportHeight / 2) * -widget.strength;
          }
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: widget.scale, child: child),
          );
        },
        child: widget.child,
      ),
    );
  }
}
