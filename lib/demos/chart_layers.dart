import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'candles.dart';
import 'chart_geometry.dart';
import 'chart_settings.dart';
import 'formations.dart';
import 'indicators.dart';

class ChartLayers {
  static const fibonacciLevels = [0.0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0];

  static Size text(
    Canvas canvas,
    String value,
    Offset origin,
    TextStyle style, {
    double anchorX = 0,
    double anchorY = 0.5,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(
      canvas,
      Offset(origin.dx - painter.width * anchorX, origin.dy - painter.height * anchorY),
    );
    return painter.size;
  }

  static void dashed(
    Canvas canvas,
    Offset from,
    Offset to,
    Paint paint, {
    double dash = 4,
    double gap = 4,
  }) {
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

  static void axisChip(
    Canvas canvas,
    ChartGeometry g,
    double y,
    String value,
    Color background,
    Color foreground,
    TextStyle style,
  ) {
    final probe = TextPainter(
      text: TextSpan(text: value, style: style.copyWith(color: foreground)),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = Rect.fromLTWH(g.plot.right + 2, y - 10, g.size.width - g.plot.right - 4, 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..color = background,
    );
    probe.paint(canvas, Offset(rect.left + (rect.width - probe.width) / 2, y - probe.height / 2));
  }

  static Path _series(ChartGeometry g, List<double?> values) {
    final path = Path();
    var open = false;
    final from = math.max(0, g.firstVisible - 1);
    final to = math.min(values.length - 1, g.lastVisible + 1);
    for (var i = from; i <= to; i++) {
      final value = values[i];
      if (value == null) {
        open = false;
        continue;
      }
      final point = Offset(g.xOfIndex(i), g.yOfPrice(value));
      if (open) {
        path.lineTo(point.dx, point.dy);
      } else {
        path.moveTo(point.dx, point.dy);
        open = true;
      }
    }
    return path;
  }

  static void overlays(
    Canvas canvas,
    ChartGeometry g,
    IndicatorSet data,
    Set<ChartOverlay> enabled,
  ) {
    for (final overlay in ChartOverlay.values) {
      if (!enabled.contains(overlay)) continue;
      final color = ChartColors.overlay(overlay);
      if (overlay == ChartOverlay.bollinger) {
        _bollinger(canvas, g, data.bollinger, color);
        continue;
      }
      canvas.drawPath(
        _series(g, data.seriesOf(overlay).first),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeJoin = StrokeJoin.round
          ..color = color
          ..isAntiAlias = true,
      );
    }
  }

  static void _bollinger(Canvas canvas, ChartGeometry g, BollingerBands bands, Color color) {
    final from = math.max(0, g.firstVisible - 1);
    final to = math.min(bands.upper.length - 1, g.lastVisible + 1);
    final fill = Path();
    var started = false;
    for (var i = from; i <= to; i++) {
      final value = bands.upper[i];
      if (value == null) continue;
      final point = Offset(g.xOfIndex(i), g.yOfPrice(value));
      if (started) {
        fill.lineTo(point.dx, point.dy);
      } else {
        fill.moveTo(point.dx, point.dy);
        started = true;
      }
    }
    for (var i = to; i >= from; i--) {
      final value = bands.lower[i];
      if (value == null) continue;
      fill.lineTo(g.xOfIndex(i), g.yOfPrice(value));
    }
    if (started) {
      canvas.drawPath(
        fill..close(),
        Paint()
          ..color = color.withValues(alpha: 0.1)
          ..isAntiAlias = true,
      );
    }
    final edge =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = color.withValues(alpha: 0.85)
          ..isAntiAlias = true;
    canvas.drawPath(_series(g, bands.upper), edge);
    canvas.drawPath(_series(g, bands.lower), edge);
    canvas.drawPath(_series(g, bands.middle), edge..color = color.withValues(alpha: 0.55));
  }

  static String volumeText(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }

  static void panelFrames(Canvas canvas, ChartGeometry g, ChartColors colors) {
    final frame =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = colors.grid;
    for (final rect in g.panelRects.values) {
      canvas.drawRect(rect, frame);
    }
  }

  static void volume(
    Canvas canvas,
    ChartGeometry g,
    ChartColors colors,
    List<Candle> source,
    String label,
    TextStyle style,
  ) {
    final rect = g.panelRects[SubPanel.volume];
    if (rect == null) return;
    var peak = 1.0;
    for (var i = g.firstVisible; i <= g.lastVisible; i++) {
      peak = math.max(peak, source[i].volume);
    }
    final width = g.candleWidth;
    final bar = (width * 0.68).clamp(1.2, 24.0).toDouble();
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = g.firstVisible; i <= g.lastVisible; i++) {
      final candle = source[i];
      final x = g.xOfIndex(i);
      final height = candle.volume / peak * (rect.height - 6);
      paint.color = (candle.bullish ? colors.up : colors.down).withValues(alpha: 0.6);
      canvas.drawRect(
        Rect.fromLTRB(x - bar / 2, rect.bottom - height, x + bar / 2, rect.bottom),
        paint,
      );
    }
    text(canvas, label, Offset(rect.left + 8, rect.top + 10), style);
  }

  static void panelAxis(Canvas canvas, ChartGeometry g, List<Candle> source, TextStyle style) {
    final volumeRect = g.panelRects[SubPanel.volume];
    if (volumeRect != null) {
      var peak = 1.0;
      for (var i = g.firstVisible; i <= g.lastVisible; i++) {
        peak = math.max(peak, source[i].volume);
      }
      text(canvas, volumeText(peak), Offset(volumeRect.right + 8, volumeRect.top + 8), style);
    }
    final rsiRect = g.panelRects[SubPanel.rsi];
    if (rsiRect != null) {
      for (final level in const [30.0, 70.0]) {
        final y = rsiRect.bottom - level / 100 * rsiRect.height;
        text(canvas, level.toStringAsFixed(0), Offset(rsiRect.right + 8, y), style);
      }
    }
  }

  static void rsi(
    Canvas canvas,
    ChartGeometry g,
    ChartColors colors,
    List<double?> values,
    TextStyle style,
  ) {
    final rect = g.panelRects[SubPanel.rsi];
    if (rect == null) return;
    double y(double value) => rect.bottom - value / 100 * rect.height;
    const accent = ChartColors.rsi;
    canvas.drawRect(
      Rect.fromLTRB(rect.left, y(70), rect.right, y(30)),
      Paint()..color = accent.withValues(alpha: 0.06),
    );
    final guide =
        Paint()
          ..color = colors.grid
          ..strokeWidth = 1;
    for (final level in const [30.0, 70.0]) {
      dashed(canvas, Offset(rect.left, y(level)), Offset(rect.right, y(level)), guide);
    }
    final path = Path();
    var open = false;
    final from = math.max(0, g.firstVisible - 1);
    final to = math.min(values.length - 1, g.lastVisible + 1);
    for (var i = from; i <= to; i++) {
      final value = values[i];
      if (value == null) {
        open = false;
        continue;
      }
      final point = Offset(g.xOfIndex(i), y(value));
      if (open) {
        path.lineTo(point.dx, point.dy);
      } else {
        path.moveTo(point.dx, point.dy);
        open = true;
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..color = accent
        ..isAntiAlias = true,
    );
    text(canvas, 'RSI 14', Offset(rect.left + 8, rect.top + 10), style);
  }

  static void formations(
    Canvas canvas,
    ChartGeometry g,
    ChartColors colors,
    List<Formation> list,
    Set<FormationKind> enabled,
    String Function(FormationKind kind) name,
    TextStyle style,
  ) {
    final placed = <Rect>[];
    for (final formation in list) {
      if (!enabled.contains(formation.kind)) continue;
      final outside =
          formation.endIndex < g.firstVisible - 1 || formation.startIndex > g.lastVisible + 1;
      if (outside) continue;
      _formation(canvas, g, colors, formation, name(formation.kind), style, placed);
    }
  }

  static Offset _end(ChartGeometry g, TrendLine line, {bool start = false}) {
    return start
        ? Offset(g.xOfIndex(line.startIndex), g.yOfPrice(line.startPrice))
        : Offset(g.xOfIndex(line.endIndex), g.yOfPrice(line.endPrice));
  }

  static void _formation(
    Canvas canvas,
    ChartGeometry g,
    ChartColors colors,
    Formation formation,
    String label,
    TextStyle style,
    List<Rect> placed,
  ) {
    final color = colors.biasColor(formation.bias);
    final stroke =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: 0.9)
          ..isAntiAlias = true;
    final reversal = formation.kind.family == FormationFamily.reversal;
    final lines = formation.lines;

    if (!reversal && lines.length == 2) {
      final fill =
          Path()
            ..moveTo(_end(g, lines[0], start: true).dx, _end(g, lines[0], start: true).dy)
            ..lineTo(_end(g, lines[0]).dx, _end(g, lines[0]).dy)
            ..lineTo(_end(g, lines[1]).dx, _end(g, lines[1]).dy)
            ..lineTo(_end(g, lines[1], start: true).dx, _end(g, lines[1], start: true).dy)
            ..close();
      canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.07));
    }

    for (var i = 0; i < lines.length; i++) {
      final from = _end(g, lines[i], start: true);
      final to = _end(g, lines[i]);
      if (reversal && i == 0) {
        dashed(canvas, from, to, stroke, dash: 5, gap: 4);
        canvas.drawCircle(from, 3.4, Paint()..color = color);
        canvas.drawCircle(to, 3.4, Paint()..color = color);
      } else {
        canvas.drawLine(from, to, stroke);
      }
    }

    final pole = formation.pole;
    if (pole != null) {
      dashed(
        canvas,
        _end(g, pole, start: true),
        _end(g, pole),
        Paint()
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: 0.55),
        dash: 6,
        gap: 4,
      );
    }

