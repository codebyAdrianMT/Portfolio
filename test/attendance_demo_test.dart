import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/app_controller.dart';
import 'package:portfolio/core/theme.dart';
import 'package:portfolio/demos/attendance_controller.dart';
import 'package:portfolio/demos/attendance_demo.dart';
import 'package:portfolio/demos/attendance_model.dart';
import 'package:portfolio/demos/attendance_strings.dart';
import 'package:portfolio/widgets/cursor.dart';

const _es = AttendanceStrings.es;
const _en = AttendanceStrings.en;

Future<AppController> pumpDemo(
  WidgetTester tester, {
  Size size = const Size(1100, 760),
  bool english = false,
  Future<void> Function(String csv)? onExport,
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
          home: Scaffold(body: AttendanceDemo(onExport: onExport ?? (_) async {})),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return app;
}

Finder rows() => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> && key.value.startsWith('row-');
});

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts as admin with everyone listed', (tester) async {
    await pumpDemo(tester);
    expect(find.text(_es.title), findsOneWidget);
    expect(rows(), findsNWidgets(24));
    expect(find.text('Marcos Ibarra'), findsOneWidget);
    expect(find.text(_es.exportLabel), findsOneWidget);
  });

  testWidgets('switching role changes who is visible', (tester) async {
    await pumpDemo(tester);
    await tapKey(tester, 'role-supervisor');
    expect(rows(), findsNWidgets(6));
    expect(find.text('Marcos Ibarra'), findsNothing);
    expect(find.text('Ana Robles'), findsOneWidget);

    await tapKey(tester, 'role-employee');
    expect(rows(), findsNWidgets(AttendanceModel.workdays(11).length));
    expect(find.text('Ana Robles'), findsNothing);
    expect(find.byKey(const ValueKey('search')), findsNothing);
    expect(find.byKey(const ValueKey('department-all')), findsNothing);
    expect(find.byKey(const ValueKey('status-late')), findsOneWidget);

    await tapKey(tester, 'role-admin');
    expect(rows(), findsNWidgets(24));
  });

  testWidgets('choosing a day swaps the columns and shows status filters', (tester) async {
    await pumpDemo(tester);
    expect(find.byKey(const ValueKey('status-late')), findsNothing);
    await tapKey(tester, 'cal-2026-11-10');
    expect(rows(), findsNWidgets(24));
    expect(find.byKey(const ValueKey('status-late')), findsOneWidget);
    expect(find.byKey(const ValueKey('whole-month')), findsOneWidget);
    expect(find.text(_es.colEntry.toUpperCase()), findsOneWidget);

    final late =
        AttendanceModel.employees.where((employee) {
          return AttendanceModel.recordFor(employee, DateTime(2026, 11, 10))!.status ==
              AttendanceStatus.late;
        }).length;
    await tapKey(tester, 'status-late');
    expect(rows(), findsNWidgets(late));

    await tapKey(tester, 'whole-month');
    expect(find.byKey(const ValueKey('status-late')), findsNothing);
    expect(rows(), findsNWidgets(24));
  });

  testWidgets('the weekend cannot be picked', (tester) async {
    await pumpDemo(tester);
    await tester.tap(find.byKey(const ValueKey('cal-2026-11-07')), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('whole-month')), findsNothing);
    expect(find.text(_es.dateLong(DateTime(2026, 11, 7))), findsNothing);
  });

  testWidgets('departments narrow the list', (tester) async {
    await pumpDemo(tester);
    await tapKey(tester, 'department-support');
    expect(rows(), findsNWidgets(6));
    expect(find.text('Elena Duarte'), findsOneWidget);
    await tapKey(tester, 'department-all');
    expect(rows(), findsNWidgets(24));
  });

  testWidgets('searching with no match shows the empty state and clears', (tester) async {
    await pumpDemo(tester);
    await tester.enterText(find.byKey(const ValueKey('search')), 'zzzz');
    await tester.pumpAndSettle();
    expect(rows(), findsNothing);
    expect(find.text(_es.noResults), findsOneWidget);
    await tapKey(tester, 'clear-filters');
    expect(rows(), findsNWidgets(24));
    final field = tester.widget<TextField>(find.byKey(const ValueKey('search')));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('opening a row shows the profile and it closes', (tester) async {
    await pumpDemo(tester);
    await tapKey(tester, 'row-3');
    expect(find.byKey(const ValueKey('detail-3')), findsOneWidget);
    expect(find.text(_es.detailPunctuality.toUpperCase()), findsOneWidget);
    await tapText(tester, _es.detailClose);
    expect(find.byKey(const ValueKey('detail-3')), findsNothing);
  });

  testWidgets('moving between months updates the title', (tester) async {
    await pumpDemo(tester);
    expect(find.text(_es.monthYear(11)), findsWidgets);
    await tapKey(tester, 'month-previous');
    expect(find.text(_es.monthYear(10)), findsWidgets);
    await tapKey(tester, 'month-previous');
    await tapKey(tester, 'month-previous');
    expect(find.text(_es.monthYear(9)), findsWidgets);
  });

  testWidgets('exporting hands the csv to the callback and confirms', (tester) async {
    String? exported;
    await pumpDemo(tester, onExport: (csv) async => exported = csv);
    await tapText(tester, _es.exportLabel);
    expect(exported, isNotNull);
    expect(exported!.split('\n').length, 25);
    expect(exported!.split('\n').first, _es.csvHeader(AttendanceViewMode.monthSummary).join(','));
    expect(find.text(_es.copied(24)), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text(_es.copied(24)), findsNothing);
  });

  testWidgets('english shows english labels', (tester) async {
    await pumpDemo(tester, english: true);
    expect(find.text(_en.title), findsOneWidget);
    expect(find.text(_en.exportLabel), findsOneWidget);
    expect(find.text(_en.roleName(AttendanceRole.supervisor)), findsOneWidget);
  });

  testWidgets('three charts and a compact summary replace the big cards', (tester) async {
    await pumpDemo(tester);
    expect(find.byKey(const ValueKey('chart-trend')), findsOneWidget);
    expect(find.byKey(const ValueKey('chart-status')), findsOneWidget);
    expect(find.byKey(const ValueKey('chart-arrival')), findsOneWidget);
    expect(find.text(_es.chartTrend.toUpperCase()), findsOneWidget);
    expect(find.text(_es.chartStatus.toUpperCase()), findsOneWidget);
    expect(find.text(_es.chartArrival.toUpperCase()), findsOneWidget);
    final summary = AttendanceModel.summarize(
      AttendanceModel.employees,
      AttendanceModel.workdays(11),
    );
    expect(find.text(_es.percent(summary.attendanceRate)), findsWidgets);
    expect(find.text('${summary.late}'), findsWidgets);
    expect(find.text(_es.kpiLate), findsOneWidget);
  });

  testWidgets('tapping a bar of the trend chart picks that day', (tester) async {
    await pumpDemo(tester);
    final chart = find.byKey(const ValueKey('chart-trend'));
    final origin = tester.getTopLeft(chart);
    final size = tester.getSize(chart);
    final days = AttendanceModel.workdays(11);
    final slot = (size.width - 30) / days.length;
    await tester.tapAt(origin + Offset(30 + slot * 3.5, size.height / 2));
    await tester.pumpAndSettle();
    expect(find.textContaining(_es.dateLong(days[3])), findsWidgets);
    expect(find.byKey(const ValueKey('whole-month')), findsOneWidget);
    await tester.tapAt(origin + Offset(30 + slot * 3.5, size.height / 2));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('whole-month')), findsNothing);
    await tester.tapAt(origin + const Offset(10, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('whole-month')), findsNothing);
  });

  testWidgets('the employee sees hours per day instead of attendance', (tester) async {
    await pumpDemo(tester);
    await tapKey(tester, 'role-employee');
    expect(find.text(_es.kpiHours.toUpperCase()), findsOneWidget);
    expect(find.text(_es.chartTrend.toUpperCase()), findsNothing);
    expect(find.byKey(const ValueKey('chart-trend')), findsOneWidget);
  });

  group('layout', () {
    for (final english in [false, true]) {
      for (final width in [320.0, 360.0, 420.0, 520.0, 700.0, 900.0, 960.0, 1180.0]) {
        testWidgets('${english ? 'en' : 'es'} at ${width.toInt()} px', (tester) async {
          final height = width < 700 ? 640.0 : 760.0;
          await pumpDemo(tester, size: Size(width, height), english: english);
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'cal-2026-11-10');
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'status-late');
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'whole-month');
          await tapKey(tester, 'row-0');
          expect(tester.takeException(), isNull);
          await tapText(tester, (english ? _en : _es).detailClose);
          await tapKey(tester, 'role-supervisor');
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'role-employee');
          expect(tester.takeException(), isNull);
          await tapKey(tester, 'status-absent');
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
