import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'candles.dart';
import 'chart_settings.dart';
import 'indicators.dart';

class ChartGeometry {
  ChartGeometry({
    required this.candles,
    required this.size,
    required this.start,
    required this.span,
    this.insets = const EdgeInsets.fromLTRB(10, 14, 58, 30),
    List<SubPanel> panels = const [],
    Iterable<List<double?>> extra = const [],
  }) {
    final top = insets.top;
    final bottom = math.max(size.height - insets.bottom, insets.top + 40);
    final left = insets.left;
    final right = math.max(size.width - insets.right, insets.left + 40);

    var panelHeight = 0.0;
    var usable = panels;
    if (panels.isNotEmpty) {
      final room = (bottom - top - minMainHeight) / panels.length - panelGap;
      panelHeight =
          math.min((bottom - top) * 0.17, 96.0).clamp(0.0, math.max(room, 0.0)).toDouble();
      if (panelHeight < 34) {
        panelHeight = 0;
        usable = const [];
      }
    }

    final mainBottom = bottom - usable.length * (panelHeight + panelGap);
    plot = Rect.fromLTRB(left, top, right, mainBottom);
    final rects = <SubPanel, Rect>{};
    var cursor = mainBottom + panelGap;
    for (final panel in usable) {
      rects[panel] = Rect.fromLTRB(left, cursor, right, cursor + panelHeight);
      cursor += panelHeight + panelGap;
    }
    panelRects = rects;
    contentBottom = bottom;

    var low = double.infinity;
    var high = double.negativeInfinity;
    for (var i = firstVisible; i <= lastVisible; i++) {
      low = math.min(low, candles[i].low);
      high = math.max(high, candles[i].high);
    }
    final bounds = Indicators.extent(extra, firstVisible, lastVisible);
    if (bounds != null && low.isFinite) {
      low = math.min(low, bounds.$1);
      high = math.max(high, bounds.$2);
    }
    if (!low.isFinite || !high.isFinite || high - low < 1e-6) {
      low = 0;
      high = 1;
    }
    final padding = (high - low) * 0.1;
    minPrice = low - padding;
    maxPrice = high + padding;
  }

  static const minMainHeight = 130.0;
  static const panelGap = 10.0;

  final List<Candle> candles;
  final Size size;
  final double start;
  final double span;
  final EdgeInsets insets;
  late final Rect plot;
  late final Map<SubPanel, Rect> panelRects;
  late final double contentBottom;
  late final double minPrice;
  late final double maxPrice;

  double get candleWidth => plot.width / span;

  int get firstVisible => math.max(0, start.floor());

  int get lastVisible => math.min(candles.length - 1, (start + span).ceil());

  Rect get content => Rect.fromLTRB(plot.left, plot.top, plot.right, contentBottom);

  double xOfIndex(int index) => plot.left + (index - start + 0.5) * candleWidth;

  double xOfPosition(double position) => plot.left + (position - start) * candleWidth;

  double positionOfX(double x) => start + (x - plot.left) / candleWidth;

  int? indexAtX(double x) {
    if (x < plot.left || x > plot.right) return null;
    final index = positionOfX(x).floor();
    return index >= 0 && index < candles.length ? index : null;
  }

  double yOfPrice(double price) {
    return plot.bottom - (price - minPrice) / (maxPrice - minPrice) * plot.height;
  }

  double priceOfY(double y) {
    return minPrice + (plot.bottom - y) / plot.height * (maxPrice - minPrice);
  }

  Offset offsetOf(ChartPoint point) {
    return Offset(xOfPosition(point.position), yOfPrice(point.price));
  }

  ChartPoint pointAt(Offset offset) {
    return ChartPoint(positionOfX(offset.dx), priceOfY(offset.dy));
  }
}

class ChartColors {
  const ChartColors({
    required this.up,
    required this.down,
    required this.neutral,
    required this.grid,
    required this.text,
    required this.crosshair,
    required this.chip,
    required this.chipText,
    required this.surface,
    required this.border,
  });

  final Color up;
  final Color down;
  final Color neutral;
  final Color grid;
  final Color text;
  final Color crosshair;
  final Color chip;
  final Color chipText;
  final Color surface;
  final Color border;

  factory ChartColors.of(BuildContext context, [ChartScheme scheme = ChartScheme.portfolio]) {
    final palette = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Color up;
    final Color down;
    switch (scheme) {
      case ChartScheme.portfolio:
        up = palette.accent;
        down = dark ? const Color(0xFFFF7A6B) : const Color(0xFFE2574A);
      case ChartScheme.classic:
        up = dark ? const Color(0xFF2EBD85) : const Color(0xFF1E9E69);
        down = dark ? const Color(0xFFF6465D) : const Color(0xFFD93D4A);
      case ChartScheme.blueOrange:
        up = dark ? const Color(0xFF4C9AFF) : const Color(0xFF2F6FDE);
        down = dark ? const Color(0xFFFFA94D) : const Color(0xFFE8801A);
      case ChartScheme.mono:
        up = palette.ink;
        down = palette.muted;
    }
    return ChartColors(
      up: up,
      down: down,
      neutral: palette.muted,
      grid: palette.line.withValues(alpha: 0.8),
      text: palette.muted,
      crosshair: palette.ink.withValues(alpha: 0.45),
      chip: palette.ink,
      chipText: palette.background,
      surface: palette.surface,
      border: palette.line,
    );
  }

  static Color overlay(ChartOverlay overlay) {
    switch (overlay) {
      case ChartOverlay.sma20:
        return const Color(0xFFF59E0B);
      case ChartOverlay.sma50:
        return const Color(0xFF8B5CF6);
      case ChartOverlay.ema20:
        return const Color(0xFF3B82F6);
      case ChartOverlay.bollinger:
        return const Color(0xFF64748B);
      case ChartOverlay.vwap:
        return const Color(0xFFEC4899);
    }
  }

  static const rsi = Color(0xFF8B5CF6);

  Color biasColor(PatternBias bias) {
    switch (bias) {
      case PatternBias.bullish:
        return up;
      case PatternBias.bearish:
        return down;
      case PatternBias.neutral:
        return neutral;
    }
  }
}
