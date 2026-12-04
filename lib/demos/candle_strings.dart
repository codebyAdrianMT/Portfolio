import 'package:flutter/widgets.dart';

import '../core/app_controller.dart';
import 'candles.dart';
import 'chart_settings.dart';
import 'chart_style.dart';
import 'formations.dart';
import 'indicators.dart';

class CandleStrings {
  const CandleStrings({
    required this.title,
    required this.subtitle,
    required this.patterns,
    required this.hammer,
    required this.engulfing,
    required this.doji,
    required this.hammerText,
    required this.engulfingBullishText,
    required this.engulfingBearishText,
    required this.dojiText,
    required this.bullish,
    required this.bearish,
    required this.neutral,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.change,
    required this.volume,
    required this.hintPointer,
    required this.hintTouch,
    required this.hintDrawPointer,
    required this.hintDrawTouch,
    required this.hintPlacePointer,
    required this.hintPlaceTouch,
    required this.disclaimer,
    required this.zoomIn,
    required this.zoomOut,
    required this.resetView,
    required this.chartLabel,
    required this.styleLabel,
    required this.styleCandles,
    required this.styleHollow,
    required this.styleBars,
    required this.styleLine,
    required this.styleArea,
    required this.styleHeikin,
    required this.patternsUnavailable,
    required this.chartType,
    required this.colorsHeading,
    required this.displayHeading,
    required this.schemePortfolio,
    required this.schemeClassic,
    required this.schemeBlueOrange,
    required this.schemeMono,
    required this.showGrid,
    required this.showLastPrice,
    required this.showCrosshair,
    required this.showInfo,
    required this.indicators,
    required this.overlaysHeading,
    required this.panelsHeading,
    required this.sma20,
    required this.sma50,
    required this.ema20,
    required this.bollinger,
    required this.vwap,
    required this.panelVolume,
    required this.panelRsi,
    required this.candlePatterns,
    required this.formationsHeading,
    required this.selectAll,
    required this.selectNone,
    required this.draw,
    required this.toolsHeading,
    required this.colorHeading,
    required this.toolCursor,
    required this.toolTrend,
    required this.toolHorizontal,
    required this.toolRectangle,
    required this.toolFibonacci,
    required this.toolBrush,
    required this.undo,
    required this.clearAll,
    required this.formationNames,
    required this.formationTexts,
    required this.months,
    required this.monthFirst,
  });

  final String title;
  final String subtitle;
  final String patterns;
  final String hammer;
  final String engulfing;
  final String doji;
  final String hammerText;
  final String engulfingBullishText;
  final String engulfingBearishText;
  final String dojiText;
  final String bullish;
  final String bearish;
  final String neutral;
  final String open;
  final String high;
  final String low;
  final String close;
  final String change;
  final String volume;
  final String hintPointer;
  final String hintTouch;
  final String hintDrawPointer;
  final String hintDrawTouch;
  final String hintPlacePointer;
  final String hintPlaceTouch;
  final String disclaimer;
  final String zoomIn;
  final String zoomOut;
  final String resetView;
  final String chartLabel;
  final String styleLabel;
  final String styleCandles;
  final String styleHollow;
  final String styleBars;
  final String styleLine;
  final String styleArea;
  final String styleHeikin;
  final String patternsUnavailable;
  final String chartType;
  final String colorsHeading;
  final String displayHeading;
  final String schemePortfolio;
  final String schemeClassic;
  final String schemeBlueOrange;
  final String schemeMono;
  final String showGrid;
  final String showLastPrice;
  final String showCrosshair;
  final String showInfo;
  final String indicators;
  final String overlaysHeading;
  final String panelsHeading;
  final String sma20;
  final String sma50;
  final String ema20;
  final String bollinger;
  final String vwap;
  final String panelVolume;
  final String panelRsi;
  final String candlePatterns;
  final String formationsHeading;
  final String selectAll;
  final String selectNone;
  final String draw;
  final String toolsHeading;
  final String colorHeading;
  final String toolCursor;
  final String toolTrend;
  final String toolHorizontal;
  final String toolRectangle;
  final String toolFibonacci;
  final String toolBrush;
  final String undo;
  final String clearAll;
  final Map<FormationKind, String> formationNames;
  final Map<FormationKind, String> formationTexts;
  final List<String> months;
  final bool monthFirst;

