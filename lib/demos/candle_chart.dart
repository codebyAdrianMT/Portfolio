import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/layout.dart';
import '../core/theme.dart';
import '../widgets/cursor.dart';
import '../widgets/scroll_activity.dart';
import 'candle_painter.dart';
import 'candle_strings.dart';
import 'candles.dart';
import 'chart_geometry.dart';
import 'chart_settings.dart';
import 'formations.dart';
import 'indicators.dart';

bool get _touchPlatform => const {
  TargetPlatform.android,
  TargetPlatform.iOS,
  TargetPlatform.fuchsia,
}.contains(defaultTargetPlatform);

class CandleChart extends StatefulWidget {
  const CandleChart({super.key, required this.controller});

  final ChartController controller;

  @override
  State<CandleChart> createState() => _CandleChartState();
}

class _CandleChartState extends State<CandleChart> with TickerProviderStateMixin {
  static const _minSpan = 10.0;
  static const _zoomStep = 0.72;

  final List<Candle> _candles = CandleSample.candles;
  final Map<int, PatternMark> _marks = CandleSample.marks;
  final List<Formation> _formations = FormationSample.formations;
  final IndicatorSet _indicators = IndicatorSet.sample;

  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Ticker _fling = createTicker(_onFling);

  ChartGeometry? _geometry;
  bool _ready = false;
  bool _revealStarted = false;
  double _start = 0;
  double _span = 60;
  double _initialStart = 0;
  double _initialSpan = 60;
  Offset? _cursor;
  bool _pinned = false;
  bool _dragging = false;
  double _gestureSpan = 60;
  double _anchorIndex = 0;
  int _lastPointers = 0;
  double _flingVelocity = 0;
  Duration _flingLast = Duration.zero;
  late var _lastStyle = widget.controller.settings.style;
  late var _lastTool = widget.controller.tool;
  final Set<int> _pointers = {};
  int? _drawPointer;
  ChartDrawing? _draft;

