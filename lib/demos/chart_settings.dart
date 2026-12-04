import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'candles.dart';
import 'chart_style.dart';
import 'formations.dart';
import 'indicators.dart';

enum ChartScheme { portfolio, classic, blueOrange, mono }

enum SubPanel { volume, rsi }

enum DrawingTool { cursor, trendLine, horizontalLine, rectangle, fibonacci, brush }

class ChartSettings {
  const ChartSettings({
    this.style = ChartStyle.candles,
    this.scheme = ChartScheme.portfolio,
    this.grid = true,
    this.lastPrice = true,
    this.crosshair = true,
    this.info = true,
    this.overlays = const {ChartOverlay.sma20},
    this.panels = const {SubPanel.volume},
    this.patterns = const {PatternKind.hammer, PatternKind.engulfing, PatternKind.doji},
    this.formations = const {
      FormationKind.ascendingTriangle,
      FormationKind.descendingTriangle,
      FormationKind.symmetricalTriangle,
      FormationKind.risingWedge,
      FormationKind.fallingWedge,
      FormationKind.bullFlag,
      FormationKind.bearFlag,
      FormationKind.doubleTop,
      FormationKind.doubleBottom,
    },
  });

  final ChartStyle style;
  final ChartScheme scheme;
  final bool grid;
  final bool lastPrice;
  final bool crosshair;
  final bool info;
  final Set<ChartOverlay> overlays;
  final Set<SubPanel> panels;
  final Set<PatternKind> patterns;
  final Set<FormationKind> formations;

  ChartSettings copyWith({
    ChartStyle? style,
    ChartScheme? scheme,
    bool? grid,
    bool? lastPrice,
    bool? crosshair,
    bool? info,
    Set<ChartOverlay>? overlays,
    Set<SubPanel>? panels,
    Set<PatternKind>? patterns,
    Set<FormationKind>? formations,
  }) {
    return ChartSettings(
      style: style ?? this.style,
      scheme: scheme ?? this.scheme,
      grid: grid ?? this.grid,
      lastPrice: lastPrice ?? this.lastPrice,
      crosshair: crosshair ?? this.crosshair,
      info: info ?? this.info,
      overlays: overlays ?? this.overlays,
      panels: panels ?? this.panels,
      patterns: patterns ?? this.patterns,
      formations: formations ?? this.formations,
    );
  }

  List<SubPanel> get orderedPanels => [
    for (final panel in SubPanel.values)
      if (panels.contains(panel)) panel,
  ];

  Set<PatternKind> get visiblePatterns => style.supportsPatterns ? patterns : const {};

  static Set<T> toggled<T>(Set<T> set, T value) {
    final next = {...set};
    if (!next.remove(value)) next.add(value);
    return next;
  }
}

class ChartPoint {
  const ChartPoint(this.position, this.price);

  final double position;
  final double price;
}

class ChartDrawing {
  const ChartDrawing({required this.tool, required this.color, required this.points});

  final DrawingTool tool;
  final Color color;
  final List<ChartPoint> points;

  ChartDrawing withPoints(List<ChartPoint> next) {
    return ChartDrawing(tool: tool, color: color, points: next);
  }
}

class ChartController extends ChangeNotifier {
  static const drawingColors = [
    Color(0xFF14B8A6),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFF64748B),
  ];

  ChartSettings _settings = const ChartSettings();
  DrawingTool _tool = DrawingTool.cursor;
  Color _color = drawingColors.first;
  final List<ChartDrawing> _drawings = [];

  ChartSettings get settings => _settings;

  DrawingTool get tool => _tool;

  Color get color => _color;

  List<ChartDrawing> get drawings => List.unmodifiable(_drawings);

  void update(ChartSettings next) {
    _settings = next;
    notifyListeners();
  }

  void selectTool(DrawingTool tool) {
    _tool = _tool == tool ? DrawingTool.cursor : tool;
    notifyListeners();
  }

  void selectColor(Color color) {
    _color = color;
    notifyListeners();
  }

  void add(ChartDrawing drawing) {
    _drawings.add(drawing);
    _tool = DrawingTool.cursor;
    notifyListeners();
  }

  void undo() {
    if (_drawings.isEmpty) return;
    _drawings.removeLast();
    notifyListeners();
  }

  void clear() {
    if (_drawings.isEmpty) return;
    _drawings.clear();
    notifyListeners();
  }
}
