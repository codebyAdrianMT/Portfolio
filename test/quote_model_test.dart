import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/quote_model.dart';

QuoteResult estimateOf(
  QuoteService service,
  QuoteComplexity complexity, {
  Set<QuoteExtra> extras = const {},
  bool urgent = false,
  int? rate,
  QuoteCurrency currency = QuoteCurrency.mxn,
}) {
  return QuoteModel.estimate(
    QuoteSelection(service: service, complexity: complexity, extras: extras, urgent: urgent),
    currency: currency,
    rate: rate,
  );
}

void main() {
  group('estimate', () {
    test('the default selection is a medium landing with its approved numbers', () {
      final result = QuoteModel.estimate(const QuoteSelection());
      expect([result.minHours, result.maxHours], [22, 33]);
      expect([result.minPrice, result.maxPrice], [13000, 20000]);
      expect([result.minWeeks, result.maxWeeks], [2, 3]);
    });

    test('simple landing', () {
      final result = estimateOf(QuoteService.landing, QuoteComplexity.simple);
      expect([result.minHours, result.maxHours], [13, 25]);
      expect([result.minPrice, result.maxPrice], [8000, 15000]);
      expect([result.minWeeks, result.maxWeeks], [1, 2]);
    });

    test('bilingual extra on a medium landing', () {
      final result = estimateOf(
        QuoteService.landing,
        QuoteComplexity.medium,
        extras: {QuoteExtra.bilingual},
      );
      expect([result.minHours, result.maxHours], [30, 41]);
      expect([result.minPrice, result.maxPrice], [18000, 25000]);
      expect([result.minWeeks, result.maxWeeks], [2, 3]);
    });

    test('urgent medium landing', () {
      final result = estimateOf(QuoteService.landing, QuoteComplexity.medium, urgent: true);
      expect([result.minPrice, result.maxPrice], [16500, 25000]);
      expect([result.minWeeks, result.maxWeeks], [2, 2]);
    });

    test('simple starts at the service minimum and complex ends at its maximum', () {
      for (final service in QuoteService.values) {
        final range = QuoteModel.serviceHours[service]!;
        expect(estimateOf(service, QuoteComplexity.simple).minHours, range.$1);
        expect(estimateOf(service, QuoteComplexity.complex).maxHours, range.$2);
      }
    });

    test('approved price endpoints', () {
      const expected = {
        QuoteService.landing: [8000, 25000],
        QuoteService.app: [40000, 150000],
        QuoteService.system: [35000, 120000],
        QuoteService.automation: [10000, 50000],
        QuoteService.optimization: [8000, 40000],
      };
      for (final entry in expected.entries) {
        final low = estimateOf(entry.key, QuoteComplexity.simple).minPrice;
        final high = estimateOf(entry.key, QuoteComplexity.complex).maxPrice;
        expect([low, high], entry.value, reason: entry.key.name);
      }
    });

    test('urgency raises the price and never lengthens the time for every service', () {
      for (final service in QuoteService.values) {
        final calm = estimateOf(service, QuoteComplexity.medium);
        final rushed = estimateOf(service, QuoteComplexity.medium, urgent: true);
        expect(rushed.maxPrice, greaterThan(calm.maxPrice), reason: service.name);
        expect(rushed.maxWeeks, lessThanOrEqualTo(calm.maxWeeks), reason: service.name);
      }
    });

    test('min never exceeds max', () {
      for (final service in QuoteService.values) {
        for (final complexity in QuoteComplexity.values) {
          for (final urgent in [false, true]) {
            final result = estimateOf(
              service,
              complexity,
              extras: QuoteModel.extrasFor(service).toSet(),
              urgent: urgent,
            );
            final reason = '${service.name} ${complexity.name} urgent=$urgent';
            expect(result.minHours, lessThanOrEqualTo(result.maxHours), reason: reason);
            expect(result.minPrice, lessThanOrEqualTo(result.maxPrice), reason: reason);
            expect(result.minWeeks, lessThanOrEqualTo(result.maxWeeks), reason: reason);
            expect(result.minWeeks, greaterThanOrEqualTo(1), reason: reason);
          }
        }
      }
    });

    test('extras only add', () {
      for (final service in QuoteService.values) {
        final base = estimateOf(service, QuoteComplexity.medium);
        for (final extra in QuoteModel.extrasFor(service)) {
          final with_ = estimateOf(service, QuoteComplexity.medium, extras: {extra});
          expect(
            with_.minPrice,
            greaterThan(base.minPrice),
            reason: '${service.name} ${extra.name}',
          );
          expect(
            with_.maxPrice,
            greaterThan(base.maxPrice),
            reason: '${service.name} ${extra.name}',
          );
        }
      }
    });

    test('extras that do not apply are ignored in the estimate', () {
      final plain = estimateOf(QuoteService.optimization, QuoteComplexity.medium);
      final ignored = estimateOf(
        QuoteService.optimization,
        QuoteComplexity.medium,
        extras: {QuoteExtra.adminPanel},
      );
      expect(
        [ignored.minHours, ignored.maxHours, ignored.minPrice, ignored.maxPrice],
        [plain.minHours, plain.maxHours, plain.minPrice, plain.maxPrice],
      );
    });

    test('rate scales prices and not weeks', () {
      for (final service in QuoteService.values) {
        final base = estimateOf(service, QuoteComplexity.medium);
        final doubled = estimateOf(service, QuoteComplexity.medium, rate: 1200);
        expect(doubled.minWeeks, base.minWeeks);
        expect(doubled.maxWeeks, base.maxWeeks);
        expect((doubled.minPrice - base.minPrice * 2).abs(), lessThanOrEqualTo(1500));
        expect((doubled.maxPrice - base.maxPrice * 2).abs(), lessThanOrEqualTo(1500));
      }
    });
  });

  group('currency', () {
    test('each currency carries its rate and code', () {
      expect(QuoteCurrency.mxn.hourlyRate, 600);
      expect(QuoteCurrency.mxn.code, 'MXN');
      expect(QuoteCurrency.usd.hourlyRate, 85);
      expect(QuoteCurrency.usd.code, 'USD');
    });

    test('the default currency is pesos', () {
      final byDefault = QuoteModel.estimate(const QuoteSelection());
      final pesos = QuoteModel.estimate(const QuoteSelection(), currency: QuoteCurrency.mxn);
      expect([byDefault.minPrice, byDefault.maxPrice], [pesos.minPrice, pesos.maxPrice]);
    });

    test('a medium landing in dollars', () {
      final result = estimateOf(
        QuoteService.landing,
        QuoteComplexity.medium,
        currency: QuoteCurrency.usd,
      );
      expect([result.minHours, result.maxHours], [22, 33]);
      expect([result.minPrice, result.maxPrice], [1900, 2800]);
      expect([result.minWeeks, result.maxWeeks], [2, 3]);
    });

    test('a simple landing in dollars', () {
      final result = estimateOf(
        QuoteService.landing,
        QuoteComplexity.simple,
        currency: QuoteCurrency.usd,
      );
      expect([result.minPrice, result.maxPrice], [1100, 2100]);
    });

    test('an urgent medium landing in dollars', () {
      final result = estimateOf(
        QuoteService.landing,
        QuoteComplexity.medium,
        urgent: true,
        currency: QuoteCurrency.usd,
      );
      expect([result.minPrice, result.maxPrice], [2300, 3500]);
    });

    test('dollar price endpoints for every service', () {
      const expected = {
        QuoteService.landing: [1100, 3600],
        QuoteService.app: [5700, 21500],
        QuoteService.system: [4900, 17000],
        QuoteService.automation: [1400, 7100],
        QuoteService.optimization: [1100, 5700],
      };
      for (final entry in expected.entries) {
        final low =
            estimateOf(entry.key, QuoteComplexity.simple, currency: QuoteCurrency.usd).minPrice;
        final high =
            estimateOf(entry.key, QuoteComplexity.complex, currency: QuoteCurrency.usd).maxPrice;
        expect([low, high], entry.value, reason: entry.key.name);
      }
    });

    test('hours and weeks do not depend on the currency', () {
      for (final service in QuoteService.values) {
        final pesos = estimateOf(service, QuoteComplexity.medium);
        final dollars = estimateOf(service, QuoteComplexity.medium, currency: QuoteCurrency.usd);
        expect(
          [dollars.minHours, dollars.maxHours, dollars.minWeeks, dollars.maxWeeks],
          [pesos.minHours, pesos.maxHours, pesos.minWeeks, pesos.maxWeeks],
          reason: service.name,
        );
      }
    });

    test('min never exceeds max in dollars', () {
      for (final service in QuoteService.values) {
        for (final complexity in QuoteComplexity.values) {
          for (final urgent in [false, true]) {
            final result = estimateOf(
              service,
              complexity,
              extras: QuoteModel.extrasFor(service).toSet(),
              urgent: urgent,
              currency: QuoteCurrency.usd,
            );
            expect(result.minPrice, lessThanOrEqualTo(result.maxPrice));
          }
        }
      }
    });

    test('an explicit rate wins over the currency rate', () {
      final result = estimateOf(
        QuoteService.landing,
        QuoteComplexity.medium,
        rate: 170,
        currency: QuoteCurrency.usd,
      );
      expect([result.minPrice, result.maxPrice], [3700, 5600]);
    });

    test('roundPrice in dollars', () {
      expect(QuoteModel.roundPrice(1105, currency: QuoteCurrency.usd), 1100);
      expect(QuoteModel.roundPrice(2805, currency: QuoteCurrency.usd), 2800);
      expect(QuoteModel.roundPrice(9960, currency: QuoteCurrency.usd), 10000);
      expect(QuoteModel.roundPrice(21250, currency: QuoteCurrency.usd), 21500);
      expect(QuoteModel.roundPrice(10240, currency: QuoteCurrency.usd), 10000);
    });
  });

  group('selection', () {
    test('changing the service drops extras that do not apply', () {
      const selection = QuoteSelection(extras: {QuoteExtra.adminPanel, QuoteExtra.integrations});
      expect(selection.copyWith(service: QuoteService.automation).extras, {
        QuoteExtra.integrations,
      });
      expect(selection.copyWith(service: QuoteService.optimization).extras, isEmpty);
    });

    test('explicit extras win over the filter only when passed', () {
      const selection = QuoteSelection(extras: {QuoteExtra.bilingual});
      expect(selection.copyWith(complexity: QuoteComplexity.complex).extras, {
        QuoteExtra.bilingual,
      });
      expect(selection.copyWith(urgent: true).urgent, isTrue);
    });
  });

  group('model', () {
    test('roundPrice', () {
      expect(QuoteModel.roundPrice(7800), 8000);
      expect(QuoteModel.roundPrice(13200), 13000);
      expect(QuoteModel.roundPrice(19800), 20000);
      expect(QuoteModel.roundPrice(24600), 25000);
      expect(QuoteModel.roundPrice(20250), 20000);
    });

    test('extrasFor', () {
      expect(QuoteModel.extrasFor(QuoteService.optimization), isEmpty);
      expect(QuoteModel.extrasFor(QuoteService.automation), [QuoteExtra.integrations]);
      expect(QuoteModel.extrasFor(QuoteService.landing).toSet(), QuoteExtra.values.toSet());
      expect(QuoteModel.extrasFor(QuoteService.app).toSet(), QuoteExtra.values.toSet());
      expect(QuoteModel.extrasFor(QuoteService.system).toSet(), {
        QuoteExtra.customDesign,
        QuoteExtra.bilingual,
        QuoteExtra.integrations,
      });
    });
  });
}
