import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../widgets/app_button.dart';
import '../widgets/cursor.dart';
import 'attendance_charts.dart';
import 'attendance_controller.dart';
import 'attendance_export.dart';
import 'attendance_model.dart';
import 'attendance_strings.dart';
import 'attendance_style.dart';

Future<void> copyAttendanceCsv(String csv) => Clipboard.setData(ClipboardData(text: csv));

Color _statusColor(AttendanceStatus status, AppPalette palette) =>
    attendanceStatusColor(status, palette);

Color _heatColor(int level, AppPalette palette) => attendanceHeatColor(level, palette);

String _dateKey(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

class AttendanceDemo extends StatefulWidget {
  const AttendanceDemo({super.key, this.onExport = copyAttendanceCsv});

  final Future<void> Function(String csv) onExport;

  @override
  State<AttendanceDemo> createState() => _AttendanceDemoState();
}

class _AttendanceDemoState extends State<AttendanceDemo> {
  final AttendanceController _controller = AttendanceController();
  final TextEditingController _search = TextEditingController();
  Timer? _copiedTimer;
  int? _copiedRows;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncSearch);
  }

  void _syncSearch() {
    if (_search.text != _controller.query) _search.text = _controller.query;
  }

  @override
  void dispose() {
    _copiedTimer?.cancel();
    _controller.removeListener(_syncSearch);
    _controller.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _export(AttendanceStrings t) async {
    final rows = _controller.rows.length;
    await widget.onExport(AttendanceExport.build(_controller, t));
    if (!mounted) return;
    setState(() => _copiedRows = rows);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _copiedRows = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AttendanceStrings.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 960;
        final pad = constraints.maxWidth >= 700 ? 32.0 : 18.0;
        return ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final content =
                twoColumns
                    ? _wideBody(context, t, pad)
                    : _narrowBody(context, t, pad, constraints.maxWidth);
            final detail = _controller.detail;
            return Stack(
              children: [
                Positioned.fill(child: content),
                if (detail != null)
                  Positioned.fill(
                    child: _DetailPanel(
                      key: ValueKey('detail-${detail.id}'),
                      employee: detail,
                      month: _controller.month,
                      t: t,
                      onClose: _controller.closeDetail,
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _header(BuildContext context, AttendanceStrings t, bool wide) {
    return Padding(
      padding: const EdgeInsets.only(right: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.title, style: AppType.display(context, wide ? 34 : 24, height: 1.1)),
          const SizedBox(height: 8),
          Text(t.subtitle.toUpperCase(), style: AppType.label(context)),
        ],
      ),
    );
  }

  Widget _wideBody(BuildContext context, AttendanceStrings t, double pad) {
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, pad, pad, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context, t, true),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(width: 380, child: _RoleSwitch(controller: _controller, t: t)),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  t.roleHint(_controller.role),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body(context, size: 13, height: 1.35),
                ),
              ),
              const SizedBox(width: 18),
              _MonthNav(controller: _controller, t: t),
            ],
          ),
          const SizedBox(height: 14),
          _ScopeLine(controller: _controller, t: t),
          const SizedBox(height: 10),
          AttendanceCharts(controller: _controller, t: t),
          const SizedBox(height: 18),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 320,
                  child: SingleChildScrollView(child: _CalendarCard(controller: _controller, t: t)),
                ),
                const SizedBox(width: 24),
                Expanded(child: _recordsPanel(context, t, scrollable: true)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _narrowBody(BuildContext context, AttendanceStrings t, double pad, double width) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, pad, pad, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context, t, false),
          const SizedBox(height: 14),
          _RoleSwitch(controller: _controller, t: t),
          const SizedBox(height: 8),
          Text(t.roleHint(_controller.role), style: AppType.body(context, size: 13, height: 1.35)),
          const SizedBox(height: 12),
          _MonthNav(controller: _controller, t: t),
          const SizedBox(height: 12),
          _ScopeLine(controller: _controller, t: t),
          const SizedBox(height: 10),
          AttendanceCharts(controller: _controller, t: t),
          const SizedBox(height: 16),
          _CalendarCard(controller: _controller, t: t),
          const SizedBox(height: 16),
          _recordsPanel(context, t, scrollable: false),
        ],
      ),
    );
  }

  Widget _recordsPanel(BuildContext context, AttendanceStrings t, {required bool scrollable}) {
    final rows = _controller.rows;
    final list = _RecordsList(controller: _controller, rows: rows, t: t, scrollable: scrollable);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Filters(controller: _controller, t: t, search: _search),
        const SizedBox(height: 12),
        if (scrollable) Expanded(child: list) else list,
        const SizedBox(height: 12),
        _ExportBar(
          count:
              _controller.mode == AttendanceViewMode.monthSummary ||
                      _controller.mode == AttendanceViewMode.daySheet
                  ? t.employeeCount(rows.length)
                  : t.dayCount(rows.length),
          copiedRows: _copiedRows,
          t: t,
          onExport: () => _export(t),
        ),
      ],
    );
  }
}

