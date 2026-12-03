import 'dart:math' as math;

import 'candles.dart';

enum FormationFamily { trend, shape, reversal }

enum FormationKind {
  uptrend(PatternBias.bullish, FormationFamily.trend),
  downtrend(PatternBias.bearish, FormationFamily.trend),
  ascendingTriangle(PatternBias.bullish, FormationFamily.shape),
  descendingTriangle(PatternBias.bearish, FormationFamily.shape),
  symmetricalTriangle(PatternBias.neutral, FormationFamily.shape),
  risingWedge(PatternBias.bearish, FormationFamily.shape),
  fallingWedge(PatternBias.bullish, FormationFamily.shape),
  bullFlag(PatternBias.bullish, FormationFamily.shape),
  bearFlag(PatternBias.bearish, FormationFamily.shape),
  doubleTop(PatternBias.bearish, FormationFamily.reversal),
  doubleBottom(PatternBias.bullish, FormationFamily.reversal);

  const FormationKind(this.bias, this.family);

  final PatternBias bias;
  final FormationFamily family;
}

class TrendLine {
  const TrendLine({
    required this.startIndex,
    required this.startPrice,
    required this.endIndex,
    required this.endPrice,
  });

  final int startIndex;
  final double startPrice;
  final int endIndex;
  final double endPrice;

  double get slope {
    final length = endIndex - startIndex;
    return length == 0 ? 0 : (endPrice - startPrice) / length;
  }

  double priceAt(double position) => startPrice + slope * (position - startIndex);
}

class Formation {
  const Formation({
    required this.kind,
    required this.startIndex,
    required this.endIndex,
    required this.lines,
    required this.score,
    this.pole,
  });

  final FormationKind kind;
  final int startIndex;
  final int endIndex;
  final List<TrendLine> lines;
  final double score;
  final TrendLine? pole;

  PatternBias get bias => kind.bias;

  int get length => endIndex - startIndex + 1;

  bool contains(int index) => index >= startIndex && index <= endIndex;
}

class _Fit {
  const _Fit(this.slope, this.intercept);

  final double slope;
  final double intercept;

  double at(num x) => intercept + slope * x;

  _Fit shifted(double amount) => _Fit(slope, intercept + amount);
}

class FormationSample {
  static final List<Formation> formations = FormationDetector.detect(CandleSample.candles);
}

class FormationDetector {
  static const pivotStrength = 3;

  static List<Formation> detect(List<Candle> candles) {
    if (candles.length < 30) return const [];
    final highs = _pivots(candles, true);
    final lows = _pivots(candles, false);
    final found = <Formation>[
      ..._shapes(candles, highs, lows),
      ..._flags(candles, highs, lows),
      ..._channels(candles, highs, lows),
      ..._reversals(candles, highs, lows),
    ];
    return _select(found);
  }

  static List<int> _pivots(List<Candle> candles, bool highs) {
    final result = <int>[];
    for (var i = pivotStrength; i < candles.length - pivotStrength; i++) {
      final value = highs ? candles[i].high : candles[i].low;
      var pivot = true;
      for (var j = i - pivotStrength; j <= i + pivotStrength && pivot; j++) {
        if (j == i) continue;
        final other = highs ? candles[j].high : candles[j].low;
        if (j < i) {
          pivot = highs ? other < value : other > value;
        } else {
          pivot = highs ? other <= value : other >= value;
        }
      }
      if (pivot) result.add(i);
    }
    return result;
  }

  static _Fit? _regress(List<num> xs, List<double> ys) {
    final count = xs.length;
    if (count < 2) return null;
    final meanX = xs.fold<double>(0, (sum, x) => sum + x) / count;
    final meanY = ys.fold<double>(0, (sum, y) => sum + y) / count;
    var covariance = 0.0;
    var variance = 0.0;
    for (var i = 0; i < count; i++) {
      covariance += (xs[i] - meanX) * (ys[i] - meanY);
      variance += (xs[i] - meanX) * (xs[i] - meanX);
    }
    if (variance == 0) return null;
    final slope = covariance / variance;
    return _Fit(slope, meanY - slope * meanX);
  }

