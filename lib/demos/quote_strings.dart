import 'package:flutter/widgets.dart';

import '../core/app_controller.dart';
import 'quote_model.dart';

class QuoteStrings {
  const QuoteStrings({
    required this.currency,
    required this.title,
    required this.subtitle,
    required this.stepService,
    required this.stepComplexity,
    required this.stepExtras,
    required this.urgentLabel,
    required this.urgentHint,
    required this.estimateLabel,
    required this.timeLabel,
    required this.disclaimer,
    required this.noExtras,
    required this.sendWhatsApp,
    required this.summaryLabel,
    required this.weekOne,
    required this.weekMany,
    required this.weeksTo,
    required this.msgGreeting,
    required this.msgService,
    required this.msgExtras,
    required this.msgEstimate,
    required this.msgTime,
    required this.msgClosing,
    required this.serviceNames,
    required this.serviceHints,
    required this.complexityNames,
    required this.complexityHints,
    required this.extraNames,
  });

  final QuoteCurrency currency;
  final String title;
  final String subtitle;
  final String stepService;
  final String stepComplexity;
  final String stepExtras;
  final String urgentLabel;
  final String urgentHint;
  final String estimateLabel;
  final String timeLabel;
  final String disclaimer;
  final String noExtras;
  final String sendWhatsApp;
  final String summaryLabel;
  final String weekOne;
  final String weekMany;
  final String weeksTo;
  final String msgGreeting;
  final String msgService;
  final String msgExtras;
  final String msgEstimate;
  final String msgTime;
  final String msgClosing;
  final Map<QuoteService, String> serviceNames;
  final Map<QuoteService, String> serviceHints;
  final Map<QuoteComplexity, String> complexityNames;
  final Map<QuoteComplexity, String> complexityHints;
  final Map<QuoteExtra, String> extraNames;

  String serviceName(QuoteService service) => serviceNames[service]!;

  String serviceHint(QuoteService service) => serviceHints[service]!;

  String complexityName(QuoteComplexity level) => complexityNames[level]!;

  String complexityHint(QuoteComplexity level) => complexityHints[level]!;

  String extraName(QuoteExtra extra) => extraNames[extra]!;

  String money(int amount) {
    final digits = amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '\$$digits';
  }

  String priceRange(int min, int max) => '${money(min)} – ${money(max)} ${currency.code}';

  String weeksLabel(int min, int max) {
    if (min == max) return '$max ${max == 1 ? weekOne : weekMany}';
    return '$min $weeksTo $max $weekMany';
  }

  String whatsappMessage(QuoteSelection selection, QuoteResult result) {
    final extras = [
      for (final extra in QuoteModel.extrasFor(selection.service))
        if (selection.extras.contains(extra)) extraName(extra),
    ];
    final lines = [
      msgGreeting,
      '$msgService: ${serviceName(selection.service)} (${complexityName(selection.complexity)})',
      if (extras.isNotEmpty) '$msgExtras: ${extras.join(', ')}',
      if (selection.urgent) urgentLabel,
      '$msgEstimate: ${priceRange(result.minPrice, result.maxPrice)}',
      '$msgTime: ${weeksLabel(result.minWeeks, result.maxWeeks)}',
      msgClosing,
    ];
    return lines.join('\n');
  }