class _RoleSwitch extends StatelessWidget {
  const _RoleSwitch({required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final role in AttendanceRole.values)
              Expanded(
                child: _Segment(
                  key: ValueKey('role-${role.name}'),
                  label: t.roleName(role),
                  selected: controller.role == role,
                  onTap: () => controller.setRole(role),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: CursorTarget(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? palette.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppType.body(
                  context,
                  size: 14,
                  height: 1.2,
                  weight: FontWeight.w500,
                  color: selected ? palette.background : palette.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthNav extends StatelessWidget {
  const _MonthNav({required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ArrowButton(
          key: const ValueKey('month-previous'),
          icon: Icons.chevron_left_rounded,
          label: t.previousMonth,
          onTap: controller.canGoPrevious ? () => controller.shiftMonth(-1) : null,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 128),
          child: Text(
            t.monthYear(controller.month),
            textAlign: TextAlign.center,
            style: AppType.body(
              context,
              size: 15,
              weight: FontWeight.w500,
              color: context.palette.ink,
            ),
          ),
        ),
        _ArrowButton(
          key: const ValueKey('month-next'),
          icon: Icons.chevron_right_rounded,
          label: t.nextMonth,
          onTap: controller.canGoNext ? () => controller.shiftMonth(1) : null,
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: CursorTarget(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.line),
                ),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: Icon(
                    icon,
                    size: 22,
                    color: enabled ? palette.ink : palette.muted.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScopeLine extends StatelessWidget {
  const _ScopeLine({required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final day = controller.day;
    final base = day == null ? t.monthYear(controller.month) : t.dateLong(day);
    final text =
        controller.role == AttendanceRole.employee
            ? base
            : '$base · ${t.employeeCount(controller.scope.length)}';
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppType.label(context, color: palette.accentText),
          ),
        ),
        if (day != null)
          _TextAction(
            key: const ValueKey('whole-month'),
            label: t.wholeMonth,
            onTap: () => controller.toggleDay(day),
          ),
      ],
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: CursorTarget(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Text(
              label,
              style: AppType.body(
                context,
                size: 13,
                height: 1.2,
                weight: FontWeight.w500,
                color: palette.accentText,
              ).copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ),
      ),
    );
  }
}

class _CellStyle {
  const _CellStyle({required this.fill, required this.text, required this.detail});

  final Color fill;
  final Color text;
  final String detail;
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final employeeView = controller.role == AttendanceRole.employee;
    final scope = controller.scope;

    _CellStyle? cellFor(DateTime day) {
      if (!AttendanceModel.isWorkday(day)) return null;
      if (employeeView) {
        final record = AttendanceModel.recordFor(AttendanceModel.selfEmployee, day)!;
        final color = _statusColor(record.status, palette);
        final solid = record.status == AttendanceStatus.present;
        return _CellStyle(
          fill: color.withValues(alpha: solid ? 0.85 : 0.55),
          text: solid ? palette.onAccent : palette.ink,
          detail: t.statusName(record.status),
        );
      }
      final rate = AttendanceModel.dayRate(scope, day);
      final level = AttendanceModel.heatLevel(rate);
      return _CellStyle(
        fill: _heatColor(level, palette),
        text: level == 4 ? palette.onAccent : palette.ink,
        detail: t.percent(rate),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.calendarTitle.toUpperCase(), style: AppType.label(context)),
            const SizedBox(height: 10),
            _CalendarGrid(
              month: controller.month,
              t: t,
              cellFor: cellFor,
              selected: controller.day,
              onTap: controller.toggleDay,
            ),
            const SizedBox(height: 12),
            employeeView ? _StatusLegend(t: t) : _HeatLegend(t: t),
          ],
        ),
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.t,
    required this.cellFor,
    this.selected,
    this.onTap,
    this.cellHeight = 42,
  });

  final int month;
  final AttendanceStrings t;
  final _CellStyle? Function(DateTime day) cellFor;
  final DateTime? selected;
  final ValueChanged<DateTime>? onTap;
  final double cellHeight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final first = DateTime(AttendanceModel.year, month, 1);
    final lead = first.weekday - 1;
    final length = DateTime(AttendanceModel.year, month + 1, 0).day;
    final weeks = ((lead + length) / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            for (final name in t.weekdaysShort)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: AppType.label(context, size: 11, color: palette.muted),
                  ),
                ),
              ),
          ],
        ),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var weekday = 0; weekday < 7; weekday++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final number = week * 7 + weekday - lead + 1;
                      if (number < 1 || number > length) return SizedBox(height: cellHeight);
                      final day = DateTime(AttendanceModel.year, month, number);
                      return _DayCell(
                        key: ValueKey('cal-${_dateKey(day)}'),
                        day: day,
                        style: cellFor(day),
                        selected: selected == day,
                        height: cellHeight,
                        t: t,
                        onTap: onTap == null ? null : () => onTap!(day),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.style,
    required this.selected,
    required this.height,
    required this.t,
    required this.onTap,
  });

  final DateTime day;
  final _CellStyle? style;
  final bool selected;
  final double height;
  final AttendanceStrings t;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = this.style;
    final number = Text(
      '${day.day}',
      maxLines: 1,
      style: AppType.body(
        context,
        size: 14,
        height: 1.1,
        weight: FontWeight.w500,
        color: style == null ? palette.muted.withValues(alpha: 0.55) : style.text,
      ),
    );
    if (style == null) {
      return ExcludeSemantics(child: SizedBox(height: height, child: Center(child: number)));
    }
    final interactive = onTap != null;
    final cell = Padding(
      padding: const EdgeInsets.all(2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: style.fill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? palette.ink : Colors.transparent,
            width: selected ? 2 : 1,
          ),
        ),
        child: SizedBox(height: height - 4, child: Center(child: number)),
      ),
    );
    return Semantics(
      button: interactive,
      selected: selected,
      label: t.dayLabel(day, style.detail),
      excludeSemantics: true,
      onTap: onTap,
      child:
          interactive
              ? CursorTarget(
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: cell),
              )
              : cell,
    );
  }
}

