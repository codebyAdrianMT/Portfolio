import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'cursor.dart';
import 'scroll_scope.dart';

class _Ripple {
  _Ripple(this.origin);

  final Offset origin;
  double age = 0;
}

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
  static const _rippleSeconds = 1.15;
  static const _touchReachScale = 0.78;

  final GlobalKey _paintKey = GlobalKey();
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_onTick);
  final List<_Ripple> _ripples = <_Ripple>[];
  CursorController? _cursor;
  ScrollController? _scroll;
  Offset? _target;
  Offset _position = Offset.zero;
  double _strength = 0;
  double _kick = 0;
  double _wavePhase = 0;
  double _lastOffset = 0;
  bool _touchMode = false;
  Duration _last = Duration.zero;

  double get _reachScale => _touchMode ? _touchReachScale : 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cursor = CursorScope.of(context);
    if (!identical(cursor, _cursor)) {
      _detachCursor();
      _cursor =
          cursor
            ..position.addListener(_onPointer)
            ..touch.addListener(_onTouch)
            ..pulse.addListener(_onPulse);
    }
    final scroll = ScrollScope.maybeOf(context);
    if (!identical(scroll, _scroll)) {
      _scroll?.removeListener(_onScroll);
      _scroll = scroll;
      if (scroll != null) {
        scroll.addListener(_onScroll);
        _lastOffset = scroll.hasClients ? scroll.offset : 0;
      }
    }
  }

  void _detachCursor() {
    _cursor?.position.removeListener(_onPointer);
    _cursor?.touch.removeListener(_onTouch);
    _cursor?.pulse.removeListener(_onPulse);
  }

  @override
  void dispose() {
    _detachCursor();
    _scroll?.removeListener(_onScroll);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _wake() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _onPointer() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final next = _cursor?.position.value;
    if (next != null) _touchMode = false;
    if (next != null && _target == null && _strength < 0.02) _position = next;
    _target = next;
    _wake();
  }

  void _onTouch() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final next = _cursor?.touch.value;
    if (next != null) {
      _touchMode = true;
      if (_target == null && _strength < 0.02) _position = next;
    }
    _target = next;
    _wake();
  }

  void _onPulse() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final pulse = _cursor?.pulse.value;
    if (pulse == null) return;
    _touchMode = true;
    _ripples.add(_Ripple(pulse.position));
    if (_ripples.length > 4) _ripples.removeAt(0);
    _wake();
  }

  void _onScroll() {
    final controller = _scroll;
    if (controller == null || !controller.hasClients) return;
    final offset = controller.offset;
    final delta = offset - _lastOffset;
    _lastOffset = offset;
    if (_touchMode && !MediaQuery.disableAnimationsOf(context)) {
      _kick = (_kick + delta * 0.012).clamp(-1.0, 1.0).toDouble();
      _wavePhase += delta * 0.018;
      _wake();
      return;
    }
    if (!widget.repaintOnScroll) return;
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

    var pointerSettled = false;
    final target = _target;
    if (target != null) {
      _position = Offset.lerp(_position, target, 1 - math.exp(-dt * (_touchMode ? 22 : 16)))!;
      _strength += (1 - _strength) * (1 - math.exp(-dt * 9));
      if ((target - _position).distance < 0.25 && 1 - _strength < 0.004) {
        _position = target;
        _strength = 1;
        pointerSettled = true;
      }
    } else {
      _strength += (0 - _strength) * (1 - math.exp(-dt * (_touchMode ? 3.4 : 6)));
      if (_strength < 0.004) {
        _strength = 0;
        pointerSettled = true;
      }
    }

    for (final ripple in _ripples) {
      ripple.age += dt;
    }
    _ripples.removeWhere((ripple) => ripple.age >= _rippleSeconds);

    if (_kick != 0) {
      _kick *= math.exp(-dt * 4.2);
      if (_kick.abs() < 0.012) _kick = 0;
    }

    _frame.value++;
    if (pointerSettled && _ripples.isEmpty && _kick == 0) _ticker.stop();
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
    final activeReach = reach * state._reachScale;
    final reachSquared = activeReach * activeReach;
    final ripples = state._ripples;
    final kick = state._kick;
    final wavePhase = state._wavePhase;
    final waving = kick != 0;
    const baseRadius = 1.15;
    final grow = spacing * 0.2;
    final rippleReach = spacing * 14;
    final rippleWidth = spacing * 2.4;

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
        var shiftX = 0.0;
        var shiftY = 0.0;
        var level = 0.0;
        var near = false;

        if (strength > 0.004) {
          final dx = x - pointer.dx;
          final dy = y - pointer.dy;
          final distanceSquared = dx * dx + dy * dy;
          if (distanceSquared < reachSquared) {
            final distance = math.sqrt(distanceSquared);
            final t = 1 - distance / activeReach;
            final f = t * t * (3 - 2 * t) * strength;
            final push = f * spacing * 0.34;
            if (distance > 0.001) {
              shiftX += dx / distance * push;
              shiftY += dy / distance * push;
            }
            level = math.max(level, f);
            near = true;
          }
        }

        for (final ripple in ripples) {
          final progress = ripple.age / _DotFieldState._rippleSeconds;
          final eased = 1 - math.pow(1 - progress, 3).toDouble();
          final ring = eased * rippleReach;
          final dx = x - (ripple.origin.dx - origin.dx);
          final dy = y - (ripple.origin.dy - origin.dy);
          final distance = math.sqrt(dx * dx + dy * dy);
          final offRing = (distance - ring) / rippleWidth;
          if (offRing.abs() > 2.6) continue;
          final amplitude = math.exp(-offRing * offRing) * (1 - progress);
          if (distance > 0.001) {
            final push = amplitude * spacing * 0.6;
            shiftX += dx / distance * push;
            shiftY += dy / distance * push;
          }
          level = math.max(level, amplitude);
          near = true;
        }

        if (waving) {
          final wave = math.sin(column * 0.8 + row * 0.5 + wavePhase);
          shiftY += kick * wave * spacing * 0.42;
          level = math.max(level, kick.abs() * (0.35 + 0.35 * wave * wave));
          near = true;
        }

        if (near) {
          nearPaint.color = Color.lerp(color, activeColor, math.min(1.0, level * 1.4))!;
          canvas.drawCircle(Offset(x + shiftX, y + shiftY), baseRadius + level * grow, nearPaint);
          continue;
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
