import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/attendance_controller.dart';
import 'package:portfolio/demos/attendance_model.dart';

AttendanceController make() {
  final controller = AttendanceController();
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  test('starts as admin on november with the whole month', () {
    final controller = make();
    expect(controller.role, AttendanceRole.admin);
    expect(controller.month, 11);
    expect(controller.day, isNull);
    expect(controller.mode, AttendanceViewMode.monthSummary);
    expect(controller.rows.length, 24);
    expect(controller.canGoNext, isFalse);
    expect(controller.canGoPrevious, isTrue);
    expect(controller.hasActiveFilters, isFalse);
  });

  group('month', () {
    test('shifting respects the limits and clears the day', () {
      final controller = make();
      controller.toggleDay(DateTime(2026, 11, 10));
      controller.shiftMonth(-1);
      expect(controller.month, 10);
      expect(controller.day, isNull);
      controller.shiftMonth(-1);
      expect(controller.month, 9);
      controller.shiftMonth(-1);
      expect(controller.month, 9);
      controller.shiftMonth(1);
      controller.shiftMonth(1);
      controller.shiftMonth(1);
      expect(controller.month, 11);
    });

    test('setMonth ignores months outside the data', () {
      final controller = make();
      controller.setMonth(12);
      expect(controller.month, 11);
      controller.setMonth(9);
      expect(controller.month, 9);
    });
  });

  group('day selection', () {
    test('picks, releases and ignores weekends and other months', () {
      final controller = make();
      var calls = 0;
      controller.addListener(() => calls++);
      controller.toggleDay(DateTime(2026, 11, 10));
      expect(controller.day, DateTime(2026, 11, 10));
      expect(controller.mode, AttendanceViewMode.daySheet);
      controller.toggleDay(DateTime(2026, 11, 10));
      expect(controller.day, isNull);
      final before = calls;
      controller.toggleDay(DateTime(2026, 11, 7));
      controller.toggleDay(DateTime(2026, 10, 5));
      expect(controller.day, isNull);
      expect(calls, before);
    });

    test('rows become one per employee with a record', () {
      final controller = make();
      controller.toggleDay(DateTime(2026, 11, 10));
      expect(controller.rows.length, 24);
      expect(controller.rows.every((row) => row.record != null && row.summary == null), isTrue);
      expect(
        controller.summary.present +
            controller.summary.late +
            controller.summary.absent +
            controller.summary.leave,
        24,
      );
    });
  });

  group('roles', () {
    test('supervisor sees six, employee sees the days of the month', () {
      final controller = make();
      controller.setRole(AttendanceRole.supervisor);
      expect(controller.rows.length, 6);
      expect(controller.rows.every((r) => r.employee.department == Department.sales), isTrue);
      controller.setRole(AttendanceRole.employee);
      expect(controller.mode, AttendanceViewMode.selfDays);
      expect(controller.rows.length, AttendanceModel.workdays(11).length);
      expect(controller.rows.every((r) => r.employee == AttendanceModel.selfEmployee), isTrue);
      expect(controller.rows.every((r) => r.day != null && r.record != null), isTrue);
    });

    test('switching role clears day, filters and detail', () {
      final controller = make();
      controller.toggleDay(DateTime(2026, 11, 10));
      controller.setQuery('ana');
      controller.setDepartment(Department.sales);
      controller.toggleStatus(AttendanceStatus.late);
      controller.openDetail(AttendanceModel.employees[6]);
      controller.setRole(AttendanceRole.supervisor);
      expect(controller.day, isNull);
      expect(controller.query, isEmpty);
      expect(controller.department, isNull);
      expect(controller.status, isNull);
      expect(controller.detail, isNull);
    });

    test('the employee role has no detail panel and no department filter', () {
      final controller = make();
      controller.setRole(AttendanceRole.employee);
      controller.openDetail(AttendanceModel.selfEmployee);
      expect(controller.detail, isNull);
      controller.setDepartment(Department.support);
      expect(controller.department, isNull);
      expect(controller.rows.length, AttendanceModel.workdays(11).length);
    });

    test('the supervisor cannot filter by department', () {
      final controller = make();
      controller.setRole(AttendanceRole.supervisor);
      controller.setDepartment(Department.support);
      expect(controller.department, isNull);
      expect(controller.rows.length, 6);
    });
  });

  group('filters', () {
    test('search ignores case and accents', () {
      final controller = make();
      controller.setQuery('  LUCIA ');
      expect(controller.rows.map((r) => r.employee.name), ['Lucía Fernández']);
      controller.setQuery('nunez');
      expect(controller.rows.map((r) => r.employee.name), ['Valeria Núñez']);
      controller.setQuery('zzz');
      expect(controller.rows, isEmpty);
      expect(controller.hasActiveFilters, isTrue);
    });

    test('department narrows the admin list and feeds the summary', () {
      final controller = make();
      controller.setDepartment(Department.support);
      expect(controller.rows.length, 6);
      final direct = AttendanceModel.summarize(
        AttendanceModel.employees.where((e) => e.department == Department.support),
        AttendanceModel.workdays(11),
      );
      expect(controller.summary.present, direct.present);
      expect(controller.summary.absent, direct.absent);
    });

    test('status filtering needs a day for admin and applies always for the employee', () {
      final controller = make();
      controller.toggleStatus(AttendanceStatus.late);
      expect(controller.status, isNull);
      controller.toggleDay(DateTime(2026, 11, 10));
      controller.toggleStatus(AttendanceStatus.present);
      expect(controller.status, AttendanceStatus.present);
      expect(controller.rows.every((r) => r.record!.status == AttendanceStatus.present), isTrue);
      controller.toggleStatus(AttendanceStatus.present);
      expect(controller.status, isNull);

      controller.setRole(AttendanceRole.employee);
      controller.toggleStatus(AttendanceStatus.late);
      expect(controller.status, AttendanceStatus.late);
      expect(controller.rows.every((r) => r.record!.status == AttendanceStatus.late), isTrue);
    });

    test('releasing the day drops the status filter for admin', () {
      final controller = make();
      controller.toggleDay(DateTime(2026, 11, 10));
      controller.toggleStatus(AttendanceStatus.late);
      controller.toggleDay(DateTime(2026, 11, 10));
      expect(controller.status, isNull);
    });

    test('clearFilters resets search, department and status but not the day', () {
      final controller = make();
      controller.toggleDay(DateTime(2026, 11, 10));
      controller.setQuery('x');
      controller.setDepartment(Department.sales);
      controller.toggleStatus(AttendanceStatus.late);
      controller.clearFilters();
      expect(controller.hasActiveFilters, isFalse);
      expect(controller.day, DateTime(2026, 11, 10));
    });
  });

  group('detail', () {
    test('opens for admin and supervisor and closes', () {
      final controller = make();
      final employee = AttendanceModel.employees[2];
      controller.openDetail(employee);
      expect(controller.detail, employee);
      controller.closeDetail();
      expect(controller.detail, isNull);
    });

    test('changing the month closes it', () {
      final controller = make();
      controller.openDetail(AttendanceModel.employees[2]);
      controller.shiftMonth(-1);
      expect(controller.detail, isNull);
    });

    test('a supervisor cannot open someone outside the team', () {
      final controller = make();
      controller.setRole(AttendanceRole.supervisor);
      controller.openDetail(AttendanceModel.employees[0]);
      expect(controller.detail, isNull);
    });
  });
}
