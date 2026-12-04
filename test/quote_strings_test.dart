import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/quote_model.dart';
import 'package:portfolio/demos/quote_strings.dart';

void main() {
  for (final entry in {'es': QuoteStrings.es, 'en': QuoteStrings.en}.entries) {
    group('quote strings ${entry.key}', () {
      final t = entry.value;

      test('every service, complexity and extra has a distinct, non-empty name', () {
        final services = QuoteService.values.map(t.serviceName).toList();
        final levels = QuoteComplexity.values.map(t.complexityName).toList();
        final extras = QuoteExtra.values.map(t.extraName).toList();
        for (final names in [services, levels, extras]) {
          expect(names.every((name) => name.isNotEmpty), isTrue);
          expect(names.toSet().length, names.length);
        }
      });

      test('every hint is non-empty', () {
        for (final service in QuoteService.values) {
          expect(t.serviceHint(service), isNotEmpty);
        }
        for (final level in QuoteComplexity.values) {
          expect(t.complexityHint(level), isNotEmpty);
        }
      });

      test('every screen text is non-empty', () {
        final texts = [
          t.title,
          t.subtitle,
          t.stepService,
          t.stepComplexity,
          t.stepExtras,
          t.urgentLabel,
          t.urgentHint,
          t.estimateLabel,
          t.timeLabel,
          t.disclaimer,
          t.noExtras,
          t.sendWhatsApp,
          t.summaryLabel,
        ];
        expect(texts.every((text) => text.isNotEmpty), isTrue);
      });

      test('money groups thousands', () {
        expect(t.money(500), r'$500');
        expect(t.money(1000), r'$1,000');
        expect(t.money(150000), r'$150,000');
      });

      test('the whatsapp message carries the shown figures', () {
        const selection = QuoteSelection();
        final result = QuoteModel.estimate(selection, currency: t.currency);
        final message = t.whatsappMessage(selection, result);
        expect(message, contains(t.serviceName(QuoteService.landing)));
        expect(message, contains(t.complexityName(QuoteComplexity.medium)));
        expect(message, contains(t.priceRange(result.minPrice, result.maxPrice)));
        expect(message, contains(t.weeksLabel(2, 3)));
      });

      test('the whatsapp message lists extras and urgency only when present', () {
        const plain = QuoteSelection();
        final plainMessage = t.whatsappMessage(
          plain,
          QuoteModel.estimate(plain, currency: t.currency),
        );
        expect(plainMessage, isNot(contains(t.noExtras)));
        expect(plainMessage, isNot(contains(t.urgentLabel)));

        final busy = const QuoteSelection().copyWith(extras: {QuoteExtra.bilingual}, urgent: true);
        final busyMessage = t.whatsappMessage(
          busy,
          QuoteModel.estimate(busy, currency: t.currency),
        );
        expect(busyMessage, contains(t.extraName(QuoteExtra.bilingual)));
        expect(busyMessage, contains(t.urgentLabel));

        for (final message in [plainMessage, busyMessage]) {
          expect(message.endsWith('\n'), isFalse);
          for (final line in message.split('\n')) {
            expect(line.trim(), isNotEmpty);
            expect(line.trim().endsWith(':'), isFalse);
          }
        }
      });
    });
  }

  test('spanish quotes in pesos and english in dollars', () {
    expect(QuoteStrings.es.currency, QuoteCurrency.mxn);
    expect(QuoteStrings.en.currency, QuoteCurrency.usd);
    expect(QuoteStrings.es.priceRange(13000, 20000), r'$13,000 – $20,000 MXN');
    expect(QuoteStrings.en.priceRange(1900, 2800), r'$1,900 – $2,800 USD');
  });

  test('the subtitle names the currency in each language', () {
    expect(QuoteStrings.es.subtitle.toLowerCase(), contains('pesos'));
    expect(QuoteStrings.en.subtitle.toLowerCase(), contains('dollars'));
  });

  test('the english message shows dollars and never pesos', () {
    const selection = QuoteSelection();
    final result = QuoteModel.estimate(selection, currency: QuoteStrings.en.currency);
    final message = QuoteStrings.en.whatsappMessage(selection, result);
    expect(message, contains(r'$1,900 – $2,800 USD'));
    expect(message, isNot(contains('MXN')));
  });

  test('weeksLabel in spanish', () {
    expect(QuoteStrings.es.weeksLabel(2, 3), '2 a 3 semanas');
    expect(QuoteStrings.es.weeksLabel(2, 2), '2 semanas');
    expect(QuoteStrings.es.weeksLabel(1, 1), '1 semana');
  });

  test('weeksLabel in english', () {
    expect(QuoteStrings.en.weeksLabel(2, 3), '2 to 3 weeks');
    expect(QuoteStrings.en.weeksLabel(2, 2), '2 weeks');
    expect(QuoteStrings.en.weeksLabel(1, 1), '1 week');
  });

  test('the disclaimer says it is an estimate and what it excludes', () {
    expect(QuoteStrings.es.disclaimer.toLowerCase(), contains('estimación'));
    expect(QuoteStrings.es.disclaimer, contains('IVA'));
    expect(QuoteStrings.en.disclaimer.toLowerCase(), contains('estimate'));
    expect(QuoteStrings.en.disclaimer, contains('taxes'));
  });

  test('the two languages produce different messages', () {
    const selection = QuoteSelection();
    expect(
      QuoteStrings.es.whatsappMessage(
        selection,
        QuoteModel.estimate(selection, currency: QuoteStrings.es.currency),
      ),
      isNot(
        QuoteStrings.en.whatsappMessage(
          selection,
          QuoteModel.estimate(selection, currency: QuoteStrings.en.currency),
        ),
      ),
    );
  });
}
