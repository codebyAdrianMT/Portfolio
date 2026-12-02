import 'package:flutter/material.dart';

import 'scroll_activity.dart';

class TiltCard extends StatefulWidget {
  const TiltCard({super.key, required this.child, this.maxAngle = 0.07});

  final Widget child;
  final double maxAngle;

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  Offset _tilt = Offset.zero;
  bool _active = false;
  int _token = 0;

  void _onHover(PointerEvent event) {
    _token++;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final size = box.size;
    final local = box.globalToLocal(event.position);
    final nx = ((local.dx / size.width) - 0.5) * 2;
    final ny = ((local.dy / size.height) - 0.5) * 2;
    setState(() {
      _active = true;
      _tilt = Offset(nx.clamp(-1.0, 1.0), ny.clamp(-1.0, 1.0));
    });
  }

  void _onExit(PointerEvent event) {
    final token = ++_token;
    PageScroll.whenIdle(() {
      if (!mounted || token != _token) return;
      setState(() {
        _active = false;
        _tilt = Offset.zero;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return MouseRegion(
      onHover: _onHover,
      onExit: _onExit,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: _tilt),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          final matrix =
              Matrix4.identity()
                ..setEntry(3, 2, 0.0008)
                ..rotateX(-value.dy * widget.maxAngle)
                ..rotateY(value.dx * widget.maxAngle);
          return Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: AnimatedScale(
              scale: _active ? 1.015 : 1,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