  static const es = QuoteStrings(
    currency: QuoteCurrency.mxn,
    title: 'Cotizador interactivo',
    subtitle: 'Estimación orientativa · Pesos mexicanos',
    stepService: '1 · ¿Qué necesitas?',
    stepComplexity: '2 · ¿Qué tan complejo es?',
    stepExtras: '3 · Extras',
    urgentLabel: 'Entrega urgente',
    urgentHint: 'Prioridad en mi agenda: +25 % al precio y un plazo más corto.',
    estimateLabel: 'Estimado',
    timeLabel: 'Tiempo',
    disclaimer:
        'Estimación orientativa, no es una cotización formal. No incluye IVA, dominio ni hosting.',
    noExtras: 'Sin extras',
    sendWhatsApp: 'Enviar por WhatsApp',
    summaryLabel: 'Resumen de tu estimación',
    weekOne: 'semana',
    weekMany: 'semanas',
    weeksTo: 'a',
    msgGreeting: 'Hola, usé el cotizador de tu portafolio.',
    msgService: 'Servicio',
    msgExtras: 'Extras',
    msgEstimate: 'Estimado',
    msgTime: 'Tiempo',
    msgClosing: 'Me gustaría platicar mi proyecto.',
    serviceNames: {
      QuoteService.landing: 'Landing o sitio web',
      QuoteService.app: 'App móvil o web',
      QuoteService.system: 'Sistema a la medida',
      QuoteService.automation: 'Automatización e IA',
      QuoteService.optimization: 'Optimización de software',
    },
    serviceHints: {
      QuoteService.landing: 'Presenta tu negocio y convierte visitas en clientes.',
      QuoteService.app: 'Interfaz móvil o web pensada para usarse sin fricción.',
      QuoteService.system: 'Paneles y sistemas internos hechos a tu forma de trabajar.',
      QuoteService.automation: 'Tareas repetitivas resueltas con scripts, APIs e IA.',
      QuoteService.optimization: 'Más velocidad, estabilidad y orden en lo que ya tienes.',
    },
    complexityNames: {
      QuoteComplexity.simple: 'Sencillo',
      QuoteComplexity.medium: 'Medio',
      QuoteComplexity.complex: 'Complejo',
    },
    complexityHints: {
      QuoteComplexity.simple: 'Pocas pantallas o procesos, sin casos especiales.',
      QuoteComplexity.medium: 'Varias pantallas o procesos, con algunas reglas propias.',
      QuoteComplexity.complex: 'Muchos módulos, roles o reglas de negocio.',
    },
    extraNames: {
      QuoteExtra.customDesign: 'Diseño totalmente a la medida',
      QuoteExtra.bilingual: 'Dos idiomas',
      QuoteExtra.adminPanel: 'Panel de administración',
      QuoteExtra.integrations: 'Pagos o integraciones',
    },
  );

  static const en = QuoteStrings(
    currency: QuoteCurrency.usd,
    title: 'Interactive quote calculator',
    subtitle: 'Rough estimate · US dollars',
    stepService: '1 · What do you need?',
    stepComplexity: '2 · How complex is it?',
    stepExtras: '3 · Extras',
    urgentLabel: 'Urgent delivery',
    urgentHint: 'Priority on my schedule: +25% on the price and a shorter timeline.',
    estimateLabel: 'Estimate',
    timeLabel: 'Time',
    disclaimer: 'Rough estimate, not a formal quote. Does not include taxes, domain or hosting.',
    noExtras: 'No extras',
    sendWhatsApp: 'Send on WhatsApp',
    summaryLabel: 'Your estimate summary',
    weekOne: 'week',
    weekMany: 'weeks',
    weeksTo: 'to',
    msgGreeting: 'Hi, I used the quote calculator on your portfolio.',
    msgService: 'Service',
    msgExtras: 'Extras',
    msgEstimate: 'Estimate',
    msgTime: 'Time',
    msgClosing: 'I would like to talk about my project.',
    serviceNames: {
      QuoteService.landing: 'Landing page or website',
      QuoteService.app: 'Mobile or web app',
      QuoteService.system: 'Custom system',
      QuoteService.automation: 'Automation and AI',
      QuoteService.optimization: 'Software optimization',
    },
    serviceHints: {
      QuoteService.landing: 'Presents your business and turns visits into customers.',
      QuoteService.app: 'A mobile or web interface made to be used without friction.',
      QuoteService.system: 'Dashboards and internal systems built around how you work.',
      QuoteService.automation: 'Repetitive tasks solved with scripts, APIs and AI.',
      QuoteService.optimization: 'More speed, stability and order in what you already have.',
    },
    complexityNames: {
      QuoteComplexity.simple: 'Simple',
      QuoteComplexity.medium: 'Medium',
      QuoteComplexity.complex: 'Complex',
    },
    complexityHints: {
      QuoteComplexity.simple: 'A few screens or processes, no special cases.',
      QuoteComplexity.medium: 'Several screens or processes, with some custom rules.',
      QuoteComplexity.complex: 'Many modules, roles or business rules.',
    },
    extraNames: {
      QuoteExtra.customDesign: 'Fully custom design',
      QuoteExtra.bilingual: 'Two languages',
      QuoteExtra.adminPanel: 'Admin panel',
      QuoteExtra.integrations: 'Payments or integrations',
    },
  );

  static QuoteStrings of(BuildContext context) {
    return AppScope.of(context).isEnglish ? en : es;
  }
}