  static double _determination(List<num> xs, List<double> ys, _Fit fit) {
    final meanY = ys.fold<double>(0, (sum, y) => sum + y) / ys.length;
    var total = 0.0;
    var residual = 0.0;
    for (var i = 0; i < xs.length; i++) {
      total += (ys[i] - meanY) * (ys[i] - meanY);
      final error = ys[i] - fit.at(xs[i]);
      residual += error * error;
    }
    return total == 0 ? 0 : 1 - residual / total;
  }

  static double _meanClose(List<Candle> candles, int from, int to) {
    var sum = 0.0;
    for (var i = from; i <= to; i++) {
      sum += candles[i].close;
    }
    return sum / (to - from + 1);
  }

  static double _meanRange(List<Candle> candles, int from, int to) {
    var sum = 0.0;
    for (var i = from; i <= to; i++) {
      sum += candles[i].range;
    }
    return sum / (to - from + 1);
  }

  static TrendLine _line(_Fit fit, int from, int to) {
    return TrendLine(
      startIndex: from,
      startPrice: fit.at(from),
      endIndex: to,
      endPrice: fit.at(to),
    );
  }

  static List<Formation> _shapes(List<Candle> candles, List<int> highs, List<int> lows) {
    final result = <Formation>[];
    for (final span in const [24, 32, 44, 60]) {
      for (var b = span; b < candles.length; b++) {
        final formation = _shape(candles, highs, lows, b - span, b);
        if (formation != null) result.add(formation);
      }
    }
    return result;
  }

  static Formation? _shape(List<Candle> candles, List<int> highs, List<int> lows, int a, int b) {
    final hi = highs.where((i) => i >= a && i <= b).toList();
    final lo = lows.where((i) => i >= a && i <= b).toList();
    if (hi.length < 2 || lo.length < 2 || hi.length + lo.length < 5) return null;

    final rawUpper = _regress(hi, [for (final i in hi) candles[i].high]);
    final rawLower = _regress(lo, [for (final i in lo) candles[i].low]);
    if (rawUpper == null || rawLower == null) return null;

    var upShift = 0.0;
    for (final i in hi) {
      upShift = math.max(upShift, candles[i].high - rawUpper.at(i));
    }
    var downShift = 0.0;
    for (final i in lo) {
      downShift = math.max(downShift, rawLower.at(i) - candles[i].low);
    }
    final upper = rawUpper.shifted(upShift);
    final lower = rawLower.shifted(-downShift);

    final mean = _meanClose(candles, a, b);
    final average = _meanRange(candles, a, b);
    final gapStart = upper.at(a) - lower.at(a);
    final gapEnd = upper.at(b) - lower.at(b);
    if (gapStart < 2.5 * average) return null;
    if (gapEnd > 0.75 * gapStart || gapEnd < 0.4 * average) return null;

    final tolerance = 0.3 * average;
    var inside = 0;
    for (var k = a; k <= b; k++) {
      if (candles[k].high <= upper.at(k) + tolerance && candles[k].low >= lower.at(k) - tolerance) {
        inside++;
      }
    }
    final containment = inside / (b - a + 1);
    if (containment < 0.85) return null;

    final touchTolerance = 0.45 * average;
    final touchesUp = hi.where((i) => upper.at(i) - candles[i].high <= touchTolerance).length;
    final touchesDown = lo.where((i) => candles[i].low - lower.at(i) <= touchTolerance).length;
    if (touchesUp < 2 || touchesDown < 2) return null;

    final su = upper.slope / mean;
    final sl = lower.slope / mean;
    const flat = 0.0004;
    const steep = 0.0006;
    FormationKind? kind;
    if (su.abs() <= flat && sl >= steep) {
      kind = FormationKind.ascendingTriangle;
    } else if (sl.abs() <= flat && su <= -steep) {
      kind = FormationKind.descendingTriangle;
    } else if (su <= -steep && sl >= steep) {
      kind = FormationKind.symmetricalTriangle;
    } else if (su >= steep && sl >= steep && sl > su) {
      kind = FormationKind.risingWedge;
    } else if (su <= -steep && sl <= -steep && su < sl) {
      kind = FormationKind.fallingWedge;
    }
    if (kind == null) return null;

    final start = math.min(hi.first, lo.first);
    return Formation(
      kind: kind,
      startIndex: start,
      endIndex: b,
      lines: [_line(upper, start, b), _line(lower, start, b)],
      score: touchesUp + touchesDown + 2 * containment + (b - a) / 40,
    );
  }

