import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/landings_model.dart';

void main() {
  test('there are four sites in the order of the kinds', () {
    expect(LandingsModel.sites.length, 4);
    expect(LandingsModel.sites.map((site) => site.kind), LandingKind.values);
  });

  test('each url is the base url plus the slug', () {
    expect(LandingsModel.baseUrl, 'https://codebyadrianmt.github.io/landings/');
    expect(LandingsModel.sites.map((site) => site.url), [
      'https://codebyadrianmt.github.io/landings/ceniza-viva/',
      'https://codebyadrianmt.github.io/landings/casa-petalo/',
      'https://codebyadrianmt.github.io/landings/lente-35/',
      'https://codebyadrianmt.github.io/landings/plenia/',
    ]);
  });

  test('each screenshot lives under assets/images/landings', () {
    for (final site in LandingsModel.sites) {
      expect(site.imageAsset, 'assets/images/landings/${site.slug}.webp');
    }
  });

  test('slugs are unique', () {
    final slugs = LandingsModel.sites.map((site) => site.slug).toSet();
    expect(slugs.length, LandingsModel.sites.length);
  });
}