class _HeatLegend extends StatelessWidget {
  const _HeatLegend({required this.t});

  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: Row(
        children: [
          Text(t.legendLess, style: AppType.body(context, size: 12, height: 1.2)),
          const SizedBox(width: 8),
          for (final level in const [1, 2, 3, 4])
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: SizedBox(
                width: 18,
                height: 14,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _heatColor(level, palette),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 4),
          Text(t.legendMore, style: AppType.body(context, size: 12, height: 1.2)),
        ],
      ),
    );
  }
}

class _StatusLegend extends StatelessWidget {
  const _StatusLegend({required this.t});

  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: [
          for (final status in AttendanceStatus.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 10,
                  height: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _statusColor(status, palette),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(t.statusName(status), style: AppType.body(context, size: 12, height: 1.2)),
              ],
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dot,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: CursorTarget(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? palette.accent.withValues(alpha: 0.14) : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? palette.accentText : palette.line,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dot != null) ...[
                  SizedBox(
                    width: 8,
                    height: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body(
                      context,
                      size: 13,
                      height: 1.2,
                      weight: FontWeight.w500,
                      color: palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.controller, required this.t, required this.search});

  final AttendanceController controller;
  final AttendanceStrings t;
  final TextEditingController search;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final employeeView = controller.role == AttendanceRole.employee;
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!employeeView)
          TextField(
            key: const ValueKey('search'),
            controller: search,
            onChanged: controller.setQuery,
            style: AppType.body(context, size: 14, height: 1.3, color: palette.ink),
            cursorColor: palette.accentText,
            decoration: InputDecoration(
              isDense: true,
              hintText: t.searchHint,
              hintStyle: AppType.body(context, size: 14, height: 1.3),
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: palette.muted),
              filled: true,
              fillColor: palette.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              enabledBorder: border(palette.line),
              focusedBorder: border(palette.accentText, 1.5),
            ),
          ),
        if (controller.canFilterDepartment) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(
                key: const ValueKey('department-all'),
                label: t.allDepartments,
                selected: controller.department == null,
                onTap: () => controller.setDepartment(null),
              ),
              for (final department in Department.values)
                _Pill(
                  key: ValueKey('department-${department.name}'),
                  label: t.departmentName(department),
                  selected: controller.department == department,
                  onTap: () => controller.setDepartment(department),
                ),
            ],
          ),
        ],
        if (controller.canFilterStatus) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final status in AttendanceStatus.values)
                _Pill(
                  key: ValueKey('status-${status.name}'),
                  label: t.statusName(status),
                  selected: controller.status == status,
                  dot: _statusColor(status, palette),
                  onTap: () => controller.toggleStatus(status),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Col {
  const _Col(this.label, this.flex);

  final String label;
  final double flex;
}

class _RecordsList extends StatelessWidget {
  const _RecordsList({
    required this.controller,
    required this.rows,
    required this.t,
    required this.scrollable,
  });

  final AttendanceController controller;
  final List<AttendanceRow> rows;
  final AttendanceStrings t;
  final bool scrollable;

  List<_Col> _columns() {
    switch (controller.mode) {
      case AttendanceViewMode.monthSummary:
        return [
          _Col(t.colName, 3),
          _Col(t.colDepartment, 2),
          _Col(t.colAttendance, 1.4),
          _Col(t.colLate, 1),
          _Col(t.colAbsent, 1),
          _Col(t.colHours, 1.4),
        ];
      case AttendanceViewMode.daySheet:
        return [
          _Col(t.colName, 3),
          _Col(t.colDepartment, 2),
          _Col(t.colStatus, 1.8),
          _Col(t.colEntry, 1),
          _Col(t.colExit, 1),
          _Col(t.colHours, 1.2),
        ];
      case AttendanceViewMode.selfDays:
        return [
          _Col(t.colDate, 2.6),
          _Col(t.colStatus, 2),
          _Col(t.colEntry, 1),
          _Col(t.colExit, 1),
          _Col(t.colHours, 1.4),
        ];
    }
  }

  List<Widget> _cells(BuildContext context, AttendanceRow row) {
    final palette = context.palette;
    TextStyle plain() => AppType.body(context, size: 14, height: 1.3, color: palette.ink);
    Widget text(String value, {bool strong = false}) => Text(
      value,
      style:
          strong
              ? AppType.body(
                context,
                size: 14,
                height: 1.3,
                weight: FontWeight.w500,
                color: palette.ink,
              )
              : plain(),
    );
    final record = row.record;
    final summary = row.summary;
    switch (controller.mode) {
      case AttendanceViewMode.monthSummary:
        return [
          text(row.employee.name, strong: true),
          text(t.departmentName(row.employee.department)),
          text(t.percent(summary!.attendanceRate)),
          text('${summary.late}'),
          text('${summary.absent}'),
          text(t.hours(summary.averageWorkedMinutes)),
        ];
      case AttendanceViewMode.daySheet:
        return [
          text(row.employee.name, strong: true),
          text(t.departmentName(row.employee.department)),
          _StatusPill(status: record!.status, t: t),
          text(t.time(record.entryMinutes)),
          text(t.time(record.exitMinutes)),
          text(t.hours(record.workedMinutes)),
        ];
      case AttendanceViewMode.selfDays:
        return [
          text(t.dateShort(row.day!), strong: true),
          _StatusPill(status: record!.status, t: t),
          text(t.time(record.entryMinutes)),
          text(t.time(record.exitMinutes)),
          text(t.hours(record.workedMinutes)),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (rows.isEmpty) {
      return _EmptyState(controller: controller, t: t);
    }
    final columns = _columns();
    return LayoutBuilder(
      builder: (context, constraints) {
        final table = constraints.maxWidth >= 540;
        final items = <Widget>[
          for (final row in rows)
            _RecordRow(
              key: ValueKey(
                controller.mode == AttendanceViewMode.selfDays
                    ? 'row-${_dateKey(row.day!)}'
                    : 'row-${row.employee.id}',
              ),
              columns: columns,
              cells: _cells(context, row),
              table: table,
              highlighted:
                  controller.mode == AttendanceViewMode.selfDays && row.day == controller.day,
              onTap:
                  controller.mode == AttendanceViewMode.selfDays
                      ? () => controller.toggleDay(row.day!)
                      : () => controller.openDetail(row.employee),
            ),
        ];
        final body =
            scrollable
                ? SingleChildScrollView(child: Column(children: items))
                : Column(children: items);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (table)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Row(
                  children: [
                    for (final column in columns)
                      Expanded(
                        flex: (column.flex * 10).round(),
                        child: Text(
                          column.label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.label(context, size: 11, color: palette.muted),
                        ),
                      ),
                  ],
                ),
              ),
            if (scrollable) Expanded(child: body) else body,
          ],
        );
      },
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    super.key,
    required this.columns,
    required this.cells,
    required this.table,
    required this.highlighted,
    required this.onTap,
  });

  final List<_Col> columns;
  final List<Widget> cells;
  final bool table;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final Widget content;
    if (table) {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < columns.length; i++)
            Expanded(flex: (columns[i].flex * 10).round(), child: cells[i]),
        ],
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          cells.first,
          const SizedBox(height: 8),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              for (var i = 1; i < columns.length; i++)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      columns[i].label.toUpperCase(),
                      style: AppType.label(context, size: 10, color: palette.muted),
                    ),
                    const SizedBox(height: 3),
                    cells[i],
                  ],
                ),
            ],
          ),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: CursorTarget(
        child: Material(
          color: highlighted ? palette.accent.withValues(alpha: 0.12) : palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: highlighted ? palette.accentText : palette.line,
              width: highlighted ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: table ? 12 : 12),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status, required this.t});

  final AttendanceStatus status;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 8,
          height: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(color: _statusColor(status, palette), shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            t.statusName(status),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.body(context, size: 14, height: 1.3, color: palette.ink),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.noResults, style: AppType.display(context, 22, color: palette.ink)),
            const SizedBox(height: 6),
            Text(
              t.noResultsHint,
              textAlign: TextAlign.center,
              style: AppType.body(context, size: 14, height: 1.4),
            ),
            const SizedBox(height: 10),
            _TextAction(
              key: const ValueKey('clear-filters'),
              label: t.clearFilters,
              onTap: controller.clearFilters,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExportBar extends StatelessWidget {
  const _ExportBar({
    required this.count,
    required this.copiedRows,
    required this.t,
    required this.onExport,
  });

  final String count;
  final int? copiedRows;
  final AttendanceStrings t;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final copied = copiedRows;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            container: true,
            label: copied == null ? count : t.copied(copied),
            child: ExcludeSemantics(
              child: Text(
                copied == null ? count : t.copied(copied),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    copied == null
                        ? AppType.body(context, size: 13, height: 1.2)
                        : AppType.body(
                          context,
                          size: 13,
                          height: 1.2,
                          weight: FontWeight.w500,
                          color: palette.accentText,
                        ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        AppButton(
          label: t.exportLabel,
          onPressed: onExport,
          kind: AppButtonKind.outline,
          icon: Icons.content_copy_rounded,
          small: true,
        ),
      ],
    );
  }
}

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({
    super.key,
    required this.employee,
    required this.month,
    required this.t,
    required this.onClose,
  });

  final Employee employee;
  final int month;
  final AttendanceStrings t;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final summary = AttendanceModel.summarize([employee], AttendanceModel.workdays(month));

    _CellStyle? cellFor(DateTime day) {
      final record = AttendanceModel.recordFor(employee, day);
      if (record == null) return null;
      final solid = record.status == AttendanceStatus.present;
      return _CellStyle(
        fill: _statusColor(record.status, palette).withValues(alpha: solid ? 0.85 : 0.55),
        text: solid ? palette.onAccent : palette.ink,
        detail: t.statusName(record.status),
      );
    }

    Widget stat(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label.toUpperCase(), style: AppType.label(context, size: 10, color: palette.muted)),
        const SizedBox(height: 4),
        Text(value, style: AppType.display(context, 22, height: 1.1)),
      ],
    );

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
      child: Focus(
        autofocus: true,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SizedBox.expand(
                  child: Material(
                    color: palette.background,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: palette.line)),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.departmentName(employee.department).toUpperCase(),
                              style: AppType.label(context, color: palette.accentText),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.only(right: 40),
                              child: Text(
                                employee.name,
                                style: AppType.display(context, 28, height: 1.1),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t.monthYear(month),
                              style: AppType.body(context, size: 14, height: 1.3),
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 24,
                              runSpacing: 16,
                              children: [
                                stat(t.kpiAttendance, t.percent(summary.attendanceRate)),
                                stat(t.detailPunctuality, t.percent(summary.punctualityRate)),
                                stat(t.kpiLate, '${summary.late}'),
                                stat(t.kpiAbsent, '${summary.absent}'),
                                stat(t.detailLeave, '${summary.leave}'),
                                stat(t.kpiHours, t.hours(summary.averageWorkedMinutes)),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _CalendarGrid(month: month, t: t, cellFor: cellFor, cellHeight: 38),
                            const SizedBox(height: 12),
                            _StatusLegend(t: t),
                            const SizedBox(height: 22),
                            AppButton(
                              label: t.detailClose,
                              onPressed: onClose,
                              kind: AppButtonKind.outline,
                              icon: Icons.close_rounded,
                              small: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AttendancePreview extends StatelessWidget {
  const AttendancePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AttendanceStrings.of(context);
    final palette = context.palette;
    const month = 11;
    final summary = AttendanceModel.summarize(
      AttendanceModel.employees,
      AttendanceModel.workdays(month),
    );
    final first = DateTime(AttendanceModel.year, month, 1);
    final lead = math.max(0, first.weekday - 1);
    final length = DateTime(AttendanceModel.year, month + 1, 0).day;
    final weeks = ((lead + length) / 7).ceil();

    Widget figure(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.label(context, size: 10),
          ),
          const SizedBox(height: 4),
          Text(value, maxLines: 1, style: AppType.display(context, 24, color: palette.accentText)),
        ],
      ),
    );

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  figure(t.kpiAttendance, t.percent(summary.attendanceRate)),
                  figure(t.kpiLate, '${summary.late}'),
                  figure(t.kpiAbsent, '${summary.absent}'),
                ],
              ),
              const SizedBox(height: 14),
              for (var week = 0; week < weeks; week++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      for (var weekday = 0; weekday < 7; weekday++)
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final number = week * 7 + weekday - lead + 1;
                              final valid = number >= 1 && number <= length;
                              final day =
                                  valid ? DateTime(AttendanceModel.year, month, number) : null;
                              final workday = day != null && AttendanceModel.isWorkday(day);
                              final level =
                                  workday
                                      ? AttendanceModel.heatLevel(
                                        AttendanceModel.dayRate(AttendanceModel.employees, day),
                                      )
                                      : 0;
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: SizedBox(
                                  height: 18,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color:
                                          workday
                                              ? _heatColor(level, palette)
                                              : palette.line.withValues(alpha: valid ? 0.5 : 0),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