  ChartController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onController);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_revealStarted) return;
    _revealStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else {
      _reveal.forward();
    }
  }

  @override
  void didUpdateWidget(CandleChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_onController);
    widget.controller.addListener(_onController);
  }

  void _onController() {
    final style = _controller.settings.style;
    final tool = _controller.tool;
    if (style != _lastStyle && !MediaQuery.disableAnimationsOf(context)) {
      _reveal.forward(from: 0);
    }
    if (tool != _lastTool && _draft != null) {
      _draft = null;
      _drawPointer = null;
    }
    if (tool != DrawingTool.cursor && tool != _lastTool) {
      _pinned = false;
      _cursor = null;
    }
    _lastStyle = style;
    _lastTool = tool;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onController);
    _fling.dispose();
    _reveal.dispose();
    super.dispose();
  }

  double get _total => _candles.length.toDouble();

  bool get _drawing => _controller.tool != DrawingTool.cursor;

  void _ensureView(Size size) {
    if (_ready) return;
    _ready = true;
    final plotWidth = math.max(size.width - 68, 80);
    _span = (plotWidth / 7.5).clamp(24.0, 64.0).toDouble().clamp(_minSpan, _total).toDouble();
    _start = _total - _span;
    _initialStart = _start;
    _initialSpan = _span;
  }

  void _zoomAround(double anchorIndex, double fraction, double span) {
    final next = span.clamp(_minSpan, _total).toDouble();
    _span = next;
    _start = (anchorIndex - fraction * next).clamp(0.0, _total - next).toDouble();
  }

  void _stopFling() {
    if (_fling.isActive) _fling.stop();
    _flingVelocity = 0;
  }

  void _onFling(Duration elapsed) {
    final dt =
        _flingLast == Duration.zero
            ? 0.016
            : ((elapsed - _flingLast).inMicroseconds / 1000000).clamp(0.0, 0.05).toDouble();
    _flingLast = elapsed;
    final before = _start;
    setState(() {
      _start = (_start + _flingVelocity * dt).clamp(0.0, _total - _span).toDouble();
    });
    _flingVelocity *= math.exp(-dt * 3.2);
    if (_flingVelocity.abs() < 0.6 || before == _start) _stopFling();
  }

  void _scaleStart(ScaleStartDetails details) {
    final geometry = _geometry;
    if (geometry == null) return;
    _stopFling();
    _gestureSpan = _span;
    _anchorIndex = geometry.positionOfX(details.localFocalPoint.dx);
    _lastPointers = details.pointerCount;
    setState(() {
      _dragging = true;
      _pinned = false;
      _cursor = null;
    });
  }

  void _scaleUpdate(ScaleUpdateDetails details) {
    final geometry = _geometry;
    if (geometry == null) return;
    if (details.pointerCount != _lastPointers) {
      _lastPointers = details.pointerCount;
      _gestureSpan = _span;
      _anchorIndex = geometry.positionOfX(details.localFocalPoint.dx);
      return;
    }
    if (_drawing && details.pointerCount == 1) return;
    final fraction = (details.localFocalPoint.dx - geometry.plot.left) / geometry.plot.width;
    setState(() => _zoomAround(_anchorIndex, fraction, _gestureSpan / details.scale));
  }

  void _scaleEnd(ScaleEndDetails details) {
    final geometry = _geometry;
    setState(() => _dragging = false);
    if (geometry == null || details.pointerCount > 0) return;
    if (_drawing) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    final velocity = -details.velocity.pixelsPerSecond.dx / geometry.candleWidth;
    if (velocity.abs() < 3) return;
    _flingVelocity = velocity.clamp(-260.0, 260.0).toDouble();
    _flingLast = Duration.zero;
    _fling.start();
  }

  void _onSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (resolved) {
      final scroll = resolved as PointerScrollEvent;
      final geometry = _geometry;
      if (geometry == null) return;
      _stopFling();
      final delta = scroll.scrollDelta;
      setState(() {
        if (delta.dx.abs() > delta.dy.abs()) {
          _start = (_start + delta.dx / geometry.candleWidth).clamp(0.0, _total - _span).toDouble();
        } else {
          final x = scroll.localPosition.dx;
          final fraction =
              ((x - geometry.plot.left) / geometry.plot.width).clamp(0.0, 1.0).toDouble();
          _zoomAround(geometry.positionOfX(x), fraction, _span * math.exp(delta.dy * 0.0014));
        }
      });
    });
  }

  Offset _clampToPlot(Offset point, ChartGeometry geometry) {
    return Offset(
      point.dx.clamp(geometry.plot.left, geometry.plot.right).toDouble(),
      point.dy.clamp(geometry.plot.top, geometry.plot.bottom).toDouble(),
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointers.add(event.pointer);
    if (_pointers.length > 1) {
      if (_draft != null) setState(() => _draft = null);
      _drawPointer = null;
      return;
    }
    if (!_drawing) return;
    if (event.kind == PointerDeviceKind.mouse && event.buttons != kPrimaryButton) return;
    final geometry = _geometry;
    if (geometry == null || !geometry.plot.contains(event.localPosition)) return;
    _stopFling();
    final point = geometry.pointAt(event.localPosition);
    final tool = _controller.tool;
    setState(() {
      _drawPointer = event.pointer;
      _pinned = false;
      _cursor = event.localPosition;
      _draft = ChartDrawing(
        tool: tool,
        color: _controller.color,
        points:
            tool == DrawingTool.brush || tool == DrawingTool.horizontalLine
                ? [point]
                : [point, point],
      );
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _drawPointer) return;
    final geometry = _geometry;
    final draft = _draft;
    if (geometry == null || draft == null) return;
    final local = _clampToPlot(event.localPosition, geometry);
    final point = geometry.pointAt(local);
    setState(() {
      _cursor = local;
      switch (draft.tool) {
        case DrawingTool.brush:
          final last = geometry.offsetOf(draft.points.last);
          if ((last - local).distance >= 1.5) {
            _draft = draft.withPoints([...draft.points, point]);
          }
        case DrawingTool.horizontalLine:
          _draft = draft.withPoints([point]);
        default:
          _draft = draft.withPoints([draft.points.first, point]);
      }
    });
  }

  void _onPointerUp(PointerUpEvent event) {
    _pointers.remove(event.pointer);
    if (event.pointer != _drawPointer) return;
    _drawPointer = null;
    final geometry = _geometry;
    final draft = _draft;
    setState(() {
      _draft = null;
      if (event.kind == PointerDeviceKind.touch) _cursor = null;
    });
    if (geometry == null || draft == null) return;
    final valid = switch (draft.tool) {
      DrawingTool.horizontalLine => true,
      DrawingTool.brush => draft.points.length >= 3,
      _ =>
        (geometry.offsetOf(draft.points.first) - geometry.offsetOf(draft.points.last)).distance >=
            6,
    };
    if (valid) _controller.add(draft);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _pointers.remove(event.pointer);
    if (event.pointer != _drawPointer) return;
    _drawPointer = null;
    setState(() {
      _draft = null;
      if (event.kind == PointerDeviceKind.touch) _cursor = null;
    });
  }

  void _zoomBy(double factor) {
    _stopFling();
    setState(() {
      final anchor = _start + _span / 2;
      _zoomAround(anchor, 0.5, _span * factor);
      _pinned = false;
      _cursor = null;
    });
  }

  void _resetView() {
    _stopFling();
    setState(() {
      _span = _initialSpan;
      _start = _initialStart;
      _pinned = false;
      _cursor = null;
    });
  }

  void _onHover(PointerHoverEvent event) {
    if (_pinned || _dragging) return;
    setState(() => _cursor = event.localPosition);
  }

  void _onExit() {
    if (_pinned || _cursor == null || _draft != null) return;
    setState(() => _cursor = null);
  }

  void _onTapUp(TapUpDetails details) {
    final geometry = _geometry;
    if (geometry == null || details.kind != PointerDeviceKind.touch || _drawing) return;
    final index = geometry.indexAtX(details.localPosition.dx);
    final current = _cursor == null ? null : geometry.indexAtX(_cursor!.dx);
    setState(() {
      if (index == null || (_pinned && current == index)) {
        _pinned = false;
        _cursor = null;
      } else {
        _pinned = true;
        _cursor = details.localPosition;
      }
    });
  }

  String _hint(CandleStrings t) {
    final settings = _controller.settings;
    final tool = _controller.tool;
    if (tool == DrawingTool.horizontalLine) {
      return _touchPlatform ? t.hintPlaceTouch : t.hintPlacePointer;
    }
    if (tool != DrawingTool.cursor) {
      return _touchPlatform ? t.hintDrawTouch : t.hintDrawPointer;
    }
    if (!settings.style.supportsPatterns) return t.patternsUnavailable;
    return _touchPlatform ? t.hintTouch : t.hintPointer;
  }

  int _stripIndex() {
    final geometry = _geometry;
    final cursor = _dragging && !_drawing ? null : _cursor;
    if (geometry != null &&
        cursor != null &&
        _draft == null &&
        cursor.dy >= geometry.plot.top &&
        cursor.dy <= geometry.contentBottom) {
      final index = geometry.indexAtX(cursor.dx);
      if (index != null) return index;
    }
    return _candles.length - 1;
  }

  PatternMark? _visibleMark(int index, ChartSettings settings) {
    final mark = _marks[index];
    return mark != null && settings.visiblePatterns.contains(mark.kind) ? mark : null;
  }

  List<Formation> _visibleFormations(int index, ChartSettings settings) {
    if (!settings.style.supportsPatterns) return const [];
    return [
      for (final formation in _formations)
        if (formation.contains(index) && settings.formations.contains(formation.kind)) formation,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = CandleStrings.of(context);
    final palette = context.palette;
    final settings = _controller.settings;
    final colors = ChartColors.of(context, settings.scheme);
    final labelStyle = AppType.body(context, size: 11, height: 1, color: colors.text);
    final chipStyle = AppType.body(
      context,
      size: 11,
      height: 1,
      color: colors.chipText,
      weight: FontWeight.w600,
    );
    final hint = _hint(t);
    final drawn = settings.style.usesHeikinAshi ? CandleSample.heikinAshi : _candles;
    final drawings = _controller.drawings;
    final compact = Layout.width(context) < 560;

    return Column(
      children: [
        if (compact && settings.info) ...[
          _InfoStrip(
            candle: _candles[_stripIndex()],
            mark: _visibleMark(_stripIndex(), settings),
            formations: _visibleFormations(_stripIndex(), settings),
            strings: t,
            colors: colors,
          ),
          const SizedBox(height: 10),
        ],
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              _ensureView(size);
              final geometry = ChartGeometry(
                candles: drawn,
                size: size,
                start: _start,
                span: _span,
                panels: settings.orderedPanels,
                extra: _indicators.seriesFor(settings.overlays),
              );
              _geometry = geometry;
              final cursor = _dragging && !_drawing ? null : _cursor;
              final index =
                  cursor == null ||
                          _draft != null ||
                          cursor.dy < geometry.plot.top ||
                          cursor.dy > geometry.contentBottom
                      ? null
                      : geometry.indexAtX(cursor.dx);

              return Semantics(
                label: t.chartLabel,
                image: true,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: palette.line),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Listener(
                            onPointerSignal: _onSignal,
                            onPointerDown: _onPointerDown,
                            onPointerMove: _onPointerMove,
                            onPointerUp: _onPointerUp,
                            onPointerCancel: _onPointerCancel,
                            child: MouseRegion(
                              cursor: SystemMouseCursors.precise,
                              onHover: _onHover,
                              onExit: (_) => _onExit(),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onScaleStart: _scaleStart,
                                onScaleUpdate: _scaleUpdate,
                                onScaleEnd: _scaleEnd,
                                onTapUp: _onTapUp,
                                child: CustomPaint(
                                  size: size,
                                  painter: CandlePainter(
                                    geometry: geometry,
                                    source: _candles,
                                    settings: settings,
                                    marks: _marks,
                                    formations: _formations,
                                    indicators: _indicators,
                                    drawings: drawings,
                                    draft: _draft,
                                    colors: colors,
                                    labelStyle: labelStyle,
                                    chipStyle: chipStyle,
                                    dateLabel: t.date,
                                    formationLabel: t.formationName,
                                    volumeLabel: t.volume,
                                    cursor: cursor,
                                    reveal: _reveal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (index != null && !compact && settings.info)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomSingleChildLayout(
                                delegate: _TooltipLayout(
                                  anchor: Offset(geometry.xOfIndex(index), cursor!.dy),
                                ),
                                child: _Tooltip(
                                  candle: _candles[index],
                                  mark: _visibleMark(index, settings),
                                  formations: _visibleFormations(index, settings),
                                  values: _valuesAt(index, settings),
                                  strings: t,
                                  colors: colors,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (compact) ...[
          SizedBox(
            width: double.infinity,
            child: Text(hint, style: AppType.body(context, size: 13, height: 1.4)),
          ),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerRight, child: _zoomControls(t)),
        ] else
          Row(
            children: [
              Expanded(child: Text(hint, style: AppType.body(context, size: 13, height: 1.4))),
              const SizedBox(width: 12),
              _zoomControls(t),
            ],
          ),
      ],
    );
  }

  List<_ValueRow> _valuesAt(int index, ChartSettings settings) {
    final rows = <_ValueRow>[];
    String number(double? value) => value == null ? '–' : value.toStringAsFixed(2);
    for (final overlay in ChartOverlay.values) {
      if (!settings.overlays.contains(overlay)) continue;
      final color = ChartColors.overlay(overlay);
      switch (overlay) {
        case ChartOverlay.sma20:
          rows.add(_ValueRow('SMA 20', number(_indicators.sma20[index]), color));
        case ChartOverlay.sma50:
          rows.add(_ValueRow('SMA 50', number(_indicators.sma50[index]), color));
        case ChartOverlay.ema20:
          rows.add(_ValueRow('EMA 20', number(_indicators.ema20[index]), color));
        case ChartOverlay.vwap:
          rows.add(_ValueRow('VWAP', number(_indicators.vwap[index]), color));
        case ChartOverlay.bollinger:
          final upper = _indicators.bollinger.upper[index];
          final lower = _indicators.bollinger.lower[index];
          rows.add(
            _ValueRow(
              'BB 20',
              upper == null || lower == null
                  ? '–'
                  : '${lower.toStringAsFixed(2)} – ${upper.toStringAsFixed(2)}',
              color,
            ),
          );
      }
    }
    if (settings.panels.contains(SubPanel.rsi)) {
      final value = _indicators.rsi[index];
      rows.add(
        _ValueRow('RSI 14', value == null ? '–' : value.toStringAsFixed(1), ChartColors.rsi),
      );
    }
    return rows;
  }

  Widget _zoomControls(CandleStrings t) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconAction(
          label: t.zoomOut,
          icon: Icons.remove_rounded,
          onPressed: () => _zoomBy(1 / _zoomStep),
        ),
        const SizedBox(width: 8),
        _IconAction(label: t.zoomIn, icon: Icons.add_rounded, onPressed: () => _zoomBy(_zoomStep)),
        const SizedBox(width: 8),
        _IconAction(label: t.resetView, icon: Icons.restart_alt_rounded, onPressed: _resetView),
      ],
    );
  }
}

class _ValueRow {
  const _ValueRow(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;
}

class _TooltipLayout extends SingleChildLayoutDelegate {
  const _TooltipLayout({required this.anchor});

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final width = math.min(260.0, constraints.maxWidth - 16);
    return BoxConstraints(maxWidth: math.max(width, 120), maxHeight: constraints.maxHeight - 16);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxX = math.max(8.0, size.width - childSize.width - 8);
    final maxY = math.max(8.0, size.height - childSize.height - 8);
    var x = anchor.dx + 18;
    if (x + childSize.width > size.width - 8) x = anchor.dx - 18 - childSize.width;
    final y = anchor.dy - childSize.height / 2;
    return Offset(x.clamp(8.0, maxX).toDouble(), y.clamp(8.0, maxY).toDouble());
  }

  @override
  bool shouldRelayout(_TooltipLayout oldDelegate) {
    return oldDelegate.anchor != anchor;
  }
}

class _InfoStrip extends StatelessWidget {
  const _InfoStrip({
    required this.candle,
    required this.mark,
    required this.formations,
    required this.strings,
    required this.colors,
  });

  final Candle candle;
  final PatternMark? mark;
  final List<Formation> formations;
  final CandleStrings strings;
  final ChartColors colors;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final change = candle.changePercent;
    final sign = change >= 0 ? '+' : '';

    Widget pair(String key, String value) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(key, style: AppType.label(context, size: 11)),
          const SizedBox(width: 5),
          Text(
            value,
            style: AppType.body(
              context,
              size: 13,
              height: 1.2,
              color: palette.ink,
              weight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    Widget tag(String label, Color color) {
      return Padding(
        padding: const EdgeInsets.only(left: 6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.7)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Text(
              label,
              style: AppType.body(
                context,
                size: 11,
                height: 1.2,
                color: color,
                weight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    final markData = mark;
    return Semantics(
      label:
          '${strings.date(candle.index, withYear: true)}, O ${candle.open.toStringAsFixed(2)}, '
          'H ${candle.high.toStringAsFixed(2)}, L ${candle.low.toStringAsFixed(2)}, '
          'C ${candle.close.toStringAsFixed(2)}',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: palette.line),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 18,
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        pair('O', candle.open.toStringAsFixed(2)),
                        const SizedBox(width: 12),
                        pair('H', candle.high.toStringAsFixed(2)),
                        const SizedBox(width: 12),
                        pair('L', candle.low.toStringAsFixed(2)),
                        const SizedBox(width: 12),
                        pair('C', candle.close.toStringAsFixed(2)),
                        const SizedBox(width: 12),
                        Text(
                          '$sign${change.toStringAsFixed(2)}%',
                          style: AppType.body(
                            context,
                            size: 13,
                            height: 1.2,
                            color: candle.bullish ? colors.up : colors.down,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 22,
                  child: Row(
                    children: [
                      Text(
                        strings.date(candle.index, withYear: true).toUpperCase(),
                        style: AppType.label(context, size: 10),
                      ),
                      Expanded(
                        child: ClipRect(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const NeverScrollableScrollPhysics(),
                            child: Row(
                              children: [
                                if (markData != null)
                                  tag(
                                    strings.kindName(markData.kind),
                                    colors.biasColor(markData.bias),
                                  ),
                                for (final formation in formations)
                                  tag(
                                    strings.formationName(formation.kind),
                                    colors.biasColor(formation.bias),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({
    required this.candle,
    required this.mark,
    required this.formations,
    required this.values,
    required this.strings,
    required this.colors,
  });

  final Candle candle;
  final PatternMark? mark;
  final List<Formation> formations;
  final List<_ValueRow> values;
  final CandleStrings strings;
  final ChartColors colors;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final change = candle.changePercent;
    final changeColor = candle.bullish ? colors.up : colors.down;
    final sign = change >= 0 ? '+' : '';

    Widget cell(String label, String value) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: AppType.label(context, size: 10)),
            const SizedBox(height: 3),
            Text(value, style: AppType.display(context, 15, weight: FontWeight.w500, height: 1.1)),
          ],
        ),
      );
    }

    Widget section(List<Widget> children) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.line))),
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ),
      );
    }

    Widget biasTag(PatternBias bias) {
      return Text(
        strings.biasName(bias).toUpperCase(),
        style: AppType.label(context, size: 10, color: colors.biasColor(bias)),
      );
    }

    final markData = mark;
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.date(candle.index, withYear: true),
                    style: AppType.label(context, color: palette.ink, size: 11),
                  ),
                ),
                Text(
                  '$sign${change.toStringAsFixed(2)}%',
                  style: AppType.display(context, 14, color: changeColor, height: 1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                cell(strings.open, candle.open.toStringAsFixed(2)),
                cell(strings.close, candle.close.toStringAsFixed(2)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                cell(strings.high, candle.high.toStringAsFixed(2)),
                cell(strings.low, candle.low.toStringAsFixed(2)),
              ],
            ),
            const SizedBox(height: 10),
            Row(children: [cell(strings.volume, candle.volume.toStringAsFixed(0)), const Spacer()]),
            if (values.isNotEmpty)
              section([
                for (final row in values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14,
                          child: Center(
                            child: SizedBox(
                              width: 8,
                              height: 3,
                              child: ColoredBox(color: row.color),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            row.label,
                            style: AppType.body(context, size: 12.5, height: 1.2),
                          ),
                        ),
                        Text(
                          row.value,
                          style: AppType.body(
                            context,
                            size: 12.5,
                            height: 1.2,
                            color: palette.ink,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ]),
            if (markData != null)
              section([
                Row(
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CustomPaint(
                        painter: _TooltipGlyphPainter(mark: markData, colors: colors),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      strings.kindName(markData.kind),
                      style: AppType.display(context, 14, height: 1),
                    ),
                    const SizedBox(width: 8),
                    biasTag(markData.bias),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  strings.markText(markData),
                  style: AppType.body(context, size: 12.5, height: 1.45),
                ),
              ]),
            if (formations.isNotEmpty)
              section([
                for (var i = 0; i < formations.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          strings.formationName(formations[i].kind),
                          style: AppType.display(context, 14, height: 1.1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      biasTag(formations[i].bias),
                    ],
                  ),
                  if (i == 0) ...[
                    const SizedBox(height: 6),
                    Text(
                      strings.formationText(formations[i].kind),
                      style: AppType.body(context, size: 12.5, height: 1.45),
                    ),
                  ],
                ],
              ]),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder:
          (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(width: constraints.maxWidth, child: card),
          ),
    );
  }
}

class _TooltipGlyphPainter extends CustomPainter {
  _TooltipGlyphPainter({required this.mark, required this.colors});

  final PatternMark mark;
  final ChartColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    paintGlyph(
      canvas,
      size.center(Offset.zero),
      4.6,
      mark.kind,
      mark.bias,
      colors.biasColor(mark.bias),
    );
  }

  @override
  bool shouldRepaint(_TooltipGlyphPainter oldDelegate) {
    return oldDelegate.mark != mark ||
        oldDelegate.colors.up != colors.up ||
        oldDelegate.colors.down != colors.down;
  }
}

class _IconAction extends StatefulWidget {
  const _IconAction({required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  State<_IconAction> createState() => _IconActionState();
}

class _IconActionState extends State<_IconAction> with HoverGate<_IconAction> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final active = hovered;
    return CursorTarget(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: setHover,
        onShowFocusHighlight: (value) => setState(() => _focus = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: Semantics(
          button: true,
          label: widget.label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            child: ExcludeSemantics(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? palette.ink : Colors.transparent,
                  border: Border.all(
                    color: _focus ? palette.accentText : palette.ink.withValues(alpha: 0.35),
                    width: _focus ? 2 : 1,
                  ),
                ),
                child: Icon(
                  widget.icon,
                  size: 20,
                  color: active ? palette.background : palette.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
