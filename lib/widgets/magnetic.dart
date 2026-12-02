import 'package:flutter/material.dart';

import 'scroll_activity.dart';

class Magnetic extends StatefulWidget {
  const Magnetic({super.key, required this.child, this.strength = 0.25});

  final Widget child;
  final double strength;

  @override
  State<Magnetic> createState() => _MagneticState();
}

class _MagneticState extends State<Magnetic> {
  Offset _offset = Offset.zero;
  int _token = 0;

  void _onHover(PointerEvent event) {
    _token++;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final size = box.size;
    final local = box.globalToLocal(event.position);
    final dx = (local.dx - size.width / 2) / size.width;
    final dy = (local.dy - size.height / 2) / size.height;
    setState(() => _offset = Offset(dx * widget.strength, dy * widget.strength * 1.4));
  }

  void _reset(PointerEvent event) {
    final token = ++_token;
    PageScroll.whenIdle(() {
      if (!mounted || token != _token) return;
      setState(() => _offset = Offset.zero);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return MouseRegion(
      onHover: _onHover,
      onExit: _reset,
      child: AnimatedSlide(
        offset: _offset,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
