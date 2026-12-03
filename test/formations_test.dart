import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/candles.dart';
import 'package:portfolio/demos/formations.dart';

List<Candle> route(List<(int, double)> points, {double wick = 0.3}) {
  final closes = <double>[];
  for (var p = 0; p < points.length - 1; p++) {
    final (from, start) = points[p];
    final (to, end) = points[p + 1];
    for (var i = from; i < to; i++) {
      closes.add(start + (end - start) * (i - from) / (to - from));
    }
  }
  closes.add(points.last.$2);
  return [
    for (var i = 0; i < closes.length; i++)
      Candle(
        index: i,
        open: i == 0 ? closes[0] : closes[i - 1],
        high: math.max(i == 0 ? closes[0] : closes[i - 1], closes[i]) + wick,
        low: math.min(i == 0 ? closes[0] : closes[i - 1], closes[i]) - wick,
        close: closes[i],
        volume: 1000,
      ),
  ];
}

Set<FormationKind> kinds(List<Candle> candles) {
  return FormationDetector.detect(candles).map((f) => f.kind).toSet();
}

void main() {
  group('formations', () {
    test('finds an ascending triangle', () {
      final candles = route([
        (0, 100),
        (8, 110),
        (16, 103),
        (24, 110),
        (32, 106),
        (40, 110),
        (48, 108),
        (56, 110),
        (62, 112),
      ]);
      expect(kinds(candles), contains(FormationKind.ascendingTriangle));
    });

    test('finds a descending triangle', () {
      final candles = route([
        (0, 112),
        (8, 102),
        (16, 109),
        (24, 102),
        (32, 106),
        (40, 102),
        (48, 104),
        (56, 102),
        (62, 100),
      ]);
      expect(kinds(candles), contains(FormationKind.descendingTriangle));
    });

    test('finds a symmetrical triangle', () {
      final candles = route([
        (0, 100),
        (8, 114),
        (16, 102),
        (24, 112),
        (32, 105),
        (40, 110),
        (48, 106.5),
        (56, 108.5),
        (62, 112),
      ]);
      expect(kinds(candles), contains(FormationKind.symmetricalTriangle));
    });

    test('finds a double top', () {
      final candles = route([(0, 100), (12, 110), (24, 102), (36, 110.4), (48, 100)]);
      final found = FormationDetector.detect(candles);
      final top = found.where((f) => f.kind == FormationKind.doubleTop);
      expect(top, isNotEmpty);
      expect(top.first.bias, PatternBias.bearish);
      expect(top.first.lines.length, 2);
    });

    test('finds a double bottom', () {
      final candles = route([(0, 110), (12, 100), (24, 108), (36, 99.6), (48, 110)]);
      expect(kinds(candles), contains(FormationKind.doubleBottom));
    });

    test('finds a bull flag after a sharp rise', () {
      final candles = route([(0, 100), (12, 100), (18, 108), (30, 105.5), (40, 112)]);
      final found = FormationDetector.detect(
        candles,
      ).where((f) => f.kind == FormationKind.bullFlag);
      expect(found, isNotEmpty);
      expect(found.first.pole, isNotNull);
      expect(found.first.bias, PatternBias.bullish);
    });

    test('finds a bear flag after a sharp drop', () {
      final candles = route([(0, 110), (12, 110), (18, 102), (30, 104.5), (40, 98)]);
      expect(kinds(candles), contains(FormationKind.bearFlag));
    });

    test('finds an uptrend channel', () {
      final candles = [
        for (var i = 0; i < 70; i++)
          Candle(
            index: i,
            open: 100 + 0.4 * i + 1.5 * math.sin((i - 1) * 0.9),
            close: 100 + 0.4 * i + 1.5 * math.sin(i * 0.9),
            high: 100 + 0.4 * i + 1.5 * math.sin(i * 0.9) + 0.5,
            low: 100 + 0.4 * i + 1.5 * math.sin(i * 0.9) - 0.5,
          ),
      ];
      expect(kinds(candles), contains(FormationKind.uptrend));
    });

    test('finds a downtrend channel', () {
      final candles = [
        for (var i = 0; i < 70; i++)
          Candle(
            index: i,
            open: 140 - 0.4 * i + 1.5 * math.sin((i - 1) * 0.9),
            close: 140 - 0.4 * i + 1.5 * math.sin(i * 0.9),
            high: 140 - 0.4 * i + 1.5 * math.sin(i * 0.9) + 0.5,
            low: 140 - 0.4 * i + 1.5 * math.sin(i * 0.9) - 0.5,
          ),
      ];
      expect(kinds(candles), contains(FormationKind.downtrend));
    });

    test('finds a rising wedge', () {
      final candles = route([
        (0, 100),
        (8, 108),
        (14, 103),
        (22, 111),
        (28, 107.5),
        (36, 113),
        (42, 110.5),
        (50, 114.2),
        (55, 112.4),
        (60, 115),
      ]);
      expect(kinds(candles), contains(FormationKind.risingWedge));
    });

    test('finds a falling wedge', () {
      final candles = route([
        (0, 120),
        (8, 112),
        (14, 117),
        (22, 109),
        (28, 112.5),
        (36, 107),
        (42, 109.5),
        (50, 105.8),
        (55, 107.6),
        (60, 105),
      ]);
      expect(kinds(candles), contains(FormationKind.fallingWedge));
    });

    test('flat prices have no formations', () {
      final candles = [
        for (var i = 0; i < 80; i++)
          Candle(index: i, open: 100, high: 100.9, low: 99.4, close: 100.2),
      ];
      expect(FormationDetector.detect(candles), isEmpty);
    });

    test('the demo series shows a rich set of formations', () {
      final found = FormationSample.formations;
      final present = found.map((f) => f.kind).toSet();
      expect(present.length, greaterThanOrEqualTo(7));
      expect(present.map((k) => k.family).toSet(), FormationFamily.values.toSet());
      expect(present.map((k) => k.bias).toSet(), {
        PatternBias.bullish,
        PatternBias.bearish,
        PatternBias.neutral,
      });
    });

    test('too little data gives nothing', () {
      expect(FormationDetector.detect(route([(0, 100), (10, 110)])), isEmpty);
    });

    test('formations of the same family never overlap heavily', () {
      final found = FormationDetector.detect(CandleSeries.generate(count: 300));
      for (var i = 0; i < found.length; i++) {
        for (var j = i + 1; j < found.length; j++) {
          if (found[i].kind.family != found[j].kind.family) continue;
          final start = math.max(found[i].startIndex, found[j].startIndex);
          final end = math.min(found[i].endIndex, found[j].endIndex);
          final shared = end < start ? 0 : end - start + 1;
          expect(shared / math.min(found[i].length, found[j].length), lessThanOrEqualTo(0.4));
        }
      }
    });

    test('every formation carries drawable lines inside the data', () {
      final candles = CandleSeries.generate(count: 300);
      for (final formation in FormationDetector.detect(candles)) {
        expect(formation.lines, isNotEmpty);
        expect(formation.startIndex, greaterThanOrEqualTo(0));
        expect(formation.endIndex, lessThan(candles.length));
        for (final line in formation.lines) {
          expect(line.startPrice, greaterThan(0));
          expect(line.endPrice, greaterThan(0));
        }
      }
    });
  });
}