  static List<Formation> _flags(List<Candle> candles, List<int> highs, List<int> lows) {
    final result = <Formation>[];
    for (final bullish in const [true, false]) {
      for (final p in bullish ? highs : lows) {
        for (final length in const [6, 8, 10, 12, 14, 16]) {
          final b = p + length;
          if (b >= candles.length) break;
          final formation = _flag(candles, p, b, bullish);
          if (formation != null) result.add(formation);
        }
      }
    }
    return result;
  }

  static Formation? _flag(List<Candle> candles, int p, int b, bool bullish) {
    final from = p - 10;
    final to = p - 3;
    if (from < 0) return null;

    var poleIndex = from;
    for (var i = from; i <= to; i++) {
      final better =
          bullish
              ? candles[i].low < candles[poleIndex].low
              : candles[i].high > candles[poleIndex].high;
      if (better) poleIndex = i;
    }
    final poleStart = bullish ? candles[poleIndex].low : candles[poleIndex].high;
    final poleEnd = bullish ? candles[p].high : candles[p].low;
    final amount = (poleEnd - poleStart).abs();
    final move = amount / poleStart;
    if (move < 0.05) return null;
    if (bullish ? poleEnd <= poleStart : poleEnd >= poleStart) return null;

    final xs = [for (var k = p; k <= b; k++) k];
    final closes = [for (final k in xs) candles[k].close];
    final fit = _regress(xs, closes);
    if (fit == null) return null;
    final slope = fit.slope / _meanClose(candles, p, b);
    if (bullish ? (slope < -0.004 || slope > 0.0003) : (slope > 0.004 || slope < -0.0003)) {
      return null;
    }
    final quality = _determination(xs, closes, fit);
    if (quality < 0.3) return null;

    var upShift = 0.0;
    var downShift = 0.0;
    var highest = candles[p + 1].high;
    var lowest = candles[p + 1].low;
    for (var k = p + 1; k <= b; k++) {
      upShift = math.max(upShift, candles[k].high - fit.at(k));
      downShift = math.max(downShift, fit.at(k) - candles[k].low);
      highest = math.max(highest, candles[k].high);
      lowest = math.min(lowest, candles[k].low);
    }
    if (upShift + downShift > 0.6 * amount) return null;
    if (bullish) {
      if ((poleEnd - lowest) / amount > 0.5 || highest > poleEnd * 1.003) return null;
    } else {
      if ((highest - poleEnd) / amount > 0.5 || lowest < poleEnd * 0.997) return null;
    }

    return Formation(
      kind: bullish ? FormationKind.bullFlag : FormationKind.bearFlag,
      startIndex: poleIndex,
      endIndex: b,
      lines: [_line(fit.shifted(upShift), p + 1, b), _line(fit.shifted(-downShift), p + 1, b)],
      pole: TrendLine(startIndex: poleIndex, startPrice: poleStart, endIndex: p, endPrice: poleEnd),
      score: 6 + move * 15 + quality,
    );
  }

  static List<Formation> _channels(List<Candle> candles, List<int> highs, List<int> lows) {
    final result = <Formation>[];
    for (final span in const [24, 36, 50, 70]) {
      for (var b = span; b < candles.length; b++) {
        final formation = _channel(candles, highs, lows, b - span, b);
        if (formation != null) result.add(formation);
      }
    }
    return result;
  }

