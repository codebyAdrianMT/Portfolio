import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_controller.dart';
import '../core/theme.dart';
import 'cursor.dart';
import 'scroll_activity.dart';
import 'scroll_scope.dart';

class RotatingBadge extends StatefulWidget {
  const RotatingBadge({
    super.key,
    required this.text,
    required this.size,
    required this.onPressed,
    required this.semanticLabel,
  });

  final String text;
  final double size;
  final VoidCallback onPressed;
  final String semanticLabel;

  @override
  State<RotatingBadge> createState() => _RotatingBadgeState();
}

class _RotatingBadgeState extends State<RotatingBadge> with HoverGate<RotatingBadge> {
  bool get _hover => hovered;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final scroll = ScrollScope.maybeOf(context);
    final gate = AppScope.read(context).introDone;
    final active = _hover || _focus;

    return ValueListenableBuilder<bool>(
      valueListenable: gate,
      builder: (context, open, _) {
        return AnimatedScale(
          scale: open ? 1 : 0,
          duration: const Duration(milliseconds: 1200),
          curve: Curves.elasticOut,
          child: CursorTarget(
            child: FocusableActionDetector(
              mouseCursor: SystemMouseCursors.click,
              onShowHoverHighlight: setHover,
              onShowFocusHighlight: (v) => setState(() => _focus = v),
              actions: {
                ActivateIntent: CallbackAction<ActivateIntent>(
                  onInvoke: (_) {
                    widget.onPressed();
                    return null;
                  },
                ),
              },
              child: Semantics(
                button: true,
                label: widget.semanticLabel,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onPressed,
                  child: ExcludeSemantics(
                    child: AnimatedScale(
                      scale: active ? 1.08 : 1,
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutBack,
                      child: SizedBox(
                        width: widget.size,
                        height: widget.size,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                              width: active ? widget.size : widget.size * 0.56,
                              height: active ? widget.size : widget.size * 0.56,
                              decoration: BoxDecoration(
                                color: active ? palette.accent : palette.ink,
                                shape: BoxShape.circle,
                              ),
                            ),
                            AnimatedRotation(
                              turns: active ? 0.5 : 0,
                              duration: const Duration(milliseconds: 1100),
                              curve: Curves.easeOutCubic,
                              child: AnimatedBuilder(
                                animation: scroll ?? const AlwaysStoppedAnimation<double>(0),
                                builder: (context, _) {
                                  final offset =
                                      (scroll != null && scroll.hasClients) ? scroll.offset : 0.0;
                                  return Transform.rotate(
                                    angle: offset * 0.004,
                                    child: CustomPaint(
                                      size: Size.square(widget.size),
                                      painter: _RingTextPainter(
                                        text: widget.text,
                                        color: active ? palette.onAccent : palette.ink,
                                        fontSize: widget.size * 0.085,
                                        style: AppType.label(context, size: widget.size * 0.085),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            AnimatedRotation(
                              turns: active ? 0.125 : 0,
                              duration: const Duration(milliseconds: 450),
                              curve: Curves.easeOutBack,
                              child: Icon(
                                Icons.arrow_downward_rounded,
                                size: widget.size * 0.22,
                                color: active ? palette.onAccent : palette.background,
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
          ),
        );
      },
    );
  }
}

class _RingTextPainter extends CustomPainter {
  _RingTextPainter({
    required this.text,
    required this.color,
    required this.fontSize,
    required this.style,
  });

  final String text;
  final Color color;
  final double fontSize;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final base = '${text.toUpperCase()}  •  ';
    final radius = size.width / 2 - fontSize * 1.1;
    final circumference = 2 * math.pi * radius;
    final fit = (circumference / (fontSize * 0.95)).floor();
    final repeats = math.max(1, (fit / base.length).round());
    final chars = (base * repeats).split('');
    final step = 2 * math.pi / chars.length;
    final center = size.center(Offset.zero);

    for (var i = 0; i < chars.length; i++) {
      final painter = TextPainter(
        text: TextSpan(text: chars[i], style: style.copyWith(color: color, letterSpacing: 0)),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(step * i);
      canvas.translate(-painter.width / 2, -radius - painter.height / 2);
      painter.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RingTextPainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.color != color ||
        oldDelegate.fontSize != fontSize;
  }
}
