import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/demos/attendance_model.dart';

List<DateTime> allWorkdays() => [
  for (final month in AttendanceModel.months) ...AttendanceModel.workdays(month),
];

void main() {
  group('roster', () {
    test('has 24 employees, six per department, with unique names', () {
      expect(AttendanceModel.employees.length, 24);
      for (final department in Department.values) {
        expect(AttendanceModel.employees.where((e) => e.department == department).length, 6);
      }
      final names = AttendanceModel.employees.map((e) => e.name).toSet();
      expect(names.length, 24);
      final ids = AttendanceModel.employees.map((e) => e.id).toList();
      expect(ids, List.generate(24, (i) => i));
    });
  });

  group('calendar', () {
    test('months are september to november 2026 and workdays skip weekends', () {
      expect(AttendanceModel.months, [9, 10, 11]);
      for (final month in AttendanceModel.months) {
        final days = AttendanceModel.workdays(month);
        expect(days, isNotEmpty);
        for (final day in days) {
          expect(day.month, month);
          expect(day.year, 2026);
          expect(day.weekday, lessThanOrEqualTo(DateTime.friday));
          expect(AttendanceModel.isWorkday(day), isTrue);
        }
      }
      expect(AttendanceModel.workdays(11).length, 21);
      expect(AttendanceModel.isWorkday(DateTime(2026, 11, 7)), isFalse);
      expect(AttendanceModel.isWorkday(DateTime(2026, 11, 8)), isFalse);
    });

    test('weekends have no record', () {
      final employee = AttendanceModel.employees.first;
      expect(AttendanceModel.recordFor(employee, DateTime(2026, 11, 7)), isNull);
      expect(AttendanceModel.recordFor(employee, DateTime(2026, 11, 8)), isNull);
      expect(AttendanceModel.recordFor(employee, DateTime(2026, 11, 9)), isNotNull);
    });
  });

  group('records', () {
    test('are deterministic', () {
      for (final employee in AttendanceModel.employees) {
        for (final day in AttendanceModel.workdays(10)) {
          final a = AttendanceModel.recordFor(employee, day)!;
          final b = AttendanceModel.recordFor(employee, day)!;
          expect(a.status, b.status);
          expect(a.entryMinutes, b.entryMinutes);
          expect(a.exitMinutes, b.exitMinutes);
        }
      }
    });

    test('a late arrival is anything after 9:10', () {
      expect(AttendanceModel.lateAfterMinutes, 9 * 60 + 10);
      for (final employee in AttendanceModel.employees) {
        for (final day in allWorkdays()) {
          final record = AttendanceModel.recordFor(employee, day)!;
          if (record.status == AttendanceStatus.present) {
            expect(record.entryMinutes, inInclusiveRange(8 * 60 + 40, 9 * 60 + 10));
          }
          if (record.status == AttendanceStatus.late) {
            expect(record.entryMinutes, inInclusiveRange(9 * 60 + 11, 9 * 60 + 50));
          }
        }
      }
    });

    test('absences and leave have no times, attendance has sensible ones', () {
      for (final employee in AttendanceModel.employees) {
        for (final day in allWorkdays()) {
          final record = AttendanceModel.recordFor(employee, day)!;
          switch (record.status) {
            case AttendanceStatus.absent:
            case AttendanceStatus.leave:
              expect(record.entryMinutes, isNull);
              expect(record.exitMinutes, isNull);
              expect(record.workedMinutes, isNull);
            case AttendanceStatus.present:
            case AttendanceStatus.late:
              expect(record.exitMinutes, inInclusiveRange(17 * 60 + 30, 19 * 60));
              expect(record.workedMinutes, record.exitMinutes! - record.entryMinutes!);
              expect(record.workedMinutes, greaterThan(7 * 60));
          }
        }
      }
    });

    test('the overall mix looks like a real office', () {
      final everyone = AttendanceModel.employees;
      final summary = AttendanceModel.summarize(everyone, allWorkdays());
      final total = summary.present + summary.late + summary.absent + summary.leave;
      expect(summary.absent / total, inInclusiveRange(0.025, 0.06));
      expect(summary.leave / total, inInclusiveRange(0.025, 0.06));
      expect(summary.late / (summary.present + summary.late), inInclusiveRange(0.08, 0.16));
      expect(summary.attendanceRate, inInclusiveRange(0.9, 0.97));
    });

    test('some employees are clearly more punctual than others', () {
      double lateShare(Employee employee) {
        final summary = AttendanceModel.summarize([employee], allWorkdays());
        return summary.late / (summary.present + summary.late);
      }

      final shares = AttendanceModel.employees.map(lateShare).toList()..sort();
      expect(shares.last - shares.first, greaterThan(0.12));
    });
  });

  group('summaries', () {
    test('leave is left out of the attendance rate', () {
      final employee = AttendanceModel.employees.first;
      final summary = AttendanceModel.summarize([employee], allWorkdays());
      final attended = summary.present + summary.late;
      expect(summary.attendanceRate, attended / (attended + summary.absent));
      expect(summary.punctualityRate, summary.present / attended);
    });

    test('rates are null without data', () {
      final summary = AttendanceModel.summarize(const [], allWorkdays());
      expect(summary.attendanceRate, isNull);
      expect(summary.punctualityRate, isNull);
      expect(summary.averageWorkedMinutes, isNull);
      final weekend = AttendanceModel.summarize(AttendanceModel.employees, [DateTime(2026, 11, 7)]);
      expect(weekend.attendanceRate, isNull);
    });

    test('the average counts only days with times', () {
      final employee = AttendanceModel.employees[3];
      final days = AttendanceModel.workdays(9);
      final worked = <int>[];
      for (final day in days) {
        final minutes = AttendanceModel.recordFor(employee, day)!.workedMinutes;
        if (minutes != null) worked.add(minutes);
      }
      final summary = AttendanceModel.summarize([employee], days);
      expect(
        summary.averageWorkedMinutes,
        (worked.reduce((a, b) => a + b) / worked.length).round(),
      );
    });

    test('dayRate matches summarizing a single day', () {
      final day = DateTime(2026, 10, 14);
      final summary = AttendanceModel.summarize(AttendanceModel.employees, [day]);
      expect(AttendanceModel.dayRate(AttendanceModel.employees, day), summary.attendanceRate);
      expect(AttendanceModel.dayRate(AttendanceModel.employees, DateTime(2026, 10, 17)), isNull);
    });
  });

  group('roles', () {
    test('admin sees everyone, supervisor sees sales, employee sees one', () {
      expect(AttendanceModel.visibleFor(AttendanceRole.admin).length, 24);
      final team = AttendanceModel.visibleFor(AttendanceRole.supervisor);
      expect(team.length, 6);
      expect(team.every((e) => e.department == Department.sales), isTrue);
      final self = AttendanceModel.visibleFor(AttendanceRole.employee);
      expect(self, [AttendanceModel.selfEmployee]);
      expect(AttendanceModel.selfEmployee.department, Department.sales);
    });
  });

  group('arrival buckets', () {
    test('seven buckets split at the 9:10 tolerance', () {
      expect(AttendanceModel.arrivalBucketOf(8 * 60 + 40), 0);
      expect(AttendanceModel.arrivalBucketOf(8 * 60 + 49), 0);
      expect(AttendanceModel.arrivalBucketOf(8 * 60 + 50), 1);
      expect(AttendanceModel.arrivalBucketOf(9 * 60), 2);
      expect(AttendanceModel.arrivalBucketOf(9 * 60 + 10), 2);
      expect(AttendanceModel.arrivalBucketOf(9 * 60 + 11), 3);
      expect(AttendanceModel.arrivalBucketOf(9 * 60 + 21), 4);
      expect(AttendanceModel.arrivalBucketOf(9 * 60 + 31), 5);
      expect(AttendanceModel.arrivalBucketOf(9 * 60 + 50), 6);
      expect(AttendanceModel.onTimeBuckets, 3);
    });

    test('they count every arrival once and match present and late', () {
      final buckets = AttendanceModel.arrivalBuckets(AttendanceModel.employees, allWorkdays());
      final summary = AttendanceModel.summarize(AttendanceModel.employees, allWorkdays());
      expect(buckets.length, 7);
      expect(buckets.fold<int>(0, (a, b) => a + b), summary.present + summary.late);
      expect(
        buckets.take(AttendanceModel.onTimeBuckets).fold<int>(0, (a, b) => a + b),
        summary.present,
      );
      expect(
        buckets.skip(AttendanceModel.onTimeBuckets).fold<int>(0, (a, b) => a + b),
        summary.late,
      );
    });

    test('a single day only counts that day', () {
      final day = DateTime(2026, 11, 10);
      final buckets = AttendanceModel.arrivalBuckets(AttendanceModel.employees, [day]);
      final summary = AttendanceModel.summarize(AttendanceModel.employees, [day]);
      expect(buckets.fold<int>(0, (a, b) => a + b), summary.present + summary.late);
    });
  });

  group('heat levels', () {
    test('map rates onto four levels', () {
      expect(AttendanceModel.heatLevel(null), 0);
      expect(AttendanceModel.heatLevel(1), 4);
      expect(AttendanceModel.heatLevel(0.95), 4);
      expect(AttendanceModel.heatLevel(0.9499), 3);
      expect(AttendanceModel.heatLevel(0.85), 3);
      expect(AttendanceModel.heatLevel(0.8499), 2);
      expect(AttendanceModel.heatLevel(0.70), 2);
      expect(AttendanceModel.heatLevel(0.6999), 1);
      expect(AttendanceModel.heatLevel(0), 1);
    });
  });
}
