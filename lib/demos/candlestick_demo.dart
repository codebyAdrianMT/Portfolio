import 'package:flutter/material.dart';

import '../core/layout.dart';
import '../core/theme.dart';
import 'candle_chart.dart';
import 'candle_painter.dart';
import 'candle_strings.dart';
import 'candles.dart';
import 'chart_geometry.dart';
import 'chart_menus.dart';
import 'chart_settings.dart';
import 'chart_style.dart';
import 'formations.dart';
import 'indicators.dart';

class CandlePreview extends StatelessWidget {
  const CandlePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ChartColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth < 360 ? 34 : 48;
        return CustomPaint(
          size: constraints.biggest,
          painter: CandlePreviewPainter(colors: colors, count: count),
        );
      },
    );
  }
}

class CandlestickDemo extends StatefulWidget {
  const CandlestickDemo({super.key});

  @override
  State<CandlestickDemo> createState() => _CandlestickDemoState();
}

class _CandlestickDemoState extends State<CandlestickDemo> {
  final ChartController _controller = ChartController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  ChartSettings get _settings => _controller.settings;

  void _update(ChartSettings next) => _controller.update(next);

  List<MenuEntry> _styleEntries(BuildContext context, CandleStrings t) {
    return [
      MenuHeading(t.chartType),
      for (final style in ChartStyle.values)
        MenuOption(
          label: t.styleName(style),
          selected: _settings.style == style,
          radio: true,
          onTap: () => _update(_settings.copyWith(style: style)),
        ),
      const MenuDivider(),
      MenuHeading(t.colorsHeading),
      for (final scheme in ChartScheme.values)
        MenuOption(
          label: t.schemeName(scheme),
          selected: _settings.scheme == scheme,
          radio: true,
          trailing: _SchemeDots(colors: ChartColors.of(context, scheme)),
          onTap: () => _update(_settings.copyWith(scheme: scheme)),
        ),
      const MenuDivider(),
      MenuHeading(t.displayHeading),
      MenuOption(
        label: t.showGrid,
        selected: _settings.grid,
        onTap: () => _update(_settings.copyWith(grid: !_settings.grid)),
      ),
      MenuOption(
        label: t.showLastPrice,
        selected: _settings.lastPrice,
        onTap: () => _update(_settings.copyWith(lastPrice: !_settings.lastPrice)),
      ),
      MenuOption(
        label: t.showCrosshair,
        selected: _settings.crosshair,
        onTap: () => _update(_settings.copyWith(crosshair: !_settings.crosshair)),
      ),
      MenuOption(
        label: t.showInfo,
        selected: _settings.info,
        onTap: () => _update(_settings.copyWith(info: !_settings.info)),
      ),
    ];
  }

  List<MenuEntry> _indicatorEntries(CandleStrings t) {
    return [
      MenuHeading(t.overlaysHeading),
      for (final overlay in ChartOverlay.values)
        MenuOption(
          label: t.overlayName(overlay),
          selected: _settings.overlays.contains(overlay),
          trailing: SizedBox(
            width: 18,
            height: 3,
            child: ColoredBox(color: ChartColors.overlay(overlay)),
          ),
          onTap:
              () => _update(
                _settings.copyWith(overlays: ChartSettings.toggled(_settings.overlays, overlay)),
              ),
        ),
      const MenuDivider(),
      MenuHeading(t.panelsHeading),
      for (final panel in SubPanel.values)
        MenuOption(
          label: t.panelName(panel),
          selected: _settings.panels.contains(panel),
          onTap:
              () => _update(
                _settings.copyWith(panels: ChartSettings.toggled(_settings.panels, panel)),
              ),
        ),
    ];
  }

