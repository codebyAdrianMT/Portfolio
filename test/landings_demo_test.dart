import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/app_controller.dart';
import 'package:portfolio/core/theme.dart';
import 'package:portfolio/demos/landings_demo.dart';
import 'package:portfolio/demos/landings_model.dart';
import 'package:portfolio/demos/landings_strings.dart';
import 'package:portfolio/widgets/cursor.dart';

const _es = LandingsStrings.es;
const _en = LandingsStrings.en;

Future<AppController> pumpScreen(
  WidgetTester tester, {
  required Widget child,
  Size size = const Size(1100, 760),
  bool english = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = AppController();
  if (english) app.toggleLocale();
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
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(0.5), disableAnimations: true),
                child: child!,
              ),
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

Future<AppController> pumpDemo(
  WidgetTester tester, {
  Size size = const Size(1100, 760),
  bool english = false,
  Future<void> Function(String url)? onVisit,
}) {
  return pumpScreen(
    tester,
    size: size,
    english: english,
    child: LandingsDemo(onVisit: onVisit ?? (_) async {}),
  );
}

void main() {
  testWidgets('shows the four sites with their names, trades and summaries', (tester) async {
    await pumpDemo(tester);
    for (final kind in LandingKind.values) {
      final name = find.text(_es.siteName(kind));
      await tester.ensureVisible(name);
      expect(name, findsOneWidget, reason: kind.name);
      expect(find.text(_es.siteTrade(kind).toUpperCase()), findsOneWidget, reason: kind.name);
      expect(find.text(_es.siteSummary(kind)), findsOneWidget, reason: kind.name);
    }
    expect(find.text(_es.title), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping Visit opens that site url', (tester) async {
    String? opened;
    await pumpDemo(tester, onVisit: (url) async => opened = url);
    final button = find.byKey(const ValueKey('visit-casa-petalo'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(opened, 'https://codebyadrianmt.github.io/landings/casa-petalo/');
  });

  testWidgets('every site has its own visit button with its own url', (tester) async {
    final opened = <String>[];
    await pumpDemo(tester, onVisit: (url) async => opened.add(url));
    for (final site in LandingsModel.sites) {
      final button = find.byKey(ValueKey('visit-${site.slug}'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(opened, LandingsModel.sites.map((site) => site.url).toList());
  });

  testWidgets('switching to English changes the texts', (tester) async {
    final app = await pumpDemo(tester);
    expect(find.text(_es.title), findsOneWidget);
    app.toggleLocale();
    await tester.pumpAndSettle();
    expect(find.text(_en.title), findsOneWidget);
    expect(find.text(_es.title), findsNothing);
    final summary = find.text(_en.siteSummary(LandingKind.nutrition));
    await tester.ensureVisible(summary);
    expect(summary, findsOneWidget);
  });

  for (final english in [false, true]) {
    testWidgets('renders without overflow from 320 to 1180 px (${english ? 'en' : 'es'})', (
      tester,
    ) async {
      for (final width in [320.0, 375.0, 480.0, 640.0, 759.0, 760.0, 900.0, 1180.0]) {
        await pumpDemo(tester, size: Size(width, 700), english: english);
        expect(tester.takeException(), isNull, reason: 'width $width');
      }
    });
  }

  testWidgets('uses two columns from 760 px and one below', (tester) async {
    await pumpDemo(tester, size: const Size(900, 900));
    final first = tester.getTopLeft(find.byKey(const ValueKey('card-ceniza-viva')));
    final second = tester.getTopLeft(find.byKey(const ValueKey('card-casa-petalo')));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
    await pumpDemo(tester, size: const Size(500, 900));
    final one = tester.getTopLeft(find.byKey(const ValueKey('card-ceniza-viva')));
    final two = tester.getTopLeft(find.byKey(const ValueKey('card-casa-petalo')));
    expect(two.dy, greaterThan(one.dy));
    expect(two.dx, one.dx);
  });

  testWidgets('the project card preview builds', (tester) async {
    await pumpScreen(
      tester,
      size: const Size(480, 270),
      child: const SizedBox(width: 480, height: 270, child: LandingsPreview()),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(LandingsPreview), findsOneWidget);
  });
}
