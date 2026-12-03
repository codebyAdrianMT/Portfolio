import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/candles.dart';
import 'package:portfolio/demos/indicators.dart';

void main() {
  group('sma', () {
    test('averages the window and leaves the warm-up empty', () {
      final result = Indicators.sma([1, 2, 3, 4, 5], 3);
      expect(result, [null, null, 2, 3, 4]);
    });

    test('is empty when there is not enough data', () {
      expect(Indicators.sma([1, 2], 5), [null, null]);
    });
  });

  group('ema', () {
    test('starts from the simple average', () {
      final result = Indicators.ema([1, 2, 3, 4, 5], 3);
      expect(result[0], isNull);
      expect(result[1], isNull);
      expect(result[2], 2);
      expect(result[3], closeTo(3, 1e-9));
      expect(result[4], closeTo(4, 1e-9));
    });

    test('reacts faster than the simple average', () {
      final values = [for (var i = 0; i < 40; i++) i < 30 ? 10.0 : 20.0];
      final ema = Indicators.ema(values, 10);
      final sma = Indicators.sma(values, 10);
      expect(ema[33]!, greaterThan(sma[33]! - 1e-9));
    });
  });

  group('bollinger', () {
    test('collapses to the mean on constant prices', () {
      final bands = Indicators.bollinger(List.filled(30, 10.0));
      expect(bands.upper[25], 10);
      expect(bands.lower[25], 10);
      expect(bands.middle[25], 10);
    });

    test('the bands surround the mean symmetrically', () {
      final values = [for (var i = 0; i < 40; i++) 100 + (i.isEven ? 2.0 : -2.0)];
      final bands = Indicators.bollinger(values);
      expect(
        bands.upper[30]! - bands.middle[30]!,
        closeTo(bands.middle[30]! - bands.lower[30]!, 1e-9),
      );
      expect(bands.upper[30]! - bands.middle[30]!, closeTo(4, 1e-9));
    });
  });

  group('vwap', () {
    test('weights the typical price by volume', () {
      final candles = [
        const Candle(index: 0, open: 10, high: 12, low: 8, close: 10, volume: 100),
        const Candle(index: 1, open: 10, high: 22, low: 18, close: 20, volume: 300),
      ];
      final result = Indicators.vwap(candles);
      expect(result[0], 10);
      expect(result[1], closeTo((10 * 100 + 20 * 300) / 400, 1e-9));
    });

    test('is empty without volume', () {
      final candles = [const Candle(index: 0, open: 1, high: 2, low: 0.5, close: 1.5)];
      expect(Indicators.vwap(candles), [null]);
    });

    test('forgets candles outside the window', () {
      final candles = [
        const Candle(index: 0, open: 100, high: 100, low: 100, close: 100, volume: 1000),
        const Candle(index: 1, open: 10, high: 10, low: 10, close: 10, volume: 1),
        const Candle(index: 2, open: 10, high: 10, low: 10, close: 10, volume: 1),
      ];
      expect(Indicators.vwap(candles, window: 2)[2], 10);
    });
  });

  group('rsi', () {
    test('is 100 on a pure rise and 0 on a pure fall', () {
      final up = Indicators.rsi([for (var i = 0; i < 30; i++) 100.0 + i]);
      final down = Indicators.rsi([for (var i = 0; i < 30; i++) 100.0 - i]);
      expect(up.last, 100);
      expect(down.last, 0);
    });

    test('stays between 0 and 100 on the default series', () {
      final values = Indicators.rsi(Indicators.closes(CandleSeries.generate()));
      expect(values.take(14).every((v) => v == null), isTrue);
      for (final value in values.skip(14)) {
        expect(value, isNotNull);
        expect(value, inInclusiveRange(0, 100));
      }
    });

    test('is neutral on flat prices', () {
      expect(Indicators.rsi(List.filled(30, 5.0)).last, 50);
    });
  });

  group('volume', () {
    test('every simulated candle has positive volume', () {
      for (final candle in CandleSeries.generate()) {
        expect(candle.volume, greaterThan(0));
      }
    });

    test('heikin ashi keeps the volume', () {
      final source = CandleSeries.generate(count: 20);
      final converted = HeikinAshi.convert(source);
      for (var i = 0; i < source.length; i++) {
        expect(converted[i].volume, source[i].volume);
      }
    });

    test('the price path does not depend on the volume generator', () {
      final a = CandleSeries.generate(count: 50);
      expect(a.first.open, CandleSeries.generate(count: 80).first.open);
    });
  });

  test('extent finds the lowest and highest value ignoring gaps', () {
    final result = Indicators.extent(
      [
        [null, 3, 9],
        [1, null, 4],
      ],
      0,
      2,
    );
    expect(result, (1.0, 9.0));
  });
}