    final visibleStart = math.max(formation.startIndex, g.firstVisible).toDouble();
    final visibleEnd = math.min(formation.endIndex, g.lastVisible).toDouble();
    final middle = (visibleStart + visibleEnd) / 2;
    var top = double.infinity;
    var bottom = double.negativeInfinity;
    for (final line in lines) {
      final price = line.priceAt(
        middle.clamp(line.startIndex.toDouble(), line.endIndex.toDouble()),
      );
      final y = g.yOfPrice(price);
      top = math.min(top, y);
      bottom = math.max(bottom, y);
    }
    final above = formation.bias != PatternBias.bullish;
    final painter = TextPainter(
      text: TextSpan(text: label, style: style.copyWith(color: color)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final width = painter.width + 12;
    final x =
        (g.xOfIndex(middle.round()) - width / 2)
            .clamp(g.plot.left + 2, math.max(g.plot.left + 2, g.plot.right - width - 2))
            .toDouble();
    final minY = g.plot.top + 2;
    final maxY = math.max(minY, g.plot.bottom - 22);
    var y = (above ? top - 24 : bottom + 6).clamp(minY, maxY).toDouble();
    for (var attempt = 0; attempt < 6; attempt++) {
      final candidate = Rect.fromLTWH(x, y, width, 18).inflate(2);
      if (!placed.any(candidate.overlaps)) break;
      y = (y + (above ? -22 : 22)).clamp(minY, maxY).toDouble();
    }
    final chip = Rect.fromLTWH(x, y, width, 18);
    placed.add(chip);
    canvas.drawRRect(
      RRect.fromRectAndRadius(chip, const Radius.circular(4)),
      Paint()..color = colors.surface.withValues(alpha: 0.94),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(chip, const Radius.circular(4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.6),
    );
    painter.paint(canvas, Offset(chip.left + 6, chip.center.dy - painter.height / 2));
  }

  static void drawings(
    Canvas canvas,
    ChartGeometry g,
    List<ChartDrawing> list,
    ChartDrawing? draft,
    ChartColors colors,
    TextStyle style,
  ) {
    canvas.save();
    canvas.clipRect(g.plot.inflate(1));
    for (final drawing in list) {
      _drawing(canvas, g, drawing, colors, style, draft: false);
    }
    if (draft != null) _drawing(canvas, g, draft, colors, style, draft: true);
    canvas.restore();

    for (final drawing in [...list, if (draft != null) draft]) {
      if (drawing.tool != DrawingTool.horizontalLine || drawing.points.isEmpty) continue;
      final y = g.yOfPrice(drawing.points.first.price);
      if (y < g.plot.top || y > g.plot.bottom) continue;
      axisChip(
        canvas,
        g,
        y,
        drawing.points.first.price.toStringAsFixed(2),
        drawing.color,
        Colors.white,
        style.copyWith(fontWeight: FontWeight.w600),
      );
    }
  }

  static void _drawing(
    Canvas canvas,
    ChartGeometry g,
    ChartDrawing drawing,
    ChartColors colors,
    TextStyle style, {
    required bool draft,
  }) {
    if (drawing.points.isEmpty) return;
    final color = drawing.color;
    final stroke =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color.withValues(alpha: draft ? 0.8 : 1)
          ..isAntiAlias = true;
    final points = [for (final point in drawing.points) g.offsetOf(point)];

    switch (drawing.tool) {
      case DrawingTool.cursor:
        break;
      case DrawingTool.trendLine:
        if (points.length < 2) break;
        canvas.drawLine(points.first, points.last, stroke);
        for (final end in [points.first, points.last]) {
          canvas.drawCircle(end, 3.6, Paint()..color = color);
          canvas.drawCircle(end, 1.4, Paint()..color = colors.chipText);
        }
      case DrawingTool.horizontalLine:
        final y = points.first.dy;
        canvas.drawLine(Offset(g.plot.left, y), Offset(g.plot.right, y), stroke);
      case DrawingTool.rectangle:
        if (points.length < 2) break;
        final rect = Rect.fromPoints(points.first, points.last);
        canvas.drawRect(rect, Paint()..color = color.withValues(alpha: 0.12));
        canvas.drawRect(rect, stroke);
      case DrawingTool.fibonacci:
        if (points.length < 2) break;
        _fibonacci(canvas, g, drawing, points.first, points.last, stroke, style);
      case DrawingTool.brush:
        if (points.length < 2) {
          canvas.drawCircle(points.first, 1.8, Paint()..color = color);
          break;
        }
        final path = Path()..moveTo(points.first.dx, points.first.dy);
        for (var i = 1; i < points.length; i++) {
          path.lineTo(points[i].dx, points[i].dy);
        }
        canvas.drawPath(path, stroke..strokeWidth = 2.2);
    }
  }

  static void _fibonacci(
    Canvas canvas,
    ChartGeometry g,
    ChartDrawing drawing,
    Offset from,
    Offset to,
    Paint stroke,
    TextStyle style,
  ) {
    final color = drawing.color;
    final left = math.min(from.dx, to.dx);
    final right = g.plot.right;
    final startPrice = drawing.points.first.price;
    final endPrice = drawing.points.last.price;

    double yAt(double level) => from.dy + (to.dy - from.dy) * level;

    canvas.drawRect(
      Rect.fromLTRB(
        left,
        math.min(yAt(0.382), yAt(0.618)),
        right,
        math.max(yAt(0.382), yAt(0.618)),
      ),
      Paint()..color = color.withValues(alpha: 0.1),
    );
    final level =
        Paint()
          ..strokeWidth = 1.1
          ..color = color.withValues(alpha: 0.8);
    for (final value in fibonacciLevels) {
      final y = yAt(value);
      canvas.drawLine(Offset(left, y), Offset(right, y), level);
      final price = startPrice + (endPrice - startPrice) * value;
      text(
        canvas,
        '${value == 0 || value == 1 ? value.toStringAsFixed(0) : value} · ${price.toStringAsFixed(2)}',
        Offset(left + 6, y - 7),
        style.copyWith(color: color, fontSize: 10.5, fontWeight: FontWeight.w600),
      );
    }
    dashed(
      canvas,
      from,
      to,
      Paint()
        ..strokeWidth = 1.2
        ..color = color.withValues(alpha: 0.6),
    );
    for (final end in [from, to]) {
      canvas.drawCircle(end, 3.6, Paint()..color = color);
      canvas.drawCircle(end, 1.4, Paint()..color = Colors.white);
    }
  }
}
