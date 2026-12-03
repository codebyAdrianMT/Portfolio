import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/candles.dart';

Candle candle(int index, double open, double high, double low, double close) {
  return Candle(index: index, open: open, high: high, low: low, close: close);
}

List<Candle> flat(int count) {
  return [for (var i = 0; i < count; i++) candle(i, 100, 100.9, 99.4, 100.2)];
}

PatternMark? markAt(List<PatternMark> marks, int index) {
  for (final mark in marks) {
    if (mark.index == index) return mark;
  }
  return null;
}

void main() {
  group('series', () {
    test('the same seed always gives the same candles', () {
      final a = CandleSeries.generate();
      final b = CandleSeries.generate();
      expect(a.length, CandleSeries.defaultCount);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].open, b[i].open);
        expect(a[i].close, b[i].close);
      }
    });

    test('different seeds give different candles', () {
      final a = CandleSeries.generate(seed: 1);
      final b = CandleSeries.generate(seed: 2);
      expect(a.last.close, isNot(b.last.close));
    });

    test('every candle is geometrically valid', () {
      for (final candle in CandleSeries.generate()) {
        expect(candle.high, greaterThanOrEqualTo(candle.bodyTop));
        expect(candle.low, lessThanOrEqualTo(candle.bodyBottom));
        expect(candle.low, greaterThan(0));
      }
    });

    test('the default series shows every pattern near its latest candles', () {
      final candles = CandleSeries.generate();
      final marks = PatternDetector.detect(candles);
      final recent = marks.where((m) => m.index >= candles.length - 60).toList();
      final kinds = recent.map((m) => m.kind).toSet();
      expect(kinds, containsAll(PatternKind.values));
      final engulfing = recent.where((m) => m.kind == PatternKind.engulfing);
      expect(engulfing.map((m) => m.bias).toSet(), {PatternBias.bullish, PatternBias.bearish});
    });
  });

  group('heikin ashi', () {
    test('keeps the same length and indexes', () {
      final source = CandleSeries.generate();
      final converted = HeikinAshi.convert(source);
      expect(converted.length, source.length);
      for (var i = 0; i < source.length; i++) {
        expect(converted[i].index, source[i].index);
      }
    });

    test('follows the averaging rules', () {
      final source = [
        candle(0, 100, 104, 98, 102),
        candle(1, 102, 106, 101, 105),
        candle(2, 105, 107, 99, 100),
      ];
      final converted = HeikinAshi.convert(source);
      expect(converted[0].close, (100 + 104 + 98 + 102) / 4);
      expect(converted[0].open, (100 + 102) / 2);
      expect(converted[1].open, (converted[0].open + converted[0].close) / 2);
      expect(converted[1].close, (102 + 106 + 101 + 105) / 4);
    });

    test('every converted candle is geometrically valid', () {
      for (final converted in HeikinAshi.convert(CandleSeries.generate())) {
        expect(converted.high, greaterThanOrEqualTo(converted.bodyTop));
        expect(converted.low, lessThanOrEqualTo(converted.bodyBottom));
      }
    });
  });

  group('detector', () {
    test('finds a hammer after a decline', () {
      final candles = <Candle>[
        for (var i = 0; i < 7; i++)
          candle(i, 110 - 1.5 * i + 0.5, 110 - 1.5 * i + 0.9, 110 - 1.5 * i - 1.4, 110 - 1.5 * i),
        candle(7, 100, 100.9, 98.3, 100.8),
      ];
      final mark = markAt(PatternDetector.detect(candles), 7);
      expect(mark?.kind, PatternKind.hammer);
      expect(mark?.bias, PatternBias.bullish);
    });

    test('ignores a hammer shape without a prior decline', () {
      final candles = [...flat(7), candle(7, 100, 100.9, 98.3, 100.8)];
      expect(markAt(PatternDetector.detect(candles), 7), isNull);
    });

    test('finds a bullish engulfing', () {
      final candles = [
        ...flat(6),
        candle(6, 101, 101.2, 99.8, 100),
        candle(7, 99.9, 101.6, 99.7, 101.4),
      ];
      final mark = markAt(PatternDetector.detect(candles), 7);
      expect(mark?.kind, PatternKind.engulfing);
      expect(mark?.bias, PatternBias.bullish);
    });

    test('finds a bearish engulfing', () {
      final candles = [
        ...flat(6),
        candle(6, 100, 101.2, 99.8, 101),
        candle(7, 101.1, 101.3, 99.4, 99.6),
      ];
      final mark = markAt(PatternDetector.detect(candles), 7);
      expect(mark?.kind, PatternKind.engulfing);
      expect(mark?.bias, PatternBias.bearish);
    });

    test('finds a doji', () {
      final candles = [...flat(7), candle(7, 100, 101.5, 98.5, 100.05)];
      final mark = markAt(PatternDetector.detect(candles), 7);
      expect(mark?.kind, PatternKind.doji);
      expect(mark?.bias, PatternBias.neutral);
    });

    test('marks nothing on quiet candles', () {
      expect(PatternDetector.detect(flat(30)), isEmpty);
    });

    test('returns at most one mark per candle', () {
      final marks = PatternDetector.detect(CandleSeries.generate());
      final indexes = marks.map((m) => m.index).toList();
      expect(indexes.toSet().length, indexes.length);
    });
  });
}