  static const es = CandleStrings(
    title: 'Gráfica de velas con patrones',
    subtitle: 'Datos simulados · Velas diarias',
    patterns: 'Patrones',
    hammer: 'Martillo',
    engulfing: 'Envolvente',
    doji: 'Doji',
    hammerText:
        'Mecha inferior larga tras una caída: los compradores frenaron la baja. Señal alcista.',
    engulfingBullishText:
        'La vela alcista cubre por completo a la bajista anterior: los compradores toman el control.',
    engulfingBearishText:
        'La vela bajista cubre por completo a la alcista anterior: los vendedores toman el control.',
    dojiText: 'Apertura y cierre casi iguales: indecisión entre compradores y vendedores.',
    bullish: 'Alcista',
    bearish: 'Bajista',
    neutral: 'Neutral',
    open: 'Apertura',
    high: 'Máximo',
    low: 'Mínimo',
    close: 'Cierre',
    change: 'Cambio',
    volume: 'Volumen',
    hintPointer: 'Arrastra para moverte · rueda para acercar · pasa el cursor para ver los datos',
    hintTouch: 'Desliza para moverte · pellizca para acercar · toca una vela para ver los datos',
    hintDrawPointer: 'Arrastra sobre la gráfica para dibujar',
    hintDrawTouch: 'Desliza el dedo sobre la gráfica para dibujar',
    hintPlacePointer: 'Haz clic en la gráfica para colocar la línea',
    hintPlaceTouch: 'Toca la gráfica para colocar la línea',
    disclaimer: 'Demostración con datos simulados. No es una recomendación de inversión.',
    zoomIn: 'Acercar',
    zoomOut: 'Alejar',
    resetView: 'Restablecer vista',
    chartLabel: 'Gráfica de velas interactiva con datos simulados',
    styleLabel: 'Estilo',
    styleCandles: 'Velas',
    styleHollow: 'Huecas',
    styleBars: 'Barras',
    styleLine: 'Línea',
    styleArea: 'Área',
    styleHeikin: 'Heikin-Ashi',
    patternsUnavailable: 'Los patrones y formaciones se muestran en velas, huecas y barras.',
    chartType: 'Tipo de gráfica',
    colorsHeading: 'Colores',
    displayHeading: 'Visualización',
    schemePortfolio: 'Portafolio',
    schemeClassic: 'Clásico verde / rojo',
    schemeBlueOrange: 'Azul / naranja',
    schemeMono: 'Monocromo',
    showGrid: 'Cuadrícula',
    showLastPrice: 'Precio actual',
    showCrosshair: 'Cursor en cruz',
    showInfo: 'Información de la vela',
    indicators: 'Indicadores',
    overlaysHeading: 'Sobre el precio',
    panelsHeading: 'Paneles',
    sma20: 'Media móvil simple 20',
    sma50: 'Media móvil simple 50',
    ema20: 'Media móvil exponencial 20',
    bollinger: 'Bandas de Bollinger',
    vwap: 'VWAP',
    panelVolume: 'Volumen',
    panelRsi: 'RSI (14)',
    candlePatterns: 'Patrones de vela',
    formationsHeading: 'Formaciones',
    selectAll: 'Activar todo',
    selectNone: 'Desactivar todo',
    draw: 'Dibujo',
    toolsHeading: 'Herramientas',
    colorHeading: 'Color',
    toolCursor: 'Cursor',
    toolTrend: 'Línea de tendencia',
    toolHorizontal: 'Línea horizontal',
    toolRectangle: 'Rectángulo',
    toolFibonacci: 'Retroceso de Fibonacci',
    toolBrush: 'Dibujo libre',
    undo: 'Deshacer último',
    clearAll: 'Borrar dibujos',
    formationNames: {
      FormationKind.uptrend: 'Tendencia alcista',
      FormationKind.downtrend: 'Tendencia bajista',
      FormationKind.ascendingTriangle: 'Triángulo ascendente',
      FormationKind.descendingTriangle: 'Triángulo descendente',
      FormationKind.symmetricalTriangle: 'Triángulo simétrico',
      FormationKind.risingWedge: 'Cuña ascendente',
      FormationKind.fallingWedge: 'Cuña descendente',
      FormationKind.bullFlag: 'Bandera alcista',
      FormationKind.bearFlag: 'Bandera bajista',
      FormationKind.doubleTop: 'Doble techo',
      FormationKind.doubleBottom: 'Doble suelo',
    },
    formationTexts: {
      FormationKind.uptrend:
          'Máximos y mínimos cada vez más altos dentro de un canal ascendente: el precio sube de forma sostenida.',
      FormationKind.downtrend:
          'Máximos y mínimos cada vez más bajos dentro de un canal descendente: el precio cae de forma sostenida.',
      FormationKind.ascendingTriangle:
          'Techo plano y mínimos crecientes: los compradores presionan la resistencia. Suele romper al alza.',
      FormationKind.descendingTriangle:
          'Suelo plano y máximos decrecientes: los vendedores presionan el soporte. Suele romper a la baja.',
      FormationKind.symmetricalTriangle:
          'Máximos decrecientes y mínimos crecientes: el rango se estrecha antes de una ruptura en cualquier dirección.',
      FormationKind.risingWedge:
          'El precio sube dentro de líneas que convergen: el impulso se agota. Suele resolverse a la baja.',
      FormationKind.fallingWedge:
          'El precio baja dentro de líneas que convergen: la presión vendedora se agota. Suele resolverse al alza.',
      FormationKind.bullFlag:
          'Subida brusca (asta) seguida de una pausa en un canal inclinado a la baja. Suele continuar al alza.',
      FormationKind.bearFlag:
          'Caída brusca (asta) seguida de una pausa en un canal inclinado al alza. Suele continuar a la baja.',
      FormationKind.doubleTop:
          'El precio toca dos veces la misma resistencia sin superarla: señal de agotamiento alcista.',
      FormationKind.doubleBottom:
          'El precio toca dos veces el mismo soporte sin romperlo: señal de agotamiento bajista.',
    },
    months: ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'],
    monthFirst: false,
  );

