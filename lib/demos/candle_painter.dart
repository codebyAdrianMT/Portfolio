import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'candles.dart';
import 'chart_geometry.dart';
import 'chart_layers.dart';
import 'chart_settings.dart';
import 'chart_style.dart';
import 'formations.dart';
import 'indicators.dart';

void paintGlyph(
  Canvas canvas,
  Offset center,
  double radius,
  PatternKind kind,
  PatternBias bias,
  Color color,
) {
  final fill =
      Paint()
        ..color = color
        ..isAntiAlias = true;
  switch (kind) {
    case PatternKind.hammer:
      canvas.drawCircle(center, radius, fill);
    case PatternKind.engulfing:
      final up = bias != PatternBias.bearish;
      final apex = up ? -radius : radius;
      final base = up ? radius * 0.85 : -radius * 0.85;
      final path =
          Path()
            ..moveTo(center.dx, center.dy + apex)
            ..lineTo(center.dx - radius * 1.1, center.dy + base)
            ..lineTo(center.dx + radius * 1.1, center.dy + base)
            ..close();
      canvas.drawPath(path, fill);
    case PatternKind.doji:
      final r = radius * 1.15;
      final path =
          Path()
            ..moveTo(center.dx, center.dy - r)
            ..lineTo(center.dx + r, center.dy)
            ..lineTo(center.dx, center.dy + r)
            ..lineTo(center.dx - r, center.dy)
            ..close();
      canvas.drawPath(
        path,
        fill
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7
          ..strokeJoin = StrokeJoin.round,
      );
  }
}

class CandleDrawing {
  static void bands(
    Canvas canvas,
    ChartGeometry g,
    ChartColors colors,
    Map<int, PatternMark> marks,
    Set<PatternKind> enabled,
  ) {
    final width = g.candleWidth;
    for (var i = g.firstVisible; i <= g.lastVisible; i++) {
      final mark = marks[i];
      if (mark == null || !enabled.contains(mark.kind)) continue;
      final x = g.xOfIndex(i);
      final left = x - width / 2 - (mark.kind == PatternKind.engulfing ? width : 0);
      canvas.drawRect(
        Rect.fromLTRB(left, g.plot.top, x + width / 2, g.plot.bottom),
        Paint()..color = colors.biasColor(mark.bias).withValues(alpha: 0.09),
      );
    }
  }

