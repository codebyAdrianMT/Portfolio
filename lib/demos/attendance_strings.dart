import 'package:flutter/widgets.dart';

import '../core/app_controller.dart';
import 'attendance_controller.dart';
import 'attendance_model.dart';

class AttendanceStrings {
  const AttendanceStrings({
    required this.title,
    required this.subtitle,
    required this.viewingAs,
    required this.calendarTitle,
    required this.legendLess,
    required this.legendMore,
    required this.wholeMonth,
    required this.searchHint,
    required this.allDepartments,
    required this.clearFilters,
    required this.noResults,
    required this.noResultsHint,
    required this.previousMonth,
    required this.nextMonth,
    required this.chartTrend,
    required this.chartStatus,
    required this.chartArrival,
    required this.kpiAttendance,
    required this.kpiLate,
    required this.kpiAbsent,
    required this.kpiHours,
    required this.colName,
    required this.colDepartment,
    required this.colAttendance,
    required this.colLate,
    required this.colAbsent,
    required this.colHours,
    required this.colStatus,
    required this.colEntry,
    required this.colExit,
    required this.colDate,
    required this.exportLabel,
    required this.copiedOne,
    required this.copiedMany,
    required this.employeesOne,
    required this.employeesMany,
    required this.daysOne,
    required this.daysMany,
    required this.detailClose,
    required this.detailPunctuality,
    required this.detailLeave,
    required this.empty,
    required this.rowsLabel,
    required this.months,
    required this.weekdaysShort,
    required this.weekdaysLong,
    required this.dateOrder,
    required this.roleNames,
    required this.roleHints,
    required this.statusNames,
    required this.departmentNames,
  });

  final String title;
  final String subtitle;
  final String viewingAs;
  final String calendarTitle;
  final String legendLess;
  final String legendMore;
  final String wholeMonth;
  final String searchHint;
  final String allDepartments;
  final String clearFilters;
  final String noResults;
  final String noResultsHint;
  final String previousMonth;
  final String nextMonth;
  final String chartTrend;
  final String chartStatus;
  final String chartArrival;
  final String kpiAttendance;
  final String kpiLate;
  final String kpiAbsent;
  final String kpiHours;
  final String colName;
  final String colDepartment;
  final String colAttendance;
  final String colLate;
  final String colAbsent;
  final String colHours;
  final String colStatus;
  final String colEntry;
  final String colExit;
  final String colDate;
  final String exportLabel;
  final String copiedOne;
  final String copiedMany;
  final String employeesOne;
  final String employeesMany;
  final String daysOne;
  final String daysMany;
  final String detailClose;
  final String detailPunctuality;
  final String detailLeave;
  final String empty;
  final String rowsLabel;
  final List<String> months;
  final List<String> weekdaysShort;
  final List<String> weekdaysLong;
  final bool dateOrder;
  final Map<AttendanceRole, String> roleNames;
  final Map<AttendanceRole, String> roleHints;
  final Map<AttendanceStatus, String> statusNames;
  final Map<Department, String> departmentNames;

  String roleName(AttendanceRole role) => roleNames[role]!;

  String roleHint(AttendanceRole role) => roleHints[role]!;

  String statusName(AttendanceStatus status) => statusNames[status]!;

  String departmentName(Department department) => departmentNames[department]!;

  String monthName(int month) => months[month - 1];

  String monthYear(int month) => '${monthName(month)} ${AttendanceModel.year}';

  String time(int? minutes) {
    if (minutes == null) return empty;
    return '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';
  }

  String hours(int? minutes) => minutes == null ? empty : '${time(minutes)} h';

  String percent(double? rate) => rate == null ? empty : '${(rate * 100).round()}%';

  String dateLong(DateTime day) {
    final weekday = weekdaysLong[day.weekday - 1];
    final month = monthName(day.month);
    return dateOrder ? '$weekday ${day.day} de $month' : '$weekday, $month ${day.day}';
  }

  String dateShort(DateTime day) {
    final weekday = weekdaysShort[day.weekday - 1];
    final month = monthName(day.month).substring(0, 3);
    return dateOrder ? '$weekday ${day.day} $month' : '$weekday, $month ${day.day}';
  }

  String copied(int rows) => rows == 1 ? copiedOne : copiedMany.replaceFirst('{n}', '$rows');

  String employeeCount(int count) =>
      count == 1 ? employeesOne : employeesMany.replaceFirst('{n}', '$count');

  String dayCount(int count) => count == 1 ? daysOne : daysMany.replaceFirst('{n}', '$count');

  String dayLabel(DateTime day, String detail) => '${dateLong(day)}: $detail';

  List<String> csvHeader(AttendanceViewMode mode) {
    switch (mode) {
      case AttendanceViewMode.monthSummary:
        return [colName, colDepartment, colAttendance, colLate, colAbsent, colHours];
      case AttendanceViewMode.daySheet:
        return [colName, colDepartment, colStatus, colEntry, colExit, colHours];
      case AttendanceViewMode.selfDays:
        return [colDate, colStatus, colEntry, colExit, colHours];
    }
  }

