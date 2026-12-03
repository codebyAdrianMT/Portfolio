enum ChartStyle {
  candles,
  hollow,
  bars,
  line,
  area,
  heikinAshi;

  bool get supportsPatterns {
    return this == ChartStyle.candles || this == ChartStyle.hollow || this == ChartStyle.bars;
  }

  bool get usesHeikinAshi => this == ChartStyle.heikinAshi;
}
