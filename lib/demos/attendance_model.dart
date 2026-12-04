enum Department { operations, sales, support, administration }

enum AttendanceStatus { present, late, absent, leave }

enum AttendanceRole { admin, supervisor, employee }

class Employee {
  const Employee(this.id, this.name, this.department);

  final int id;
  final String name;
  final Department department;
}

class DayRecord {
  const DayRecord({required this.status, this.entryMinutes, this.exitMinutes});

  final AttendanceStatus status;
  final int? entryMinutes;
  final int? exitMinutes;

  int? get workedMinutes {
    final entry = entryMinutes;
    final exit = exitMinutes;
    if (entry == null || exit == null) return null;
    return exit - entry;
  }
}

class AttendanceSummary {
  const AttendanceSummary({
    required this.present,
    required this.late,
    required this.absent,
    required this.leave,
    required this.averageWorkedMinutes,
  });

  final int present;
  final int late;
  final int absent;
  final int leave;
  final int? averageWorkedMinutes;

  int get attended => present + late;

  double? get attendanceRate {
    final total = attended + absent;
    return total == 0 ? null : attended / total;
  }

  double? get punctualityRate => attended == 0 ? null : present / attended;
}

class AttendanceRow {
  const AttendanceRow({required this.employee, this.day, this.record, this.summary});

  final Employee employee;
  final DateTime? day;
  final DayRecord? record;
  final AttendanceSummary? summary;
}

class AttendanceModel {
  static const int year = 2026;
  static const List<int> months = [9, 10, 11];
  static const int lateAfterMinutes = 9 * 60 + 10;
  static const Department supervisorDepartment = Department.sales;

  static const List<Employee> employees = [
    Employee(0, 'Marcos Ibarra', Department.operations),
    Employee(1, 'Lucía Fernández', Department.operations),
    Employee(2, 'Tomás Ortega', Department.operations),
    Employee(3, 'Valeria Núñez', Department.operations),
    Employee(4, 'Hugo Salazar', Department.operations),
    Employee(5, 'Camila Reyes', Department.operations),
    Employee(6, 'Ana Robles', Department.sales),
    Employee(7, 'Diego Herrera', Department.sales),
    Employee(8, 'Paula Cisneros', Department.sales),
    Employee(9, 'Andrés Molina', Department.sales),
    Employee(10, 'Sofía Valdez', Department.sales),
    Employee(11, 'Mateo Aguirre', Department.sales),
    Employee(12, 'Elena Duarte', Department.support),
    Employee(13, 'Iván Castañeda', Department.support),
    Employee(14, 'Renata Pineda', Department.support),
    Employee(15, 'Bruno Lozano', Department.support),
    Employee(16, 'Daniela Ochoa', Department.support),
    Employee(17, 'Sergio Barrera', Department.support),
    Employee(18, 'Julia Montes', Department.administration),
    Employee(19, 'Rafael Beltrán', Department.administration),
    Employee(20, 'Natalia Vega', Department.administration),
    Employee(21, 'Emilio Cardoso', Department.administration),
    Employee(22, 'Mariana Soto', Department.administration),
    Employee(23, 'Leonardo Paz', Department.administration),
  ];

  static const int _selfId = 8;
  static const Set<int> _chronicallyLate = {7, 14, 21};

  static Employee get selfEmployee => employees[_selfId];

  static bool isWorkday(DateTime day) =>
      day.weekday != DateTime.saturday && day.weekday != DateTime.sunday;

  static List<DateTime> workdays(int month) {
    final days = <DateTime>[];
    var day = DateTime(year, month, 1);
    while (day.month == month) {
      if (isWorkday(day)) days.add(day);
      day = DateTime(year, month, day.day + 1);
    }
    return days;
  }

  static int _mix(int a, int b) {
    var h = (a * 31 + b * 131 + 7) & 0xFFFFFFFF;
    for (var i = 0; i < 3; i++) {
      h ^= h >> 15;
      h = (h * 40503) & 0xFFFFFFFF;
      h ^= h >> 13;
      h = (h * 24989 + 12345) & 0xFFFFFFFF;
    }
    return h;
  }

  static int _lateRatePerThousand(Employee employee) {
    if (_chronicallyLate.contains(employee.id)) return 240;
    return 60 + ((employee.id * 2) % 7) * 20;
  }

  static DayRecord? recordFor(Employee employee, DateTime day) {
    if (!isWorkday(day)) return null;
    final index = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(year)).inDays;
    final roll = _mix(employee.id, index) % 10000;
    if (roll < 400) return const DayRecord(status: AttendanceStatus.absent);
    if (roll < 800) return const DayRecord(status: AttendanceStatus.leave);
    final late = _mix(employee.id + 100, index) % 1000 < _lateRatePerThousand(employee);
    final entry =
        late
            ? lateAfterMinutes + 1 + _mix(employee.id + 200, index) % 40
            : 8 * 60 + 40 + _mix(employee.id + 200, index) % 31;
    final exit = 17 * 60 + 30 + _mix(employee.id + 300, index) % 91;
    return DayRecord(
      status: late ? AttendanceStatus.late : AttendanceStatus.present,
      entryMinutes: entry,
      exitMinutes: exit,
    );
  }

  static List<Employee> visibleFor(AttendanceRole role) {
    switch (role) {
      case AttendanceRole.admin:
        return employees;
      case AttendanceRole.supervisor:
        return [
          for (final employee in employees)
            if (employee.department == supervisorDepartment) employee,
        ];
      case AttendanceRole.employee:
        return [selfEmployee];
    }
  }

  static AttendanceSummary summarize(Iterable<Employee> people, Iterable<DateTime> days) {
    var present = 0;
    var late = 0;
    var absent = 0;
    var leave = 0;
    var worked = 0;
    var workedDays = 0;
    for (final employee in people) {
      for (final day in days) {
        final record = recordFor(employee, day);
        if (record == null) continue;
        switch (record.status) {
          case AttendanceStatus.present:
            present++;
          case AttendanceStatus.late:
            late++;
          case AttendanceStatus.absent:
            absent++;
          case AttendanceStatus.leave:
            leave++;
        }
        final minutes = record.workedMinutes;
        if (minutes != null) {
          worked += minutes;
          workedDays++;
        }
      }
    }
    return AttendanceSummary(
      present: present,
      late: late,
      absent: absent,
      leave: leave,
      averageWorkedMinutes: workedDays == 0 ? null : (worked / workedDays).round(),
    );
  }

  static double? dayRate(Iterable<Employee> people, DateTime day) {
    return summarize(people, [day]).attendanceRate;
  }

  static const int onTimeBuckets = 3;
  static const List<int> _bucketEdges = [529, 539, lateAfterMinutes, 560, 570, 580];

  static int arrivalBucketOf(int entryMinutes) {
    for (var i = 0; i < _bucketEdges.length; i++) {
      if (entryMinutes <= _bucketEdges[i]) return i;
    }
    return _bucketEdges.length;
  }

  static List<int> arrivalBuckets(Iterable<Employee> people, Iterable<DateTime> days) {
    final counts = List<int>.filled(_bucketEdges.length + 1, 0);
    for (final employee in people) {
      for (final day in days) {
        final entry = recordFor(employee, day)?.entryMinutes;
        if (entry != null) counts[arrivalBucketOf(entry)]++;
      }
    }
    return counts;
  }

  static int heatLevel(double? rate) {
    if (rate == null) return 0;
    if (rate >= 0.95) return 4;
    if (rate >= 0.85) return 3;
    if (rate >= 0.70) return 2;
    return 1;
  }
}
