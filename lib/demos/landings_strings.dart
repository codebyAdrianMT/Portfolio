import 'package:flutter/widgets.dart';

import '../core/app_controller.dart';
import 'landings_model.dart';

class LandingsStrings {
  const LandingsStrings({
    required this.title,
    required this.subtitle,
    required this.visit,
    required this.visitHint,
    required this.names,
    required this.trades,
    required this.summaries,
    required this.previewLabels,
  });

  final String title;
  final String subtitle;
  final String visit;
  final String visitHint;
  final Map<LandingKind, String> names;
  final Map<LandingKind, String> trades;
  final Map<LandingKind, String> summaries;
  final Map<LandingKind, String> previewLabels;

  String siteName(LandingKind kind) => names[kind]!;

  String siteTrade(LandingKind kind) => trades[kind]!;

  String siteSummary(LandingKind kind) => summaries[kind]!;

  String sitePreviewLabel(LandingKind kind) => previewLabels[kind]!;

  static const es = LandingsStrings(
    title: 'Landing pages para negocios locales',
    subtitle: 'Cuatro sitios ficticios con animación al hacer scroll',
    visit: 'Visitar',
    visitHint: 'Se abre en otra pestaña',
    names: {
      LandingKind.restaurant: 'Ceniza Viva',
      LandingKind.florist: 'Casa Pétalo',
      LandingKind.photography: 'Lente 35',
      LandingKind.nutrition: 'Plenia',
    },
    trades: {
      LandingKind.restaurant: 'Restaurante',
      LandingKind.florist: 'Florería',
      LandingKind.photography: 'Estudio fotográfico',
      LandingKind.nutrition: 'Nutriólogo',
    },
    summaries: {
      LandingKind.restaurant:
          'Cocina de fuego con un hero fijo, un menú que se recorre en horizontal y reservación con confirmación.',
      LandingKind.florist:
          'Un arco que se abre al hacer scroll, catálogo con filtros y pasos de pedido que se van encendiendo.',
      LandingKind.photography:
          'Tipografía rellena con foto, galería a pantalla completa, tira horizontal y comparador antes y después.',
      LandingKind.nutrition:
          'Platos en órbita, calculadora de IMC y una línea de proceso que se dibuja con el scroll.',
    },
    previewLabels: {
      LandingKind.restaurant: 'Vista previa de Ceniza Viva, un restaurante',
      LandingKind.florist: 'Vista previa de Casa Pétalo, una florería',
      LandingKind.photography: 'Vista previa de Lente 35, un estudio fotográfico',
      LandingKind.nutrition: 'Vista previa de Plenia, un consultorio de nutrición',
    },
  );

  static const en = LandingsStrings(
    title: 'Landing pages for local businesses',
    subtitle: 'Four fictional sites with scroll animation',
    visit: 'Visit',
    visitHint: 'Opens in a new tab',
    names: {
      LandingKind.restaurant: 'Ceniza Viva',
      LandingKind.florist: 'Casa Pétalo',
      LandingKind.photography: 'Lente 35',
      LandingKind.nutrition: 'Plenia',
    },
    trades: {
      LandingKind.restaurant: 'Restaurant',
      LandingKind.florist: 'Florist',
      LandingKind.photography: 'Photography studio',
      LandingKind.nutrition: 'Nutritionist',
    },
    summaries: {
      LandingKind.restaurant:
          'Fire-cooking with a pinned hero, a menu you scroll through sideways and a booking form with confirmation.',
      LandingKind.florist:
          'An arch that opens as you scroll, a filterable catalog and order steps that light up one by one.',
      LandingKind.photography:
          'Photo-filled type, a full-screen gallery, a horizontal strip and a before and after comparator.',
      LandingKind.nutrition:
          'Orbiting plates, a BMI calculator and a process line that draws itself as you scroll.',
    },
    previewLabels: {
      LandingKind.restaurant: 'Preview of Ceniza Viva, a restaurant',
      LandingKind.florist: 'Preview of Casa Pétalo, a florist',
      LandingKind.photography: 'Preview of Lente 35, a photography studio',
      LandingKind.nutrition: 'Preview of Plenia, a nutrition practice',
    },
  );

  static LandingsStrings of(BuildContext context) {
    return AppScope.of(context).isEnglish ? en : es;
  }
}
