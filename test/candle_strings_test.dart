import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/candle_strings.dart';
import 'package:portfolio/demos/candles.dart';
import 'package:portfolio/demos/chart_settings.dart';
import 'package:portfolio/demos/chart_style.dart';
import 'package:portfolio/demos/formations.dart';
import 'package:portfolio/demos/indicators.dart';

void main() {
  for (final entry in {'es': CandleStrings.es, 'en': CandleStrings.en}.entries) {
    group('candle strings ${entry.key}', () {
      final strings = entry.value;

      test('every chart style has a distinct name', () {
        final names = ChartStyle.values.map(strings.styleName).toList();
        expect(names.every((name) => name.isNotEmpty), isTrue);
        expect(names.toSet().length, names.length);
      });

      test('every pattern has a name and an explanation', () {
        for (final kind in PatternKind.values) {
          expect(strings.kindName(kind), isNotEmpty);
        }
        for (final mark in CandleSample.marks.values) {
          expect(strings.markText(mark), isNotEmpty);
          expect(strings.biasName(mark.bias), isNotEmpty);
        }
      });

      test('every formation has a distinct name and an explanation', () {
        final names = FormationKind.values.map(strings.formationName).toList();
        expect(names.every((name) => name.isNotEmpty), isTrue);
        expect(names.toSet().length, names.length);
        for (final kind in FormationKind.values) {
          expect(strings.formationText(kind), isNotEmpty);
        }
      });

      test('the info toggle has a label', () {
        expect(strings.showInfo, isNotEmpty);
      });

      test('every indicator, panel, tool and scheme has a label', () {
        for (final overlay in ChartOverlay.values) {
          expect(strings.overlayName(overlay), isNotEmpty);
        }
        for (final panel in SubPanel.values) {
          expect(strings.panelName(panel), isNotEmpty);
        }
        for (final tool in DrawingTool.values) {
          expect(strings.toolName(tool), isNotEmpty);
        }
        final schemes = ChartScheme.values.map(strings.schemeName).toList();
        expect(schemes.toSet().length, schemes.length);
      });

      test('dates format with twelve months', () {
        expect(strings.months.length, 12);
        expect(strings.date(0), isNotEmpty);
        expect(strings.date(0, withYear: true), contains('2025'));
      });

      test('every candle falls inside 2025', () {
        final last = CandleSample.candles.length - 1;
        expect(strings.date(0, withYear: true), contains('2025'));
        expect(strings.date(last, withYear: true), contains('2025'));
        expect(strings.date(last, withYear: true), isNot(contains('2026')));
      });
    });
  }

  test('the disclaimer calls the data simulated, not made up', () {
    expect(CandleStrings.es.disclaimer, contains('simulados'));
    expect(CandleStrings.es.disclaimer, isNot(contains('inventad')));
    expect(CandleStrings.en.disclaimer, contains('simulated'));
    expect(CandleStrings.en.disclaimer, isNot(contains('made-up')));
  });

  test('both languages differ in the main title', () {
    expect(CandleStrings.es.title, isNot(CandleStrings.en.title));
  });

  test('only candle-like styles support patterns', () {
    final supported = ChartStyle.values.where((style) => style.supportsPatterns).toSet();
    expect(supported, {ChartStyle.candles, ChartStyle.hollow, ChartStyle.bars});
    expect(ChartStyle.heikinAshi.usesHeikinAshi, isTrue);
  });
}