  List<MenuEntry> _patternEntries(BuildContext context, CandleStrings t) {
    final available = _settings.style.supportsPatterns;
    final colors = ChartColors.of(context, _settings.scheme);
    return [
      MenuAction(
        label: t.selectAll,
        icon: Icons.done_all_rounded,
        enabled: available,
        onTap:
            () => _update(
              _settings.copyWith(
                patterns: {...PatternKind.values},
                formations: {...FormationKind.values},
              ),
            ),
      ),
      MenuAction(
        label: t.selectNone,
        icon: Icons.remove_done_rounded,
        enabled: available,
        onTap: () => _update(_settings.copyWith(patterns: {}, formations: {})),
      ),
      const MenuDivider(),
      MenuHeading(t.candlePatterns),
      for (final kind in PatternKind.values)
        MenuOption(
          label: t.kindName(kind),
          selected: _settings.patterns.contains(kind),
          enabled: available,
          trailing: SizedBox(
            width: 28,
            height: 16,
            child: CustomPaint(painter: _KindGlyphPainter(kind: kind, colors: colors)),
          ),
          onTap:
              () => _update(
                _settings.copyWith(patterns: ChartSettings.toggled(_settings.patterns, kind)),
              ),
        ),
      const MenuDivider(),
      MenuHeading(t.formationsHeading),
      for (final kind in FormationKind.values)
        MenuOption(
          label: t.formationName(kind),
          selected: _settings.formations.contains(kind),
          enabled: available,
          trailing: SizedBox(
            width: 10,
            height: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: colors.biasColor(kind.bias)),
            ),
          ),
          onTap:
              () => _update(
                _settings.copyWith(formations: ChartSettings.toggled(_settings.formations, kind)),
              ),
        ),
    ];
  }

  static const _toolIcons = {
    DrawingTool.cursor: Icons.near_me_outlined,
    DrawingTool.trendLine: Icons.show_chart_rounded,
    DrawingTool.horizontalLine: Icons.horizontal_rule_rounded,
    DrawingTool.rectangle: Icons.crop_square_rounded,
    DrawingTool.fibonacci: Icons.format_line_spacing_rounded,
    DrawingTool.brush: Icons.brush_outlined,
  };

  List<MenuEntry> _drawEntries(BuildContext context, CandleStrings t) {
    final palette = context.palette;
    return [
      MenuHeading(t.toolsHeading),
      for (final tool in DrawingTool.values)
        MenuOption(
          label: t.toolName(tool),
          selected: _controller.tool == tool,
          radio: true,
          closes: true,
          trailing: Icon(_toolIcons[tool], size: 18, color: palette.muted),
          onTap: () {
            if (tool == DrawingTool.cursor) {
              if (_controller.tool != DrawingTool.cursor) {
                _controller.selectTool(_controller.tool);
              }
            } else if (_controller.tool != tool) {
              _controller.selectTool(tool);
            }
          },
        ),
      const MenuDivider(),
      MenuHeading(t.colorHeading),
      MenuSwatches(
        colors: ChartController.drawingColors,
        selected: _controller.color,
        onSelected: _controller.selectColor,
      ),
      const MenuDivider(),
      MenuAction(
        label: t.undo,
        icon: Icons.undo_rounded,
        enabled: _controller.drawings.isNotEmpty,
        onTap: _controller.undo,
      ),
      MenuAction(
        label: t.clearAll,
        icon: Icons.delete_outline_rounded,
        enabled: _controller.drawings.isNotEmpty,
        onTap: _controller.clear,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = CandleStrings.of(context);
    final palette = context.palette;
    final wide = Layout.width(context) >= 700;
    final pad = wide ? 32.0 : 18.0;

    final toolbar = ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final settings = _controller.settings;
        final patternCount =
            settings.style.supportsPatterns
                ? settings.patterns.length + settings.formations.length
                : 0;
        final buttons = <Widget>[
          ChartMenuButton(
            label: t.styleLabel,
            icon: Icons.palette_outlined,
            listenable: _controller,
            entries: () => _styleEntries(context, t),
          ),
          ChartMenuButton(
            label: t.indicators,
            icon: Icons.stacked_line_chart_rounded,
            listenable: _controller,
            badge: _countBadge(settings.overlays.length + settings.panels.length),
            entries: () => _indicatorEntries(t),
          ),
          ChartMenuButton(
            label: t.patterns,
            icon: Icons.insights_rounded,
            listenable: _controller,
            badge: _countBadge(patternCount),
            entries: () => _patternEntries(context, t),
          ),
          ChartMenuButton(
            label: t.draw,
            icon: Icons.draw_outlined,
            listenable: _controller,
            active: _controller.tool != DrawingTool.cursor,
            badge: _countBadge(_controller.drawings.length),
            entries: () => _drawEntries(context, t),
          ),
        ];
        if (wide) {
          return Wrap(spacing: 10, runSpacing: 8, children: buttons);
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                buttons[i],
              ],
            ],
          ),
        );
      },
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(pad, pad, pad, wide ? 22 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.title, style: AppType.display(context, wide ? 34 : 24, height: 1.1)),
                const SizedBox(height: 8),
                Text(t.subtitle.toUpperCase(), style: AppType.label(context)),
              ],
            ),
          ),
          SizedBox(height: wide ? 20 : 14),
          toolbar,
          SizedBox(height: wide ? 18 : 10),
          Expanded(child: CandleChart(controller: _controller)),
          const SizedBox(height: 10),
          Text(
            t.disclaimer,
            style: AppType.body(context, size: 12, height: 1.4, color: palette.muted),
          ),
        ],
      ),
    );
  }

  String? _countBadge(int count) => count > 0 ? '$count' : null;
}

class _SchemeDots extends StatelessWidget {
  const _SchemeDots({required this.colors});

  final ChartColors colors;

  @override
  Widget build(BuildContext context) {
    Widget dot(Color color) {
      return SizedBox(
        width: 12,
        height: 12,
        child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [dot(colors.up), const SizedBox(width: 4), dot(colors.down)],
    );
  }
}

class _KindGlyphPainter extends CustomPainter {
  _KindGlyphPainter({required this.kind, required this.colors});

  final PatternKind kind;
  final ChartColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    switch (kind) {
      case PatternKind.hammer:
        paintGlyph(canvas, center, 4.6, kind, PatternBias.bullish, colors.up);
      case PatternKind.engulfing:
        paintGlyph(canvas, center.translate(-6, 0), 4.2, kind, PatternBias.bullish, colors.up);
        paintGlyph(canvas, center.translate(6, 0), 4.2, kind, PatternBias.bearish, colors.down);
      case PatternKind.doji:
        paintGlyph(canvas, center, 4.6, kind, PatternBias.neutral, colors.neutral);
    }
  }

  @override
  bool shouldRepaint(_KindGlyphPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.colors.up != colors.up ||
        oldDelegate.colors.down != colors.down ||
        oldDelegate.colors.neutral != colors.neutral;
  }
}
