enum LandingKind { restaurant, florist, photography, nutrition }

class LandingSite {
  const LandingSite(this.kind, this.slug);

  final LandingKind kind;
  final String slug;

  String get url => '${LandingsModel.baseUrl}$slug/';

  String get imageAsset => 'assets/images/landings/$slug.webp';
}

class LandingsModel {
  const LandingsModel._();

  static const baseUrl = 'https://codebyadrianmt.github.io/landings/';

  static const sites = [
    LandingSite(LandingKind.restaurant, 'ceniza-viva'),
    LandingSite(LandingKind.florist, 'casa-petalo'),
    LandingSite(LandingKind.photography, 'lente-35'),
    LandingSite(LandingKind.nutrition, 'plenia'),
  ];
}
