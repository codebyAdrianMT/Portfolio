import 'dart:math' as math;

import 'candles.dart';

class BollingerBands {
  const BollingerBands({required this.middle, required this.upper, required this.lower});

  final List<double?> middle;
  final List<double?> upper;
  final List<double?> lower;
}

enum ChartOverlay { sma20, sma50, ema20, bollinger, vwap }

class IndicatorSet {
  IndicatorSet(List<Candle> candles)
    : sma20 = Indicators.sma(Indicators.closes(candles), 20),
      sma50 = Indicators.sma(Indicators.closes(candles), 50),
      ema20 = Indicators.ema(Indicators.closes(candles), 20),
      bollinger = Indicators.bollinger(Indicators.closes(candles)),
      vwap = Indicators.vwap(candles),
      rsi = Indicators.rsi(Indicators.closes(candles));

  static final IndicatorSet sample = IndicatorSet(CandleSample.candles);

  final List<double?> sma20;
  final List<double?> sma50;
  final List<double?> ema20;
  final BollingerBands bollinger;
  final List<double?> vwap;
  final List<double?> rsi;

  List<List<double?>> seriesOf(ChartOverlay overlay) {
    switch (overlay) {
      case ChartOverlay.sma20:
        return [sma20];
      case ChartOverlay.sma50:
        return [sma50];
      case ChartOverlay.ema20:
        return [ema20];
      case ChartOverlay.bollinger:
        return [bollinger.upper, bollinger.middle, bollinger.lower];
      case ChartOverlay.vwap:
        return [vwap];
    }
  }

  Iterable<List<double?>> seriesFor(Set<ChartOverlay> overlays) sync* {
    for (final overlay in ChartOverlay.values) {
      if (overlays.contains(overlay)) yield* seriesOf(overlay);
    }
  }
}

class Indicators {
  static List<double> closes(List<Candle> candles) {
    return [for (final candle in candles) candle.close];
  }

  static List<double?> sma(List<double> values, int period) {
    final result = List<double?>.filled(values.length, null);
    var sum = 0.0;
    for (var i = 0; i < values.length; i++) {
      sum += values[i];
      if (i >= period) sum -= values[i - period];
      if (i >= period - 1) result[i] = sum / period;
    }
    return result;
  }

  static List<double?> ema(List<double> values, int period) {
    final result = List<double?>.filled(values.length, null);
    if (values.length < period) return result;
    final factor = 2 / (period + 1);
    var current = 0.0;
    for (var i = 0; i < period; i++) {
      current += values[i];
    }
    current /= period;
    result[period - 1] = current;
    for (var i = period; i < values.length; i++) {
      current = values[i] * factor + current * (1 - factor);
      result[i] = current;
    }
    return result;
  }

  static BollingerBands bollinger(List<double> values, {int period = 20, double deviations = 2}) {
    final middle = sma(values, period);
    final upper = List<double?>.filled(values.length, null);
    final lower = List<double?>.filled(values.length, null);
    for (var i = period - 1; i < values.length; i++) {
      final mean = middle[i]!;
      var variance = 0.0;
      for (var j = i - period + 1; j <= i; j++) {
        final delta = values[j] - mean;
        variance += delta * delta;
      }
      final spread = math.sqrt(variance / period) * deviations;
      upper[i] = mean + spread;
      lower[i] = mean - spread;
    }
    return BollingerBands(middle: middle, upper: upper, lower: lower);
  }

  static List<double?> vwap(List<Candle> candles, {int window = 30}) {
    final result = List<double?>.filled(candles.length, null);
    for (var i = 0; i < candles.length; i++) {
      var weighted = 0.0;
      var volume = 0.0;
      for (var j = math.max(0, i - window + 1); j <= i; j++) {
        final candle = candles[j];
        final typical = (candle.high + candle.low + candle.close) / 3;
        weighted += typical * candle.volume;
        volume += candle.volume;
      }
      if (volume > 0) result[i] = weighted / volume;
    }
    return result;
  }

  static List<double?> rsi(List<double> values, {int period = 14}) {
    final result = List<double?>.filled(values.length, null);
    if (values.length <= period) return result;

    var gain = 0.0;
    var loss = 0.0;
    for (var i = 1; i <= period; i++) {
      final change = values[i] - values[i - 1];
      if (change >= 0) {
        gain += change;
      } else {
        loss -= change;
      }
    }
    gain /= period;
    loss /= period;
    result[period] = _strength(gain, loss);

    for (var i = period + 1; i < values.length; i++) {
      final change = values[i] - values[i - 1];
      final up = change > 0 ? change : 0.0;
      final down = change < 0 ? -change : 0.0;
      gain = (gain * (period - 1) + up) / period;
      loss = (loss * (period - 1) + down) / period;
      result[i] = _strength(gain, loss);
    }
    return result;
  }

  static double _strength(double gain, double loss) {
    if (loss == 0) return gain == 0 ? 50 : 100;
    return 100 - 100 / (1 + gain / loss);
  }

  static (double, double)? extent(Iterable<List<double?>> series, int from, int to) {
    double? low;
    double? high;
    for (final values in series) {
      final end = math.min(to, values.length - 1);
      for (var i = math.max(0, from); i <= end; i++) {
        final value = values[i];
        if (value == null) continue;
        low = low == null ? value : math.min(low, value);
        high = high == null ? value : math.max(high, value);
      }
    }
    if (low == null || high == null) return null;
    return (low, high);
  }
}
