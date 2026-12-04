import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/attendance_controller.dart';
import 'package:portfolio/demos/attendance_export.dart';
import 'package:portfolio/demos/attendance_model.dart';
import 'package:portfolio/demos/attendance_strings.dart';

void main() {
  for (final entry in {'es': AttendanceStrings.es, 'en': AttendanceStrings.en}.entries) {
    group('attendance strings ${entry.key}', () {
      final t = entry.value;

      test('every role, status, department and month has a distinct label', () {
        for (final names in [
          AttendanceRole.values.map(t.roleName).toList(),
          AttendanceRole.values.map(t.roleHint).toList(),
          AttendanceStatus.values.map(t.statusName).toList(),
          Department.values.map(t.departmentName).toList(),
          AttendanceModel.months.map(t.monthName).toList(),
        ]) {
          expect(names.every((name) => name.isNotEmpty), isTrue);
          expect(names.toSet().length, names.length);
        }
      });

      test('weekdays start on monday with seven short names', () {
        expect(t.weekdaysShort.length, 7);
        expect(t.weekdaysLong.length, 7);
        expect(t.weekdaysShort.toSet().length, 7);
      });

      test('formats times, hours and percentages', () {
        expect(t.time(9 * 60 + 5), '9:05');
        expect(t.time(null), t.empty);
        expect(t.hours(8 * 60 + 42), '8:42 h');
        expect(t.hours(null), t.empty);
        expect(t.percent(0.944), '94%');
        expect(t.percent(null), t.empty);
      });

      test('dates read naturally', () {
        final day = DateTime(2026, 11, 9);
        expect(t.dateLong(day), contains('9'));
        expect(t.dateLong(day), contains(t.monthName(11)));
        expect(t.dateShort(day), contains('9'));
      });

      test('chart titles exist', () {
        expect(t.chartTrend, isNotEmpty);
        expect(t.chartStatus, isNotEmpty);
        expect(t.chartArrival, isNotEmpty);
      });

      test('every csv mode has a header', () {
        for (final mode in AttendanceViewMode.values) {
          expect(t.csvHeader(mode), isNotEmpty);
          expect(t.csvHeader(mode).every((cell) => cell.isNotEmpty), isTrue);
        }
      });
    });
  }

  test('chart titles differ between languages', () {
    expect(AttendanceStrings.es.chartTrend, isNot(AttendanceStrings.en.chartTrend));
    expect(AttendanceStrings.es.chartStatus, isNot(AttendanceStrings.en.chartStatus));
    expect(AttendanceStrings.es.chartArrival, isNot(AttendanceStrings.en.chartArrival));
  });

  test('both languages differ in the title and the role names', () {
    expect(AttendanceStrings.es.title, isNot(AttendanceStrings.en.title));
    expect(
      AttendanceStrings.es.roleName(AttendanceRole.admin),
      isNot(AttendanceStrings.en.roleName(AttendanceRole.admin)),
    );
  });

  test('the subtitle calls the data simulated, not made up', () {
    expect(AttendanceStrings.es.subtitle.toLowerCase(), contains('simulad'));
    expect(AttendanceStrings.en.subtitle.toLowerCase(), contains('simulated'));
    expect(AttendanceStrings.es.subtitle.toLowerCase(), isNot(contains('inventad')));
  });

  group('csv', () {
    test('encode quotes commas, quotes and newlines', () {
      final csv = AttendanceExport.encode([
        ['a', 'b,c', 'd"e'],
        ['x\ny', '', 'z'],
      ]);
      expect(csv, 'a,"b,c","d""e"\n"x\ny",,z');
    });

    test('month summary: header plus one line per employee', () {
      final controller = AttendanceController();
      addTearDown(controller.dispose);
      final lines = AttendanceExport.build(controller, AttendanceStrings.es).split('\n');
      expect(lines.length, 25);
      expect(
        lines.first,
        AttendanceStrings.es.csvHeader(AttendanceViewMode.monthSummary).join(','),
      );
      expect(lines[1], startsWith('Marcos Ibarra,Operaciones,'));
    });

    test('day sheet reflects the filters and the language', () {
      final controller = AttendanceController();
      addTearDown(controller.dispose);
      controller.toggleDay(DateTime(2026, 11, 10));
      controller.setDepartment(Department.sales);
      final csv = AttendanceExport.build(controller, AttendanceStrings.en);
      final lines = csv.split('\n');
      expect(lines.length, 7);
      expect(lines.first, AttendanceStrings.en.csvHeader(AttendanceViewMode.daySheet).join(','));
      expect(lines[1], startsWith('Ana Robles,Sales,'));
    });

    test('a search with no results exports only the header', () {
      final controller = AttendanceController();
      addTearDown(controller.dispose);
      controller.setQuery('zzz');
      expect(AttendanceExport.build(controller, AttendanceStrings.es).split('\n').length, 1);
    });

    test('the employee export lists their days', () {
      final controller = AttendanceController();
      addTearDown(controller.dispose);
      controller.setRole(AttendanceRole.employee);
      final lines = AttendanceExport.build(controller, AttendanceStrings.es).split('\n');
      expect(lines.length, 1 + AttendanceModel.workdays(11).length);
      expect(lines.first, AttendanceStrings.es.csvHeader(AttendanceViewMode.selfDays).join(','));
    });
  });
}