  static void candles(Canvas canvas, ChartGeometry g, ChartColors colors, {bool hollow = false}) {
    final width = g.candleWidth;
    final bodyWidth = (width * 0.68).clamp(1.2, 24.0).toDouble();
    final stroke = (width * 0.1).clamp(1.0, 1.6).toDouble();
    final wick =
        Paint()
          ..strokeWidth = stroke
          ..isAntiAlias = true;
    final body =
        Paint()
          ..style = PaintingStyle.fill
          ..isAntiAlias = true;
    final outline =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(stroke, 1.3)
          ..isAntiAlias = true;
    for (var i = g.firstVisible; i <= g.lastVisible; i++) {
      final candle = g.candles[i];
      final x = g.xOfIndex(i);
      if (x < g.plot.left - width || x > g.plot.right + width) continue;
      final color = candle.bullish ? colors.up : colors.down;
      wick.color = color;
      body.color = color;
      outline.color = color;
      var top = g.yOfPrice(candle.bodyTop);
      var bottom = g.yOfPrice(candle.bodyBottom);
      if (bottom - top < 1.4) {
        final middle = (top + bottom) / 2;
        top = middle - 0.7;
        bottom = middle + 0.7;
      }
      final hollowBody = hollow && candle.bullish && bodyWidth >= 4;
      if (hollowBody) {
        canvas.drawLine(Offset(x, g.yOfPrice(candle.high)), Offset(x, top), wick);
        canvas.drawLine(Offset(x, bottom), Offset(x, g.yOfPrice(candle.low)), wick);
      } else {
        canvas.drawLine(
          Offset(x, g.yOfPrice(candle.high)),
          Offset(x, g.yOfPrice(candle.low)),
          wick,
        );
      }
      final rect = Rect.fromLTRB(x - bodyWidth / 2, top, x + bodyWidth / 2, bottom);
      if (hollowBody) {
        final inset = outline.strokeWidth / 2;
        final inner = rect.deflate(inset);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            inner.width > 0 && inner.height > 0 ? inner : rect,
            const Radius.circular(1.5),
          ),
          outline,
        );
      } else if (bodyWidth >= 6) {
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(1.5)), body);
      } else {
        canvas.drawRect(rect, body);
      }
    }
  }

  static void bars(Canvas canvas, ChartGeometry g, ChartColors colors) {
    final width = g.candleWidth;
    final tick = (width * 0.36).clamp(2.0, 10.0).toDouble();
    final paint =
        Paint()
          ..strokeWidth = (width * 0.12).clamp(1.0, 1.9).toDouble()
          ..strokeCap = StrokeCap.butt
          ..isAntiAlias = true;
    for (var i = g.firstVisible; i <= g.lastVisible; i++) {
      final candle = g.candles[i];
      final x = g.xOfIndex(i);
      if (x < g.plot.left - width || x > g.plot.right + width) continue;
      paint.color = candle.bullish ? colors.up : colors.down;
      canvas.drawLine(Offset(x, g.yOfPrice(candle.high)), Offset(x, g.yOfPrice(candle.low)), paint);
      final open = g.yOfPrice(candle.open);
      final close = g.yOfPrice(candle.close);
      canvas.drawLine(Offset(x - tick, open), Offset(x, open), paint);
      canvas.drawLine(Offset(x, close), Offset(x + tick, close), paint);
    }
  }

  static void line(Canvas canvas, ChartGeometry g, ChartColors colors, {bool area = false}) {
    final from = math.max(0, g.firstVisible - 1);
    final to = math.min(g.candles.length - 1, g.lastVisible + 1);
    if (to <= from) return;
    final rising = g.candles[g.lastVisible].close >= g.candles[g.firstVisible].close;
    final color = rising ? colors.up : colors.down;
    final path = Path();
    for (var i = from; i <= to; i++) {
      final point = Offset(g.xOfIndex(i), g.yOfPrice(g.candles[i].close));
      if (i == from) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    if (area) {
      final fill =
          Path.from(path)
            ..lineTo(g.xOfIndex(to), g.plot.bottom)
            ..lineTo(g.xOfIndex(from), g.plot.bottom)
            ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(Offset(0, g.plot.top), Offset(0, g.plot.bottom), [
            color.withValues(alpha: 0.34),
            color.withValues(alpha: 0.0),
          ]),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = color
        ..isAntiAlias = true,
    );
  }

  static void glyphs(
    Canvas canvas,
    ChartGeometry g,
    ChartColors colors,
    Map<int, PatternMark> marks,
    Set<PatternKind> enabled, {
    double radius = 4.6,
    int? highlighted,
  }) {
    for (var i = g.firstVisible; i <= g.lastVisible; i++) {
      final mark = marks[i];
      if (mark == null || !enabled.contains(mark.kind)) continue;
      final candle = g.candles[i];
      final below = mark.bias == PatternBias.bullish;
      final anchor =
          below ? g.yOfPrice(candle.low) + radius * 2.8 : g.yOfPrice(candle.high) - radius * 2.8;
      final y = anchor.clamp(g.plot.top + radius * 2, g.plot.bottom - radius * 2).toDouble();
      final center = Offset(g.xOfIndex(i), y);
      final color = colors.biasColor(mark.bias);
      if (highlighted == i) {
        canvas.drawCircle(
          center,
          radius * 2.1,
          Paint()
            ..color = color.withValues(alpha: 0.18)
            ..isAntiAlias = true,
        );
      }
      paintGlyph(canvas, center, radius, mark.kind, mark.bias, color);
    }
  }
}

class CandlePainter extends CustomPainter {
  CandlePainter({
    required this.geometry,
    required this.source,
    required this.settings,
    required this.marks,
    required this.formations,
    required this.indicators,
    required this.drawings,
    required this.draft,
    required this.colors,
    required this.labelStyle,
    required this.chipStyle,
    required this.dateLabel,
    required this.formationLabel,
    required this.volumeLabel,
    required this.cursor,
    required this.reveal,
  }) : super(repaint: reveal);

