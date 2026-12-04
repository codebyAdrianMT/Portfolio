import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/content.dart';
import 'package:portfolio/core/i18n.dart';

void main() {
  test('both languages define the nav call to action', () {
    expect(Strings.es.navCta, isNotEmpty);
    expect(Strings.en.navCta, isNotEmpty);
    expect(Strings.es.navCta, isNot(Strings.en.navCta));
  });

  test('content lists are consistent', () {
    expect(Strings.es.demos, isNotEmpty);
    expect(Strings.en.demos.length, Strings.es.demos.length);
    expect(Strings.es.demos.first.title, isNot(Strings.en.demos.first.title));
    expect(Strings.es.steps.length, 4);
    expect(Strings.en.steps.length, Strings.es.steps.length);
    expect(SiteContent.stats, isNotEmpty);
    expect(Strings.es.credentials, isNotEmpty);
    expect(Strings.en.credentials.length, Strings.es.credentials.length);
    expect(Strings.es.credentialsTitle, isNot(Strings.en.credentialsTitle));
  });

  test('the projects are listed landing pages, chart, attendance dashboard, quote calculator', () {
    expect(Strings.es.demos.map((demo) => demo.kind), [
      DemoKind.landings,
      DemoKind.candlestick,
      DemoKind.attendance,
      DemoKind.quote,
    ]);
    expect(Strings.en.demos.map((demo) => demo.kind), [
      DemoKind.landings,
      DemoKind.candlestick,
      DemoKind.attendance,
      DemoKind.quote,
    ]);
  });

  test('the projects intro does not talk about data, which only the chart uses', () {
    expect(Strings.es.projectsIntro.toLowerCase(), isNot(contains('datos')));
    expect(Strings.en.projectsIntro.toLowerCase(), isNot(contains('data')));
    expect(Strings.es.projectsIntro, contains('privados'));
    expect(Strings.en.projectsIntro, contains('private'));
  });

  test('no visible text calls the data made up', () {
    final texts = [
      Strings.es.projectsIntro,
      Strings.en.projectsIntro,
      for (final demo in [...Strings.es.demos, ...Strings.en.demos]) demo.description,
    ];
    for (final text in texts) {
      expect(text.toLowerCase(), isNot(contains('inventad')));
      expect(text.toLowerCase(), isNot(contains('made-up')));
    }
  });

  test('each demo shows the year it was created', () {
    for (final strings in [Strings.es, Strings.en]) {
      final years = {for (final demo in strings.demos) demo.kind: demo.year};
      expect(years[DemoKind.candlestick], '2024');
      expect(years[DemoKind.quote], '2026');
      expect(years[DemoKind.attendance], '2023');
      expect(years[DemoKind.landings], '2026');
    }
  });

  test('every demo kind has an entry in both languages with different titles', () {
    for (final kind in DemoKind.values) {
      final es = Strings.es.demos.where((demo) => demo.kind == kind).toList();
      final en = Strings.en.demos.where((demo) => demo.kind == kind).toList();
      expect(es.length, 1, reason: kind.name);
      expect(en.length, 1, reason: kind.name);
      expect(es.single.title, isNot(en.single.title), reason: kind.name);
      expect(es.single.tags, isNotEmpty, reason: kind.name);
    }
  });
}