  static const en = CandleStrings(
    title: 'Candlestick chart with patterns',
    subtitle: 'Simulated data · Daily candles',
    patterns: 'Patterns',
    hammer: 'Hammer',
    engulfing: 'Engulfing',
    doji: 'Doji',
    hammerText: 'Long lower wick after a drop: buyers stopped the decline. Bullish signal.',
    engulfingBullishText:
        'The bullish candle fully covers the previous bearish one: buyers take control.',
    engulfingBearishText:
        'The bearish candle fully covers the previous bullish one: sellers take control.',
    dojiText: 'Open and close are almost equal: indecision between buyers and sellers.',
    bullish: 'Bullish',
    bearish: 'Bearish',
    neutral: 'Neutral',
    open: 'Open',
    high: 'High',
    low: 'Low',
    close: 'Close',
    change: 'Change',
    volume: 'Volume',
    hintPointer: 'Drag to move · scroll to zoom · hover to read the data',
    hintTouch: 'Swipe to move · pinch to zoom · tap a candle to read the data',
    hintDrawPointer: 'Drag over the chart to draw',
    hintDrawTouch: 'Swipe a finger over the chart to draw',
    hintPlacePointer: 'Click the chart to place the line',
    hintPlaceTouch: 'Tap the chart to place the line',
    disclaimer: 'Demo with simulated data. Not investment advice.',
    zoomIn: 'Zoom in',
    zoomOut: 'Zoom out',
    resetView: 'Reset view',
    chartLabel: 'Interactive candlestick chart with simulated data',
    styleLabel: 'Style',
    styleCandles: 'Candles',
    styleHollow: 'Hollow',
    styleBars: 'OHLC bars',
    styleLine: 'Line',
    styleArea: 'Area',
    styleHeikin: 'Heikin-Ashi',
    patternsUnavailable: 'Patterns and formations are shown on candles, hollow candles and bars.',
    chartType: 'Chart type',
    colorsHeading: 'Colors',
    displayHeading: 'Display',
    schemePortfolio: 'Portfolio',
    schemeClassic: 'Classic green / red',
    schemeBlueOrange: 'Blue / orange',
    schemeMono: 'Monochrome',
    showGrid: 'Grid',
    showLastPrice: 'Last price',
    showCrosshair: 'Crosshair',
    showInfo: 'Candle info',
    indicators: 'Indicators',
    overlaysHeading: 'On price',
    panelsHeading: 'Panels',
    sma20: 'Simple moving average 20',
    sma50: 'Simple moving average 50',
    ema20: 'Exponential moving average 20',
    bollinger: 'Bollinger Bands',
    vwap: 'VWAP',
    panelVolume: 'Volume',
    panelRsi: 'RSI (14)',
    candlePatterns: 'Candle patterns',
    formationsHeading: 'Formations',
    selectAll: 'Enable all',
    selectNone: 'Disable all',
    draw: 'Draw',
    toolsHeading: 'Tools',
    colorHeading: 'Color',
    toolCursor: 'Cursor',
    toolTrend: 'Trend line',
    toolHorizontal: 'Horizontal line',
    toolRectangle: 'Rectangle',
    toolFibonacci: 'Fibonacci retracement',
    toolBrush: 'Freehand',
    undo: 'Undo last',
    clearAll: 'Clear drawings',
    formationNames: {
      FormationKind.uptrend: 'Uptrend',
      FormationKind.downtrend: 'Downtrend',
      FormationKind.ascendingTriangle: 'Ascending triangle',
      FormationKind.descendingTriangle: 'Descending triangle',
      FormationKind.symmetricalTriangle: 'Symmetrical triangle',
      FormationKind.risingWedge: 'Rising wedge',
      FormationKind.fallingWedge: 'Falling wedge',
      FormationKind.bullFlag: 'Bull flag',
      FormationKind.bearFlag: 'Bear flag',
      FormationKind.doubleTop: 'Double top',
      FormationKind.doubleBottom: 'Double bottom',
    },
    formationTexts: {
      FormationKind.uptrend:
          'Higher highs and higher lows inside a rising channel: price climbs steadily.',
      FormationKind.downtrend:
          'Lower highs and lower lows inside a falling channel: price drops steadily.',
      FormationKind.ascendingTriangle:
          'Flat ceiling and rising lows: buyers push against resistance. Usually breaks upward.',
      FormationKind.descendingTriangle:
          'Flat floor and falling highs: sellers push against support. Usually breaks downward.',
      FormationKind.symmetricalTriangle:
          'Falling highs and rising lows: the range tightens before a breakout in either direction.',
      FormationKind.risingWedge:
          'Price climbs inside converging lines: momentum is fading. Usually resolves downward.',
      FormationKind.fallingWedge:
          'Price falls inside converging lines: selling pressure is fading. Usually resolves upward.',
      FormationKind.bullFlag:
          'A sharp rise (the pole) followed by a pause in a downward-sloping channel. Usually continues up.',
      FormationKind.bearFlag:
          'A sharp drop (the pole) followed by a pause in an upward-sloping channel. Usually continues down.',
      FormationKind.doubleTop:
          'Price hits the same resistance twice without breaking it: a sign of bullish exhaustion.',
      FormationKind.doubleBottom:
          'Price hits the same support twice without breaking it: a sign of bearish exhaustion.',
    },
    months: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    monthFirst: true,
  );

