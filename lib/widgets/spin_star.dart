import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_controller.dart';
import 'scroll_activity.dart';
import 'scroll_scope.dart';

class SpinStar extends StatefulWidget {
  const SpinStar({
    super.key,
    required this.size,
    required this.color,
    this.points = 8,
    this.waitForIntro = true,
    this.scrollFactor = 0.004,
  });

  final double size;
  final Color color;
  final int points;
  final bool waitForIntro;
  final double scrollFactor;

  @override
  State<SpinStar> createState() => _SpinStarState();
}

class _SpinStarState extends State<SpinStar> with HoverGate<SpinStar> {
  final ValueNotifier<bool> _alwaysOpen = ValueNotifier<bool>(true);
  ValueNotifier<bool>? _gate;
  bool get _hover => hovered;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _gate ??= AppScope.read(context).introDone;
  }

  @override
  void dispose() {
    _alwaysOpen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scroll = ScrollScope.maybeOf(context);
    final gate = widget.waitForIntro ? _gate! : _alwaysOpen;
    return MouseRegion(
      onEnter: (_) => setHover(true),
      onExit: (_) => setHover(false),
      child: ValueListenableBuilder<bool>(
        valueListenable: gate,
        builder: (context, open, _) {
          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: open ? 1 : 0),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutBack,
            builder: (context, grow, _) {
              return AnimatedRotation(
                turns: _hover ? 0.25 : 0,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                child: AnimatedBuilder(
                  animation: scroll ?? const AlwaysStoppedAnimation<double>(0),
                  builder: (context, _) {
                    final offset = (scroll != null && scroll.hasClients) ? scroll.offset : 0.0;
                    return SizedBox(
                      width: widget.size,
                      height: widget.size,
                      child: Transform.scale(
                        scale: grow.clamp(0.0, 1.3),
                        child: Transform.rotate(
                          angle: offset * widget.scrollFactor,
                          child: CustomPaint(
                            painter: _StarPainter(color: widget.color, points: widget.points),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({required this.color, required this.points});

  final Color color;
  final int points;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final inner = outer * 0.52;
    final path = Path();
    final total = points * 2;
    for (var i = 0; i < total; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / points;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.points != points;
  }
}