  static const es = AttendanceStrings(
    title: 'Panel de asistencia',
    subtitle: 'Demostración con datos simulados',
    viewingAs: 'Viendo como',
    calendarTitle: 'Calendario',
    legendLess: 'Menos',
    legendMore: 'Más',
    wholeMonth: 'Ver todo el mes',
    searchHint: 'Buscar por nombre',
    allDepartments: 'Todos los departamentos',
    clearFilters: 'Limpiar filtros',
    noResults: 'Sin resultados',
    noResultsHint: 'Prueba con otro nombre o quita los filtros.',
    previousMonth: 'Mes anterior',
    nextMonth: 'Mes siguiente',
    chartTrend: 'Asistencia por día',
    chartStatus: 'Distribución',
    chartArrival: 'Hora de entrada',
    kpiAttendance: 'Asistencia',
    kpiLate: 'Retardos',
    kpiAbsent: 'Faltas',
    kpiHours: 'Horas por día',
    colName: 'Nombre',
    colDepartment: 'Departamento',
    colAttendance: 'Asistencia',
    colLate: 'Retardos',
    colAbsent: 'Faltas',
    colHours: 'Horas',
    colStatus: 'Estado',
    colEntry: 'Entrada',
    colExit: 'Salida',
    colDate: 'Fecha',
    exportLabel: 'Exportar CSV',
    copiedOne: 'Copiado · 1 fila',
    copiedMany: 'Copiado · {n} filas',
    employeesOne: '1 empleado',
    employeesMany: '{n} empleados',
    daysOne: '1 día',
    daysMany: '{n} días',
    detailClose: 'Cerrar ficha',
    detailPunctuality: 'Puntualidad',
    detailLeave: 'Permisos',
    empty: '—',
    rowsLabel: 'Registros',
    months: [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ],
    weekdaysShort: ['Lu', 'Ma', 'Mi', 'Ju', 'Vi', 'Sá', 'Do'],
    weekdaysLong: ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'],
    dateOrder: true,
    roleNames: {
      AttendanceRole.admin: 'Administrador',
      AttendanceRole.supervisor: 'Supervisor',
      AttendanceRole.employee: 'Empleado',
    },
    roleHints: {
      AttendanceRole.admin: 'Todo el personal y filtro por departamento',
      AttendanceRole.supervisor: 'Solo el equipo de Ventas',
      AttendanceRole.employee: 'Solo su propio historial',
    },
    statusNames: {
      AttendanceStatus.present: 'Presente',
      AttendanceStatus.late: 'Retardo',
      AttendanceStatus.absent: 'Falta',
      AttendanceStatus.leave: 'Permiso',
    },
    departmentNames: {
      Department.operations: 'Operaciones',
      Department.sales: 'Ventas',
      Department.support: 'Soporte',
      Department.administration: 'Administración',
    },
  );

  static const en = AttendanceStrings(
    title: 'Attendance dashboard',
    subtitle: 'Demo with simulated data',
    viewingAs: 'Viewing as',
    calendarTitle: 'Calendar',
    legendLess: 'Less',
    legendMore: 'More',
    wholeMonth: 'View whole month',
    searchHint: 'Search by name',
    allDepartments: 'All departments',
    clearFilters: 'Clear filters',
    noResults: 'No results',
    noResultsHint: 'Try another name or remove the filters.',
    previousMonth: 'Previous month',
    nextMonth: 'Next month',
    chartTrend: 'Attendance by day',
    chartStatus: 'Breakdown',
    chartArrival: 'Check-in time',
    kpiAttendance: 'Attendance',
    kpiLate: 'Late arrivals',
    kpiAbsent: 'Absences',
    kpiHours: 'Hours per day',
    colName: 'Name',
    colDepartment: 'Department',
    colAttendance: 'Attendance',
    colLate: 'Late',
    colAbsent: 'Absences',
    colHours: 'Hours',
    colStatus: 'Status',
    colEntry: 'Check-in',
    colExit: 'Check-out',
    colDate: 'Date',
    exportLabel: 'Export CSV',
    copiedOne: 'Copied · 1 row',
    copiedMany: 'Copied · {n} rows',
    employeesOne: '1 employee',
    employeesMany: '{n} employees',
    daysOne: '1 day',
    daysMany: '{n} days',
    detailClose: 'Close profile',
    detailPunctuality: 'Punctuality',
    detailLeave: 'Leave',
    empty: '—',
    rowsLabel: 'Records',
    months: [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    weekdaysShort: ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'],
    weekdaysLong: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    dateOrder: false,
    roleNames: {
      AttendanceRole.admin: 'Admin',
      AttendanceRole.supervisor: 'Supervisor',
      AttendanceRole.employee: 'Employee',
    },
    roleHints: {
      AttendanceRole.admin: 'All staff, with a department filter',
      AttendanceRole.supervisor: 'Sales team only',
      AttendanceRole.employee: 'Their own history only',
    },
    statusNames: {
      AttendanceStatus.present: 'On time',
      AttendanceStatus.late: 'Late',
      AttendanceStatus.absent: 'Absent',
      AttendanceStatus.leave: 'On leave',
    },
    departmentNames: {
      Department.operations: 'Operations',
      Department.sales: 'Sales',
      Department.support: 'Support',
      Department.administration: 'Administration',
    },
  );

  static AttendanceStrings of(BuildContext context) {
    return AppScope.of(context).isEnglish ? en : es;
  }
}
