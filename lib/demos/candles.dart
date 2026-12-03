import 'dart:math' as math;

class Candle {
  const Candle({
    required this.index,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    this.volume = 0,
  });

  final int index;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  bool get bullish => close >= open;

  double get body => (close - open).abs();

  double get range => high - low;

  double get bodyTop => math.max(open, close);

  double get bodyBottom => math.min(open, close);

  double get upperWick => high - bodyTop;

  double get lowerWick => bodyBottom - low;

  double get changePercent => open == 0 ? 0 : (close - open) / open * 100;
}

enum PatternKind { hammer, engulfing, doji }

enum PatternBias { bullish, bearish, neutral }

class PatternMark {
  const PatternMark({required this.index, required this.kind, required this.bias});

  final int index;
  final PatternKind kind;
  final PatternBias bias;
}

class SeededRandom {
  SeededRandom(int seed) : _state = (seed.abs() % 2147483646) + 1;

  static const _modulus = 2147483647;
  static const _factor = 48271;

  int _state;

  double next() {
    _state = (_state * _factor) % _modulus;
    return _state / _modulus;
  }

  double gaussian() {
    final u1 = math.max(next(), 1e-9);
    final u2 = next();
    return math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
  }
}

class CandleSeries {
  static const defaultSeed = 242;
  static const defaultCount = 260;

  static List<Candle> generate({
    int seed = defaultSeed,
    int count = defaultCount,
    double startPrice = 100,
  }) {
    final random = SeededRandom(seed);
    final volumeRandom = SeededRandom(seed * 7919 + 104729);
    final candles = <Candle>[];
    var price = startPrice;
    var remaining = 0;
    var drift = 0.0;
    var volatility = 0.01;

    for (var i = 0; i < count; i++) {
      if (remaining == 0) {
        remaining = 18 + (random.next() * 20).floor();
        drift = (random.next() - 0.46) * 0.016;
        volatility = 0.008 + random.next() * 0.011;
      }
      remaining--;

      final open = price * (1 + random.gaussian() * volatility * 0.15);
      final close = open * (1 + drift + random.gaussian() * volatility);
      final top = math.max(open, close);
      final bottom = math.min(open, close);
      final up = random.next() * random.next() * volatility * 1.8;
      final down = random.next() * random.next() * volatility * 1.8;

      final move = (close - open).abs() / open;
      final intensity = math.min(move / volatility, 3) / 3;
      final volume = 600 + 1500 * intensity + 700 * volumeRandom.next();

      candles.add(
        Candle(
          index: i,
          open: open,
          high: top * (1 + up),
          low: bottom * (1 - down),
          close: close,
          volume: volume.roundToDouble(),
        ),
      );
      price = close;
    }
    return candles;
  }
}

class HeikinAshi {
  static List<Candle> convert(List<Candle> source) {
    final result = <Candle>[];
    for (var i = 0; i < source.length; i++) {
      final candle = source[i];
      final close = (candle.open + candle.high + candle.low + candle.close) / 4;
      final open =
          i == 0
              ? (candle.open + candle.close) / 2
              : (result[i - 1].open + result[i - 1].close) / 2;
      result.add(
        Candle(
          index: candle.index,
          open: open,
          high: math.max(candle.high, math.max(open, close)),
          low: math.min(candle.low, math.min(open, close)),
          close: close,
          volume: candle.volume,
        ),
      );
    }
    return result;
  }
}

class CandleSample {
  static final List<Candle> candles = CandleSeries.generate();

  static final List<Candle> heikinAshi = HeikinAshi.convert(candles);

  static final Map<int, PatternMark> marks = {
    for (final mark in PatternDetector.detect(candles)) mark.index: mark,
  };
}

class PatternDetector {
  static const _lookback = 14;
  static const _minimumHistory = 6;

  static List<PatternMark> detect(List<Candle> candles) {
    final marks = <PatternMark>[];
    for (var i = _minimumHistory; i < candles.length; i++) {
      final current = candles[i];
      final previous = candles[i - 1];
      final average = _averageRange(candles, i);
      if (average <= 0 || current.range <= 0) continue;

      final engulfing = _engulfing(previous, current, average);
      if (engulfing != null) {
        marks.add(PatternMark(index: i, kind: PatternKind.engulfing, bias: engulfing));
        continue;
      }
      if (_hammer(candles, i, average)) {
        marks.add(PatternMark(index: i, kind: PatternKind.hammer, bias: PatternBias.bullish));
        continue;
      }
      if (_doji(current, average)) {
        marks.add(PatternMark(index: i, kind: PatternKind.doji, bias: PatternBias.neutral));
      }
    }
    return marks;
  }

  static double _averageRange(List<Candle> candles, int index) {
    final from = math.max(0, index - _lookback);
    var total = 0.0;
    for (var i = from; i < index; i++) {
      total += candles[i].range;
    }
    return index == from ? 0 : total / (index - from);
  }

  static PatternBias? _engulfing(Candle previous, Candle current, double average) {
    if (previous.body < average * 0.25) return null;
    if (current.body <= previous.body * 1.1) return null;
    if (!previous.bullish && current.bullish) {
      if (current.open <= previous.close && current.close >= previous.open) {
        return PatternBias.bullish;
      }
    }
    if (previous.bullish && !current.bullish) {
      if (current.open >= previous.close && current.close <= previous.open) {
        return PatternBias.bearish;
      }
    }
    return null;
  }

  static bool _hammer(List<Candle> candles, int index, double average) {
    final candle = candles[index];
    if (candle.range < average * 0.6) return false;
    if (candle.body < candle.range * 0.1) return false;
    if (candle.lowerWick < candle.body * 2) return false;
    if (candle.upperWick > candle.range * 0.1) return false;
    final before = candles[index - 5].close;
    return candles[index - 1].close < before * 0.99;
  }

  static bool _doji(Candle candle, double average) {
    return candle.body <= candle.range * 0.08 && candle.range >= average * 0.7;
  }
}
