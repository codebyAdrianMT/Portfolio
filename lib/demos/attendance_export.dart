import 'attendance_controller.dart';
import 'attendance_strings.dart';

class AttendanceExport {
  static String encode(List<List<String>> rows) {
    return rows.map((row) => row.map(_cell).join(',')).join('\n');
  }

  static String _cell(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static List<List<String>> table(AttendanceController controller, AttendanceStrings t) {
    final mode = controller.mode;
    final lines = <List<String>>[t.csvHeader(mode)];
    for (final row in controller.rows) {
      final summary = row.summary;
      final record = row.record;
      switch (mode) {
        case AttendanceViewMode.monthSummary:
          lines.add([
            row.employee.name,
            t.departmentName(row.employee.department),
            t.percent(summary!.attendanceRate),
            '${summary.late}',
            '${summary.absent}',
            t.hours(summary.averageWorkedMinutes),
          ]);
        case AttendanceViewMode.daySheet:
          lines.add([
            row.employee.name,
            t.departmentName(row.employee.department),
            t.statusName(record!.status),
            t.time(record.entryMinutes),
            t.time(record.exitMinutes),
            t.hours(record.workedMinutes),
          ]);
        case AttendanceViewMode.selfDays:
          lines.add([
            t.dateShort(row.day!),
            t.statusName(record!.status),
            t.time(record.entryMinutes),
            t.time(record.exitMinutes),
            t.hours(record.workedMinutes),
          ]);
      }
    }
    return lines;
  }

  static String build(AttendanceController controller, AttendanceStrings t) {
    return encode(table(controller, t));
  }
}