  final ChartGeometry geometry;
  final List<Candle> source;
  final ChartSettings settings;
  final Map<int, PatternMark> marks;
  final List<Formation> formations;
  final IndicatorSet indicators;
  final List<ChartDrawing> drawings;
  final ChartDrawing? draft;
  final ChartColors colors;
  final TextStyle labelStyle;
  final TextStyle chipStyle;
  final String Function(int index) dateLabel;
  final String Function(FormationKind kind) formationLabel;
  final String volumeLabel;
  final Offset? cursor;
  final Animation<double> reveal;

  ChartStyle get style => settings.style;

  Set<PatternKind> get enabled => settings.visiblePatterns;

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    final plot = g.plot;
    final progress = Curves.easeOutCubic.transform(reveal.value);

    _grid(canvas);
    _timeLabels(canvas);
    ChartLayers.panelFrames(canvas, g, colors);

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(plot.left, plot.top, plot.left + plot.width * progress, g.contentBottom),
    );
    ChartLayers.volume(canvas, g, colors, source, volumeLabel, labelStyle);
    ChartLayers.rsi(canvas, g, colors, indicators.rsi, labelStyle);
    canvas.save();
    canvas.clipRect(plot);
    CandleDrawing.bands(canvas, g, colors, marks, enabled);
    switch (style) {
      case ChartStyle.candles:
      case ChartStyle.heikinAshi:
        CandleDrawing.candles(canvas, g, colors);
      case ChartStyle.hollow:
        CandleDrawing.candles(canvas, g, colors, hollow: true);
      case ChartStyle.bars:
        CandleDrawing.bars(canvas, g, colors);
      case ChartStyle.line:
        CandleDrawing.line(canvas, g, colors);
      case ChartStyle.area:
        CandleDrawing.line(canvas, g, colors, area: true);
    }
    ChartLayers.overlays(canvas, g, indicators, settings.overlays);
    ChartLayers.formations(
      canvas,
      g,
      colors,
      formations,
      style.supportsPatterns ? settings.formations : const {},
      formationLabel,
      labelStyle.copyWith(fontSize: 10.5, fontWeight: FontWeight.w600),
    );
    final hovered = _hoveredIndex();
    CandleDrawing.glyphs(canvas, g, colors, marks, enabled, highlighted: hovered);
    canvas.restore();
    canvas.restore();

    ChartLayers.panelAxis(canvas, g, source, labelStyle);
    ChartLayers.drawings(canvas, g, drawings, draft, colors, labelStyle);

    if (progress >= 1) {
      if (settings.lastPrice) _lastPrice(canvas);
      if (settings.crosshair) _crosshair(canvas, hovered);
    }
  }

  int? _hoveredIndex() {
    final point = cursor;
    if (point == null) return null;
    if (point.dy < geometry.plot.top || point.dy > geometry.contentBottom) return null;
    return geometry.indexAtX(point.dx);
  }

  Size _text(Canvas canvas, String text, Offset origin, TextStyle style, {double anchorX = 0}) {
    return ChartLayers.text(canvas, text, origin, style, anchorX: anchorX);
  }

  void _grid(Canvas canvas) {
    final g = geometry;
    final line =
        Paint()
          ..color = colors.grid
          ..strokeWidth = 1;
    const ticks = 5;
    for (var i = 0; i < ticks; i++) {
      final y = g.plot.top + g.plot.height * i / (ticks - 1);
      if (settings.grid) canvas.drawLine(Offset(g.plot.left, y), Offset(g.plot.right, y), line);
      final price = g.priceOfY(y);
      _text(canvas, price.toStringAsFixed(2), Offset(g.plot.right + 8, y), labelStyle);
    }
    if (!settings.grid) {
      canvas.drawRect(
        g.plot,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = colors.grid,
      );
    }
  }

  void _timeLabels(Canvas canvas) {
    final g = geometry;
    const steps = [1, 2, 3, 5, 7, 10, 14, 20, 30, 45, 60, 90];
    final raw = 82 / g.candleWidth;
    var step = 120;
    for (final candidate in steps) {
      if (candidate >= raw) {
        step = candidate;
        break;
      }
    }
    final tick =
        Paint()
          ..color = colors.grid
          ..strokeWidth = 1;
    for (var i = g.firstVisible; i <= g.lastVisible; i++) {
      if (i % step != 0) continue;
      final x = g.xOfIndex(i);
      if (x < g.plot.left + 14 || x > g.plot.right - 14) continue;
      canvas.drawLine(Offset(x, g.contentBottom), Offset(x, g.contentBottom + 4), tick);
      _text(canvas, dateLabel(i), Offset(x, g.contentBottom + 17), labelStyle, anchorX: 0.5);
    }
  }

  void _lastPrice(Canvas canvas) {
    final g = geometry;
    final last = source.last;
    if (g.lastVisible != g.candles.length - 1) return;
    if (last.close < g.minPrice || last.close > g.maxPrice) return;
    final y = g.yOfPrice(last.close);
    final color = last.bullish ? colors.up : colors.down;
    _dashed(
      canvas,
      Offset(g.plot.left, y),
      Offset(g.plot.right, y),
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..strokeWidth = 1,
    );
    _axisChip(canvas, y, last.close.toStringAsFixed(2), color, colors.chipText);
  }

  void _crosshair(Canvas canvas, int? hovered) {
    final point = cursor;
    if (point == null || hovered == null) return;
    final g = geometry;
    final x = g.xOfIndex(hovered);
    final paint =
        Paint()
          ..color = colors.crosshair
          ..strokeWidth = 1;
    _dashed(canvas, Offset(x, g.plot.top), Offset(x, g.contentBottom), paint);
    if (point.dy <= g.plot.bottom) {
      _dashed(canvas, Offset(g.plot.left, point.dy), Offset(g.plot.right, point.dy), paint);
      _axisChip(
        canvas,
        point.dy,
        g.priceOfY(point.dy).toStringAsFixed(2),
        colors.chip,
        colors.chipText,
      );
    }

    final text = dateLabel(hovered);
    final probe = TextPainter(
      text: TextSpan(text: text, style: chipStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final width = probe.width + 14;
    final left =
        (x - width / 2).clamp(g.plot.left, math.max(g.plot.left, g.plot.right - width)).toDouble();
    final rect = Rect.fromLTWH(left, g.contentBottom + 6, width, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = colors.chip,
    );
    probe.paint(canvas, Offset(rect.left + 7, rect.center.dy - probe.height / 2));
  }

  void _axisChip(Canvas canvas, double y, String text, Color background, Color foreground) {
    final g = geometry;
    final probe = TextPainter(
      text: TextSpan(text: text, style: chipStyle.copyWith(color: foreground)),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = Rect.fromLTWH(g.plot.right + 2, y - 10, g.size.width - g.plot.right - 4, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = background,
    );
    probe.paint(canvas, Offset(rect.left + (rect.width - probe.width) / 2, y - probe.height / 2));
  }

  void _dashed(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dash = 4.0;
    const gap = 4.0;
    final delta = to - from;
    final length = delta.distance;
    if (length == 0) return;
    final direction = delta / length;
    var travelled = 0.0;
    while (travelled < length) {
      final end = math.min(travelled + dash, length);
      canvas.drawLine(from + direction * travelled, from + direction * end, paint);
      travelled += dash + gap;
    }
  }

  @override
  bool shouldRepaint(CandlePainter oldDelegate) => true;
}

class CandlePreviewPainter extends CustomPainter {
  CandlePreviewPainter({required this.colors, required this.count});

  final ChartColors colors;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final candles = CandleSample.candles;
    final geometry = ChartGeometry(
      candles: candles,
      size: size,
      start: (candles.length - count).toDouble(),
      span: count.toDouble(),
      insets: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    );
    final all = PatternKind.values.toSet();
    CandleDrawing.bands(canvas, geometry, colors, CandleSample.marks, all);
    CandleDrawing.candles(canvas, geometry, colors);
    CandleDrawing.glyphs(canvas, geometry, colors, CandleSample.marks, all, radius: 3.6);
  }

  @override
  bool shouldRepaint(CandlePreviewPainter oldDelegate) {
    return oldDelegate.colors.up != colors.up ||
        oldDelegate.colors.down != colors.down ||
        oldDelegate.colors.neutral != colors.neutral ||
        oldDelegate.count != count;
  }
}