  static CandleStrings of(BuildContext context) {
    return AppScope.of(context).isEnglish ? en : es;
  }

  static final DateTime _origin = DateTime.utc(2025, 1, 6);

  String date(int index, {bool withYear = false}) {
    final day = _origin.add(Duration(days: index));
    final month = months[day.month - 1];
    final text = monthFirst ? '$month ${day.day}' : '${day.day} $month';
    return withYear ? '$text ${day.year}' : text;
  }

  String styleName(ChartStyle style) {
    switch (style) {
      case ChartStyle.candles:
        return styleCandles;
      case ChartStyle.hollow:
        return styleHollow;
      case ChartStyle.bars:
        return styleBars;
      case ChartStyle.line:
        return styleLine;
      case ChartStyle.area:
        return styleArea;
      case ChartStyle.heikinAshi:
        return styleHeikin;
    }
  }

  String schemeName(ChartScheme scheme) {
    switch (scheme) {
      case ChartScheme.portfolio:
        return schemePortfolio;
      case ChartScheme.classic:
        return schemeClassic;
      case ChartScheme.blueOrange:
        return schemeBlueOrange;
      case ChartScheme.mono:
        return schemeMono;
    }
  }

  String overlayName(ChartOverlay overlay) {
    switch (overlay) {
      case ChartOverlay.sma20:
        return sma20;
      case ChartOverlay.sma50:
        return sma50;
      case ChartOverlay.ema20:
        return ema20;
      case ChartOverlay.bollinger:
        return bollinger;
      case ChartOverlay.vwap:
        return vwap;
    }
  }

  String panelName(SubPanel panel) {
    switch (panel) {
      case SubPanel.volume:
        return panelVolume;
      case SubPanel.rsi:
        return panelRsi;
    }
  }

  String toolName(DrawingTool tool) {
    switch (tool) {
      case DrawingTool.cursor:
        return toolCursor;
      case DrawingTool.trendLine:
        return toolTrend;
      case DrawingTool.horizontalLine:
        return toolHorizontal;
      case DrawingTool.rectangle:
        return toolRectangle;
      case DrawingTool.fibonacci:
        return toolFibonacci;
      case DrawingTool.brush:
        return toolBrush;
    }
  }

  String formationName(FormationKind kind) => formationNames[kind] ?? '';

  String formationText(FormationKind kind) => formationTexts[kind] ?? '';

  String kindName(PatternKind kind) {
    switch (kind) {
      case PatternKind.hammer:
        return hammer;
      case PatternKind.engulfing:
        return engulfing;
      case PatternKind.doji:
        return doji;
    }
  }

  String biasName(PatternBias bias) {
    switch (bias) {
      case PatternBias.bullish:
        return bullish;
      case PatternBias.bearish:
        return bearish;
      case PatternBias.neutral:
        return neutral;
    }
  }

  String markText(PatternMark mark) {
    switch (mark.kind) {
      case PatternKind.hammer:
        return hammerText;
      case PatternKind.engulfing:
        return mark.bias == PatternBias.bullish ? engulfingBullishText : engulfingBearishText;
      case PatternKind.doji:
        return dojiText;
    }
  }
}
