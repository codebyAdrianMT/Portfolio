import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/app_controller.dart';
import 'package:portfolio/core/theme.dart';
import 'package:portfolio/demos/quote_demo.dart';
import 'package:portfolio/demos/quote_model.dart';
import 'package:portfolio/demos/quote_strings.dart';
import 'package:portfolio/widgets/cursor.dart';

const _es = QuoteStrings.es;
const _en = QuoteStrings.en;

Future<AppController> pumpDemo(
  WidgetTester tester, {
  Size size = const Size(1000, 700),
  Future<void> Function(String message)? onSend,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = AppController();
  final cursor = CursorController();
  addTearDown(app.dispose);
  addTearDown(cursor.dispose);
  await tester.pumpWidget(
    AppScope(
      controller: app,
      child: CursorScope(
        controller: cursor,
        child: MaterialApp(
          theme: AppTheme.build(Brightness.light),
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(0.5)),
                child: child!,
              ),
          home: Scaffold(body: QuoteDemo(onSend: onSend ?? (_) async {})),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('controller', () {
    test('starts on the default selection', () {
      final controller = QuoteController();
      addTearDown(controller.dispose);
      expect(controller.selection.service, QuoteService.landing);
      expect(controller.selection.complexity, QuoteComplexity.medium);
      expect(controller.selection.extras, isEmpty);
      expect(controller.selection.urgent, isFalse);
      expect(controller.resultIn(QuoteCurrency.mxn).minPrice, 13000);
    });

    test('toggling an extra notifies and changes the result', () {
      final controller = QuoteController();
      addTearDown(controller.dispose);
      var calls = 0;
      controller.addListener(() => calls++);
      final before = controller.resultIn(QuoteCurrency.mxn).maxPrice;
      controller.toggleExtra(QuoteExtra.adminPanel);
      expect(calls, 1);
      expect(controller.resultIn(QuoteCurrency.mxn).maxPrice, greaterThan(before));
      controller.toggleExtra(QuoteExtra.adminPanel);
      expect(controller.resultIn(QuoteCurrency.mxn).maxPrice, before);
    });

    test('changing the service prunes extras that do not apply and notifies once', () {
      final controller = QuoteController();
      addTearDown(controller.dispose);
      controller.toggleExtra(QuoteExtra.adminPanel);
      controller.toggleExtra(QuoteExtra.integrations);
      var calls = 0;
      controller.addListener(() => calls++);
      controller.selectService(QuoteService.automation);
      expect(calls, 1);
      expect(controller.selection.extras, {QuoteExtra.integrations});
    });

    test('the same selection costs less in dollars and keeps the same time', () {
      final controller = QuoteController();
      addTearDown(controller.dispose);
      final pesos = controller.resultIn(QuoteCurrency.mxn);
      final dollars = controller.resultIn(QuoteCurrency.usd);
      expect(dollars.maxPrice, lessThan(pesos.maxPrice));
      expect(dollars.maxWeeks, pesos.maxWeeks);
    });

    test('urgency and complexity change the result', () {
      final controller = QuoteController();
      addTearDown(controller.dispose);
      controller.selectComplexity(QuoteComplexity.complex);
      expect(controller.resultIn(QuoteCurrency.mxn).maxPrice, 25000);
      controller.setUrgent(true);
      expect(controller.selection.urgent, isTrue);
      expect(controller.resultIn(QuoteCurrency.mxn).maxPrice, greaterThan(25000));
    });
  });

  group('screen', () {
    testWidgets('renders at 320x568 without overflow and shows the whatsapp button', (
      tester,
    ) async {
      await pumpDemo(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      expect(find.text(_es.sendWhatsApp), findsOneWidget);
      final button = tester.getRect(find.text(_es.sendWhatsApp));
      expect(button.bottom, lessThanOrEqualTo(568));
      expect(button.right, lessThanOrEqualTo(320));
    });

    testWidgets('renders at 1000x700 with the summary beside the options', (tester) async {
      await pumpDemo(tester);
      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.text(_es.sendWhatsApp));
      final service = tester.getRect(find.text(_es.serviceName(QuoteService.landing)));
      expect(button.left, greaterThan(service.right));
      expect(button.bottom, lessThanOrEqualTo(700));
    });

    testWidgets('the summary starts with the default range', (tester) async {
      await pumpDemo(tester);
      expect(find.text(_es.priceRange(13000, 20000)), findsOneWidget);
      expect(find.text(_es.weeksLabel(2, 3)), findsOneWidget);
    });

    testWidgets('tapping a complexity updates the shown range', (tester) async {
      await pumpDemo(tester);
      await tapText(tester, _es.complexityName(QuoteComplexity.complex));
      expect(find.text(_es.priceRange(18000, 25000)), findsOneWidget);
    });

    testWidgets('tapping an extra and the urgency updates the shown range', (tester) async {
      await pumpDemo(tester);
      await tapText(tester, _es.extraName(QuoteExtra.bilingual));
      expect(find.text(_es.priceRange(18000, 25000)), findsOneWidget);
      await tapText(tester, _es.urgentLabel);
      final urgent = QuoteModel.estimate(
        const QuoteSelection(extras: {QuoteExtra.bilingual}, urgent: true),
      );
      expect(find.text(_es.priceRange(urgent.minPrice, urgent.maxPrice)), findsOneWidget);
    });

    testWidgets('tapping the button sends the message with the shown figures', (tester) async {
      String? sent;
      await pumpDemo(tester, onSend: (message) async => sent = message);
      await tapText(tester, _es.complexityName(QuoteComplexity.simple));
      await tapText(tester, _es.sendWhatsApp);
      expect(sent, isNotNull);
      expect(sent, contains(_es.priceRange(8000, 15000)));
      expect(sent, contains(_es.serviceName(QuoteService.landing)));
    });

    testWidgets('switching the language keeps the figures and changes the texts', (tester) async {
      final app = await pumpDemo(tester);
      expect(find.text(_es.sendWhatsApp), findsOneWidget);
      app.toggleLocale();
      await tester.pumpAndSettle();
      expect(find.text(_en.sendWhatsApp), findsOneWidget);
      expect(find.text(_es.sendWhatsApp), findsNothing);
      expect(find.text(_en.priceRange(1900, 2800)), findsOneWidget);
    });

    testWidgets('english shows the estimate in dollars and the message too', (tester) async {
      String? sent;
      final app = await pumpDemo(tester, onSend: (message) async => sent = message);
      app.toggleLocale();
      await tester.pumpAndSettle();
      expect(find.textContaining('USD'), findsWidgets);
      expect(find.textContaining('MXN'), findsNothing);
      await tapText(tester, _en.complexityName(QuoteComplexity.complex));
      expect(find.text(_en.priceRange(2600, 3600)), findsOneWidget);
      await tapText(tester, _en.sendWhatsApp);
      expect(sent, contains('USD'));
      expect(sent, isNot(contains('MXN')));
    });

    testWidgets('extras are offered only for the chosen service', (tester) async {
      await pumpDemo(tester);
      expect(find.text(_es.extraName(QuoteExtra.adminPanel)), findsOneWidget);
      await tapText(tester, _es.serviceName(QuoteService.optimization));
      for (final extra in QuoteExtra.values) {
        expect(find.text(_es.extraName(extra)), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('the disclaimer is always on screen', (tester) async {
      await pumpDemo(tester, size: const Size(320, 568));
      expect(find.text(_es.disclaimer), findsOneWidget);
      await pumpDemo(tester);
      expect(find.text(_es.disclaimer), findsOneWidget);
    });
  });
}
