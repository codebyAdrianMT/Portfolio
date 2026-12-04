import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/landings_model.dart';
import 'package:portfolio/demos/landings_strings.dart';

void main() {
  for (final entry in {'es': LandingsStrings.es, 'en': LandingsStrings.en}.entries) {
    final t = entry.value;

    test('${entry.key}: every kind has a distinct name, trade, summary and preview label', () {
      for (final kind in LandingKind.values) {
        final texts = [t.siteName(kind), t.siteTrade(kind), t.siteSummary(kind)];
        for (final text in texts) {
          expect(text.trim(), isNotEmpty, reason: '${entry.key} ${kind.name}');
        }
        expect(texts.toSet().length, texts.length, reason: '${entry.key} ${kind.name}');
        expect(t.sitePreviewLabel(kind).trim(), isNotEmpty, reason: '${entry.key} ${kind.name}');
      }
      final names = LandingKind.values.map(t.siteName).toSet();
      expect(names.length, LandingKind.values.length);
    });

    test('${entry.key}: the visit texts are not empty', () {
      expect(t.visit.trim(), isNotEmpty);
      expect(t.visitHint.trim(), isNotEmpty);
    });
  }

  test('both languages have different titles', () {
    expect(LandingsStrings.es.title, isNot(LandingsStrings.en.title));
  });

  test('the subtitle says the sites are fictional', () {
    expect(LandingsStrings.es.subtitle.toLowerCase(), contains('ficticios'));
    expect(LandingsStrings.en.subtitle.toLowerCase(), contains('fictional'));
  });
}
