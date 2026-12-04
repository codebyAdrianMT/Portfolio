import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/app_controller.dart';
import 'package:portfolio/core/theme.dart';
import 'package:portfolio/demos/candle_chart.dart';
import 'package:portfolio/demos/candles.dart';
import 'package:portfolio/demos/chart_settings.dart';
import 'package:portfolio/demos/formations.dart';
import 'package:portfolio/demos/indicators.dart';
import 'package:portfolio/widgets/cursor.dart';

ChartController busyController() {
  final controller = ChartController();
  controller.update(
    const ChartSettings().copyWith(
      overlays: {...ChartOverlay.values},
      panels: {...SubPanel.values},
      patterns: {...PatternKind.values},
      formations: {...FormationKind.values},
    ),
  );
  return controller;
}

Future<AppController> pumpChart(
  WidgetTester tester,
  ChartController controller, {
  required Size size,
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
  addTearDown(controller.dispose);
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
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: CandleChart(controller: controller),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

Future<void> sweep(WidgetTester tester, {required double yFraction}) async {
  final rect = tester.getRect(find.byType(CandleChart));
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: rect.center);
  for (var x = rect.left + 20; x < rect.right - 20; x += 7) {
    await gesture.moveTo(Offset(x, rect.top + rect.height * yFraction));
    await tester.pump();
    final error = tester.takeException();
    if (error != null) {
      await gesture.removePointer();
      fail('hovering at x=${x.toStringAsFixed(0)} threw: $error');
    }
  }
  await gesture.removePointer();
}

void main() {
  group('tooltip with a lot of information', () {
    for (final height in [700.0, 520.0, 420.0, 340.0]) {
      testWidgets('hovering a busy chart at ${height.toInt()} px of height', (tester) async {
        await pumpChart(tester, busyController(), size: Size(1000, height));
        await sweep(tester, yFraction: 0.3);
        await sweep(tester, yFraction: 0.55);
      });
    }

    testWidgets('the english texts also fit', (tester) async {
      await pumpChart(tester, busyController(), size: const Size(900, 380), english: true);
      await sweep(tester, yFraction: 0.4);
    });

    testWidgets('a narrow window just above the compact breakpoint', (tester) async {
      await pumpChart(tester, busyController(), size: const Size(600, 420));
      await sweep(tester, yFraction: 0.4);
    });
  });

  group('info strip with a lot of information', () {
    for (final width in [320.0, 360.0, 420.0]) {
      testWidgets('hovering a busy chart at ${width.toInt()} px of width', (tester) async {
        await pumpChart(tester, busyController(), size: Size(width, 640));
        await sweep(tester, yFraction: 0.4);
      });
    }
  });
}
