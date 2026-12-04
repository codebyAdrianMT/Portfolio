enum QuoteService { landing, app, system, automation, optimization }

enum QuoteComplexity { simple, medium, complex }

enum QuoteExtra { customDesign, bilingual, adminPanel, integrations }

enum QuoteCurrency {
  mxn(600, 'MXN'),
  usd(85, 'USD');

  const QuoteCurrency(this.hourlyRate, this.code);

  final int hourlyRate;
  final String code;
}

class QuoteSelection {
  const QuoteSelection({
    this.service = QuoteService.landing,
    this.complexity = QuoteComplexity.medium,
    this.extras = const {},
    this.urgent = false,
  });

  final QuoteService service;
  final QuoteComplexity complexity;
  final Set<QuoteExtra> extras;
  final bool urgent;

  QuoteSelection copyWith({
    QuoteService? service,
    QuoteComplexity? complexity,
    Set<QuoteExtra>? extras,
    bool? urgent,
  }) {
    final nextService = service ?? this.service;
    final Set<QuoteExtra> nextExtras;
    if (extras != null) {
      nextExtras = extras;
    } else if (nextService != this.service) {
      final allowed = QuoteModel.extrasFor(nextService);
      nextExtras = this.extras.where(allowed.contains).toSet();
    } else {
      nextExtras = this.extras;
    }
    return QuoteSelection(
      service: nextService,
      complexity: complexity ?? this.complexity,
      extras: nextExtras,
      urgent: urgent ?? this.urgent,
    );
  }
}

class QuoteResult {
  const QuoteResult({
    required this.minHours,
    required this.maxHours,
    required this.minPrice,
    required this.maxPrice,
    required this.minWeeks,
    required this.maxWeeks,
  });

  final int minHours;
  final int maxHours;
  final int minPrice;
  final int maxPrice;
  final int minWeeks;
  final int maxWeeks;
}

class QuoteModel {
  static const int hoursPerWeek = 15;

  static const Map<QuoteService, (int, int)> serviceHours = {
    QuoteService.landing: (13, 42),
    QuoteService.app: (67, 250),
    QuoteService.system: (58, 200),
    QuoteService.automation: (17, 83),
    QuoteService.optimization: (13, 67),
  };

  static const Map<QuoteExtra, int> extraHours = {
    QuoteExtra.customDesign: 10,
    QuoteExtra.bilingual: 8,
    QuoteExtra.adminPanel: 20,
    QuoteExtra.integrations: 16,
  };

  static const Map<QuoteService, List<QuoteExtra>> _extras = {
    QuoteService.landing: [
      QuoteExtra.customDesign,
      QuoteExtra.bilingual,
      QuoteExtra.adminPanel,
      QuoteExtra.integrations,
    ],
    QuoteService.app: [
      QuoteExtra.customDesign,
      QuoteExtra.bilingual,
      QuoteExtra.adminPanel,
      QuoteExtra.integrations,
    ],
    QuoteService.system: [QuoteExtra.customDesign, QuoteExtra.bilingual, QuoteExtra.integrations],
    QuoteService.automation: [QuoteExtra.integrations],
    QuoteService.optimization: [],
  };

  static const Map<QuoteComplexity, (double, double)> _bands = {
    QuoteComplexity.simple: (0.0, 0.4),
    QuoteComplexity.medium: (0.3, 0.7),
    QuoteComplexity.complex: (0.6, 1.0),
  };

  static List<QuoteExtra> extrasFor(QuoteService service) => _extras[service]!;

  static QuoteResult estimate(
    QuoteSelection selection, {
    QuoteCurrency currency = QuoteCurrency.mxn,
    int? rate,
  }) {
    final hourly = rate ?? currency.hourlyRate;
    final range = serviceHours[selection.service]!;
    final band = _bands[selection.complexity]!;
    final span = range.$2 - range.$1;
    var extra = 0;
    for (final item in extrasFor(selection.service)) {
      if (selection.extras.contains(item)) extra += extraHours[item]!;
    }
    final minHours = (range.$1 + span * band.$1).round() + extra;
    final maxHours = (range.$1 + span * band.$2).round() + extra;
    final surcharge = selection.urgent ? 1.25 : 1.0;
    return QuoteResult(
      minHours: minHours,
      maxHours: maxHours,
      minPrice: roundPrice(minHours * hourly * surcharge, currency: currency),
      maxPrice: roundPrice(maxHours * hourly * surcharge, currency: currency),
      minWeeks: _weeks(minHours, selection.urgent),
      maxWeeks: _weeks(maxHours, selection.urgent),
    );
  }

  static int roundPrice(double value, {QuoteCurrency currency = QuoteCurrency.mxn}) {
    switch (currency) {
      case QuoteCurrency.mxn:
        if (value <= 20000) return (value / 500).round() * 500;
        return (value / 1000).round() * 1000;
      case QuoteCurrency.usd:
        if (value <= 10000) return (value / 100).round() * 100;
        return (value / 500).round() * 500;
    }
  }

  static int _weeks(int hours, bool urgent) {
    final scaled = urgent ? hours * 7 : hours * 10;
    final weekly = hoursPerWeek * 10;
    final weeks = (scaled + weekly - 1) ~/ weekly;
    return weeks < 1 ? 1 : weeks;
  }
}
