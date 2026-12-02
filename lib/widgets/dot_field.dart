import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'cursor.dart';
import 'scroll_scope.dart';

class DotField extends StatefulWidget {
  const DotField({
    super.key,
    required this.color,
    required this.activeColor,
    this.spacing = 30,
    this.reach = 210,
    this.repaintOnScroll = false,
  });

  final Color color;
  final Color activeColor;
  final double spacing;
  final double reach;
  final bool repaintOnScroll;

  @override
  State<DotField> createState() => _DotFieldState();
}

class _DotFieldState extends State<DotField> with SingleTickerProviderStateMixin {
  final GlobalKey _paintKey = GlobalKey();
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_onTick);
  CursorController? _cursor;
  ScrollController? _scroll;
  Offset? _target;
  Offset _position = Offset.zero;
  double _strength = 0;
  Duration _last = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cursor = CursorScope.of(context);
    if (!identical(cursor, _cursor)) {
      _cursor?.position.removeListener(_onPointer);
      _cursor = cursor..position.addListener(_onPointer);
    }
    final scroll = widget.repaintOnScroll ? ScrollScope.maybeOf(context) : null;
    if (!identical(scroll, _scroll)) {
      _scroll?.removeListener(_onScroll);
      _scroll = scroll?..addListener(_onScroll);
    }
  }

  @override
  void didUpdateWidget(DotField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repaintOnScroll != widget.repaintOnScroll) {
      _scroll?.removeListener(_onScroll);
      _scroll = widget.repaintOnScroll ? ScrollScope.maybeOf(context) : null;
      _scroll?.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _cursor?.position.removeListener(_onPointer);
    _scroll?.removeListener(_onScroll);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _onPointer() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final next = _cursor?.position.value;
    if (next != null && _target == null && _strength < 0.02) _position = next;
    _target = next;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onScroll() {
    final box = _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final viewport = MediaQuery.sizeOf(context).height;
    if (top > viewport || top + box.size.height < 0) return;
    _frame.value++;
  }

  void _onTick(Duration elapsed) {
    final dt =
        _last == Duration.zero
            ? 0.016
            : ((elapsed - _last).inMicroseconds / 1000000).clamp(0.0, 0.05).toDouble();
    _last = elapsed;
    final target = _target;
    if (target != null) {
      _position = Offset.lerp(_position, target, 1 - math.exp(-dt * 16))!;
      _strength += (1 - _strength) * (1 - math.exp(-dt * 9));
      if ((target - _position).distance < 0.25 && 1 - _strength < 0.004) {
        _position = target;
        _strength = 1;
        _ticker.stop();
      }
    } else {
      _strength += (0 - _strength) * (1 - math.exp(-dt * 6));
      if (_strength < 0.004) {
        _strength = 0;
        _ticker.stop();
      }
    }
    _frame.value++;
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: CustomPaint(
          key: _paintKey,
          size: Size.infinite,
          painter: _DotPainter(
            state: this,
            color: widget.color,
            activeColor: widget.activeColor,
            spacing: widget.spacing,
            reach: widget.reach,
            repaint: _frame,
          ),
        ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.state,
    required this.color,
    required this.activeColor,
    required this.spacing,
    required this.reach,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final _DotFieldState state;
  final Color color;
  final Color activeColor;
  final double spacing;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) {
    final box = state._paintKey.currentContext?.findRenderObject() as RenderBox?;
    var origin = Offset.zero;
    if (box != null && box.attached && box.hasSize) origin = box.localToGlobal(Offset.zero);

    final strength = state._strength;
    final pointer = state._position - origin;
    final reachSquared = reach * reach;
    const baseRadius = 1.15;
    final grow = spacing * 0.2;

    final firstColumn = (origin.dx / spacing).floor();
    final lastColumn = ((origin.dx + size.width) / spacing).floor();
    final firstRow = (origin.dy / spacing).floor();
    final lastRow = ((origin.dy + size.height) / spacing).floor();
    final capacity = (lastColumn - firstColumn + 1) * (lastRow - firstRow + 1) * 2;
    final far = Float32List(capacity);
    var count = 0;

    final nearPaint = Paint()..isAntiAlias = true;

    for (var row = firstRow; row <= lastRow; row++) {
      final y = (row + 0.5) * spacing - origin.dy;
      for (var column = firstColumn; column <= lastColumn; column++) {
        final x = (column + 0.5) * spacing - origin.dx;
        if (strength > 0.004) {
          final dx = x - pointer.dx;
          final dy = y - pointer.dy;
          final distanceSquared = dx * dx + dy * dy;
          if (distanceSquared < reachSquared) {
            final distance = math.sqrt(distanceSquared);
            final t = 1 - distance / reach;
            final f = t * t * (3 - 2 * t) * strength;
            final push = f * spacing * 0.34;
            final nx = distance > 0.001 ? dx / distance : 0.0;
            final ny = distance > 0.001 ? dy / distance : 0.0;
            nearPaint.color = Color.lerp(color, activeColor, math.min(1.0, f * 1.4))!;
            canvas.drawCircle(
              Offset(x + nx * push, y + ny * push),
              baseRadius + f * grow,
              nearPaint,
            );
            continue;
          }
        }
        far[count++] = x;
        far[count++] = y;
      }
    }

    if (count > 0) {
      final farPaint =
          Paint()
            ..color = color
            ..strokeWidth = baseRadius * 2
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true;
      canvas.drawRawPoints(ui.PointMode.points, Float32List.sublistView(far, 0, count), farPaint);
    }
  }

  @override
  bool shouldRepaint(_DotPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.spacing != spacing ||
        oldDelegate.reach != reach;
  }
}
