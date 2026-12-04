import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/candles.dart';
import 'package:portfolio/demos/chart_geometry.dart';
import 'package:portfolio/demos/chart_settings.dart';
import 'package:portfolio/demos/chart_style.dart';
import 'package:portfolio/demos/indicators.dart';

ChartDrawing sample(DrawingTool tool) {
  return ChartDrawing(
    tool: tool,
    color: ChartController.drawingColors.first,
    points: const [ChartPoint(10, 100), ChartPoint(20, 110)],
  );
}

void main() {
  group('settings', () {
    test('defaults show volume and one moving average', () {
      const settings = ChartSettings();
      expect(settings.panels, {SubPanel.volume});
      expect(settings.overlays, {ChartOverlay.sma20});
      expect(settings.style, ChartStyle.candles);
    });

    test('the candle info is visible by default and can be hidden', () {
      expect(const ChartSettings().info, isTrue);
      final hidden = const ChartSettings().copyWith(info: false);
      expect(hidden.info, isFalse);
      expect(hidden.copyWith(grid: false).info, isFalse);
    });

    test('copyWith keeps untouched values', () {
      final next = const ChartSettings().copyWith(grid: false);
      expect(next.grid, isFalse);
      expect(next.lastPrice, isTrue);
      expect(next.formations.length, const ChartSettings().formations.length);
    });

    test('toggled adds and removes without mutating', () {
      const original = {1, 2};
      final added = ChartSettings.toggled(original, 3);
      final removed = ChartSettings.toggled(original, 1);
      expect(added, {1, 2, 3});
      expect(removed, {2});
      expect(original, {1, 2});
    });

    test('patterns are hidden on styles without candle shapes', () {
      final line = const ChartSettings().copyWith(style: ChartStyle.line);
      expect(line.visiblePatterns, isEmpty);
      expect(const ChartSettings().visiblePatterns, isNotEmpty);
    });

    test('panels keep a stable order', () {
      final both = const ChartSettings().copyWith(panels: {SubPanel.rsi, SubPanel.volume});
      expect(both.orderedPanels, [SubPanel.volume, SubPanel.rsi]);
    });
  });

  group('controller', () {
    test('selecting the same tool twice returns to the cursor', () {
      final controller = ChartController();
      controller.selectTool(DrawingTool.trendLine);
      expect(controller.tool, DrawingTool.trendLine);
      controller.selectTool(DrawingTool.trendLine);
      expect(controller.tool, DrawingTool.cursor);
    });

    test('adding a drawing returns to the cursor and can be undone', () {
      final controller = ChartController();
      controller.selectTool(DrawingTool.rectangle);
      controller.add(sample(DrawingTool.rectangle));
      expect(controller.tool, DrawingTool.cursor);
      expect(controller.drawings.length, 1);
      controller.undo();
      expect(controller.drawings, isEmpty);
    });

    test('clear removes everything and notifies once', () {
      final controller = ChartController();
      controller.add(sample(DrawingTool.trendLine));
      controller.add(sample(DrawingTool.fibonacci));
      var calls = 0;
      controller.addListener(() => calls++);
      controller.clear();
      expect(controller.drawings, isEmpty);
      expect(calls, 1);
      controller.clear();
      expect(calls, 1);
    });

    test('the exposed drawings cannot be modified from outside', () {
      final controller = ChartController();
      controller.add(sample(DrawingTool.trendLine));
      expect(() => controller.drawings.add(sample(DrawingTool.brush)), throwsUnsupportedError);
    });

    test('changing the color notifies listeners', () {
      final controller = ChartController();
      var calls = 0;
      controller.addListener(() => calls++);
      controller.selectColor(ChartController.drawingColors[2]);
      expect(controller.color, ChartController.drawingColors[2]);
      expect(calls, 1);
    });
  });

  group('geometry', () {
    final candles = CandleSeries.generate(count: 120);
    const size = Size(800, 520);

    ChartGeometry build({List<SubPanel> panels = const [], double start = 60, double span = 40}) {
      return ChartGeometry(candles: candles, size: size, start: start, span: span, panels: panels);
    }

    test('without panels the plot reaches the content bottom', () {
      final geometry = build();
      expect(geometry.panelRects, isEmpty);
      expect(geometry.plot.bottom, geometry.contentBottom);
    });

    test('panels stack below the plot without overlapping', () {
      final geometry = build(panels: [SubPanel.volume, SubPanel.rsi]);
      final volume = geometry.panelRects[SubPanel.volume]!;
      final rsi = geometry.panelRects[SubPanel.rsi]!;
      expect(volume.top, greaterThan(geometry.plot.bottom));
      expect(rsi.top, greaterThan(volume.bottom));
      expect(rsi.bottom, closeTo(geometry.contentBottom, 1e-9));
      expect(geometry.plot.height, greaterThanOrEqualTo(ChartGeometry.minMainHeight));
    });

    test('panels are dropped when there is not enough height', () {
      final geometry = ChartGeometry(
        candles: candles,
        size: const Size(300, 190),
        start: 60,
        span: 30,
        panels: [SubPanel.volume, SubPanel.rsi],
      );
      expect(geometry.panelRects, isEmpty);
    });

    test('overlay values widen the price range', () {
      final plain = build();
      final wide = ChartGeometry(
        candles: candles,
        size: size,
        start: 60,
        span: 40,
        extra: [List<double?>.filled(candles.length, plain.maxPrice * 2)],
      );
      expect(wide.maxPrice, greaterThan(plain.maxPrice));
    });

    test('positions and coordinates round-trip', () {
      final geometry = build();
      final point = const ChartPoint(75.5, 101.25);
      final back = geometry.pointAt(geometry.offsetOf(point));
      expect(back.position, closeTo(point.position, 1e-9));
      expect(back.price, closeTo(point.price, 1e-9));
    });
  });
}