  static Formation? _channel(List<Candle> candles, List<int> highs, List<int> lows, int a, int b) {
    final xs = [for (var k = a; k <= b; k++) k];
    final closes = [for (final k in xs) candles[k].close];
    final fit = _regress(xs, closes);
    if (fit == null) return null;
    final mean = _meanClose(candles, a, b);
    final slope = fit.slope / mean;
    final up = slope >= 0.0009;
    final down = slope <= -0.0009;
    if (!up && !down) return null;
    final quality = _determination(xs, closes, fit);
    if (quality < 0.55) return null;

    var upShift = 0.0;
    var downShift = 0.0;
    for (var k = a; k <= b; k++) {
      upShift = math.max(upShift, candles[k].high - fit.at(k));
      downShift = math.max(downShift, fit.at(k) - candles[k].low);
    }
    if ((upShift + downShift) / mean > 0.14) return null;

    final average = _meanRange(candles, a, b);
    final tolerance = 0.6 * average;
    var touches = 0;
    if (up) {
      final support = fit.shifted(-downShift);
      for (final i in lows) {
        if (i >= a && i <= b && candles[i].low - support.at(i) <= tolerance) touches++;
      }
    } else {
      final resistance = fit.shifted(upShift);
      for (final i in highs) {
        if (i >= a && i <= b && resistance.at(i) - candles[i].high <= tolerance) touches++;
      }
    }
    if (touches < 2) return null;

    return Formation(
      kind: up ? FormationKind.uptrend : FormationKind.downtrend,
      startIndex: a,
      endIndex: b,
      lines: [_line(fit.shifted(upShift), a, b), _line(fit.shifted(-downShift), a, b)],
      score: touches + 3 * quality + (b - a) / 30,
    );
  }

  static List<Formation> _reversals(List<Candle> candles, List<int> highs, List<int> lows) {
    final result = <Formation>[];
    for (final top in const [true, false]) {
      final pivots = top ? highs : lows;
      for (var x = 0; x < pivots.length; x++) {
        for (var y = x + 1; y < pivots.length; y++) {
          final first = pivots[x];
          final second = pivots[y];
          final gap = second - first;
          if (gap < 6) continue;
          if (gap > 45) break;
          final formation = _reversal(candles, first, second, top);
          if (formation != null) result.add(formation);
        }
      }
    }
    return result;
  }

  static Formation? _reversal(List<Candle> candles, int first, int second, bool top) {
    final a = top ? candles[first].high : candles[first].low;
    final b = top ? candles[second].high : candles[second].low;
    final extreme = top ? math.max(a, b) : math.min(a, b);
    final spread = (a - b).abs() / extreme;
    if (spread > 0.012) return null;

    var neck = top ? candles[first].low : candles[first].high;
    for (var k = first + 1; k < second; k++) {
      if (top) {
        if (candles[k].high > extreme * 1.004) return null;
        neck = math.min(neck, candles[k].low);
      } else {
        if (candles[k].low < extreme * 0.996) return null;
        neck = math.max(neck, candles[k].high);
      }
    }
    final depth = top ? (extreme - neck) / extreme : (neck - extreme) / extreme;
    if (depth < 0.03) return null;

    final lead = math.max(0, first - 12);
    var approach = top ? candles[lead].low : candles[lead].high;
    for (var k = lead; k <= first; k++) {
      approach = top ? math.min(approach, candles[k].low) : math.max(approach, candles[k].high);
    }
    final run = top ? (extreme - approach) / extreme : (approach - extreme) / extreme;
    if (run < 0.04) return null;

    final end = math.min(candles.length - 1, second + 4);
    return Formation(
      kind: top ? FormationKind.doubleTop : FormationKind.doubleBottom,
      startIndex: first,
      endIndex: end,
      lines: [
        TrendLine(startIndex: first, startPrice: a, endIndex: second, endPrice: b),
        TrendLine(startIndex: first, startPrice: neck, endIndex: end, endPrice: neck),
      ],
      score: 4 + depth * 20 - spread * 100 + run * 5,
    );
  }

  static List<Formation> _select(List<Formation> found) {
    final ranked = [...found]..sort((a, b) => b.score.compareTo(a.score));
    final accepted = <Formation>[];
    for (final formation in ranked) {
      final clash = accepted.any(
        (other) => other.kind.family == formation.kind.family && _overlap(other, formation) > 0.4,
      );
      if (!clash) accepted.add(formation);
    }
    accepted.sort((a, b) => a.startIndex.compareTo(b.startIndex));
    return accepted;
  }

  static double _overlap(Formation a, Formation b) {
    final start = math.max(a.startIndex, b.startIndex);
    final end = math.min(a.endIndex, b.endIndex);
    if (end < start) return 0;
    return (end - start + 1) / math.min(a.length, b.length);
  }
}
