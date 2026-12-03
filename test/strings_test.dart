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
}
