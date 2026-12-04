import 'package:flutter/foundation.dart';

import 'attendance_model.dart';

enum AttendanceViewMode { monthSummary, daySheet, selfDays }

class AttendanceController extends ChangeNotifier {
  AttendanceRole _role = AttendanceRole.admin;
  int _month = AttendanceModel.months.last;
  DateTime? _day;
  String _query = '';
  Department? _department;
  AttendanceStatus? _status;
  Employee? _detail;

  AttendanceRole get role => _role;
  int get month => _month;
  DateTime? get day => _day;
  String get query => _query;
  Department? get department => _department;
  AttendanceStatus? get status => _status;
  Employee? get detail => _detail;

  bool get canGoPrevious => _month > AttendanceModel.months.first;
  bool get canGoNext => _month < AttendanceModel.months.last;
  bool get canFilterDepartment => _role == AttendanceRole.admin;
  bool get canOpenDetail => _role != AttendanceRole.employee;
  bool get canFilterStatus => _role == AttendanceRole.employee || _day != null;
  bool get hasActiveFilters => _query.isNotEmpty || _department != null || _status != null;

  AttendanceViewMode get mode {
    if (_role == AttendanceRole.employee) return AttendanceViewMode.selfDays;
    return _day == null ? AttendanceViewMode.monthSummary : AttendanceViewMode.daySheet;
  }

  List<DateTime> get days => _day != null ? [_day!] : AttendanceModel.workdays(_month);

  List<Employee> get scope {
    final needle = _normalize(_query);
    return [
      for (final employee in AttendanceModel.visibleFor(_role))
        if ((_department == null || employee.department == _department) &&
            (needle.isEmpty || _normalize(employee.name).contains(needle)))
          employee,
    ];
  }

  AttendanceSummary get summary => AttendanceModel.summarize(scope, days);

  List<AttendanceRow> get rows {
    final people = scope;
    switch (mode) {
      case AttendanceViewMode.monthSummary:
        final workdays = AttendanceModel.workdays(_month);
        return [
          for (final employee in people)
            AttendanceRow(
              employee: employee,
              summary: AttendanceModel.summarize([employee], workdays),
            ),
        ];
      case AttendanceViewMode.daySheet:
        return [
          for (final employee in people)
            if (_matchesStatus(AttendanceModel.recordFor(employee, _day!)))
              AttendanceRow(
                employee: employee,
                day: _day,
                record: AttendanceModel.recordFor(employee, _day!),
              ),
        ];
      case AttendanceViewMode.selfDays:
        final employee = AttendanceModel.selfEmployee;
        return [
          for (final workday in AttendanceModel.workdays(_month))
            if (_matchesStatus(AttendanceModel.recordFor(employee, workday)))
              AttendanceRow(
                employee: employee,
                day: workday,
                record: AttendanceModel.recordFor(employee, workday),
              ),
        ];
    }
  }

  bool _matchesStatus(DayRecord? record) {
    if (record == null) return false;
    return _status == null || record.status == _status;
  }

  static String _normalize(String text) {
    const from = 'áàäâéèëêíìïîóòöôúùüûñ';
    const to = 'aaaaeeeeiiiioooouuuun';
    final buffer = StringBuffer();
    for (final rune in text.trim().toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString();
  }

  void setRole(AttendanceRole role) {
    if (role == _role) return;
    _role = role;
    _day = null;
    _query = '';
    _department = null;
    _status = null;
    _detail = null;
    notifyListeners();
  }

  void setMonth(int month) {
    if (month == _month || !AttendanceModel.months.contains(month)) return;
    _month = month;
    _day = null;
    _detail = null;
    if (_role != AttendanceRole.employee) _status = null;
    notifyListeners();
  }

  void shiftMonth(int delta) => setMonth(_month + delta);

  void toggleDay(DateTime day) {
    if (!AttendanceModel.isWorkday(day) || day.month != _month) return;
    if (_day == day) {
      _day = null;
      if (_role != AttendanceRole.employee) _status = null;
    } else {
      _day = day;
    }
    notifyListeners();
  }

  void setQuery(String query) {
    if (query == _query) return;
    _query = query;
    notifyListeners();
  }

  void setDepartment(Department? department) {
    if (!canFilterDepartment || department == _department) return;
    _department = department;
    notifyListeners();
  }

  void toggleStatus(AttendanceStatus status) {
    if (!canFilterStatus) return;
    _status = _status == status ? null : status;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _query = '';
    _department = null;
    _status = null;
    notifyListeners();
  }

  void openDetail(Employee employee) {
    if (!canOpenDetail || !AttendanceModel.visibleFor(_role).contains(employee)) return;
    _detail = employee;
    notifyListeners();
  }

  void closeDetail() {
    if (_detail == null) return;
    _detail = null;
    notifyListeners();
  }
}
