import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/cursor.dart';
import 'attendance_controller.dart';
import 'attendance_model.dart';
import 'attendance_strings.dart';
import 'attendance_style.dart';

const double _cardHeight = 118;
const double _hoursScale = 11 * 60;
const double _rateFloor = 0.6;

class AttendanceCharts extends StatelessWidget {
  const AttendanceCharts({super.key, required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final summary = controller.summary;
    final employee = controller.role == AttendanceRole.employee;
    final trend = _ChartCard(
      title: employee ? t.kpiHours : t.chartTrend,
      child: _TrendChart(key: const ValueKey('chart-trend'), controller: controller, t: t),
    );
    final status = _ChartCard(
      title: t.chartStatus,
      child: _StatusChart(key: const ValueKey('chart-status'), summary: summary, t: t),
    );
    final arrival = _ChartCard(
      title: t.chartArrival,
      child: _ArrivalChart(key: const ValueKey('chart-arrival'), controller: controller, t: t),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final Widget cards;
        if (constraints.maxWidth >= 860) {
          cards = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: trend),
              const SizedBox(width: 10),
              Expanded(flex: 4, child: status),
              const SizedBox(width: 10),
              Expanded(flex: 4, child: arrival),
            ],
          );
        } else if (constraints.maxWidth >= 520) {
          cards = Column(
            children: [
              trend,
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: status),
                  const SizedBox(width: 10),
                  Expanded(child: arrival),
                ],
              ),
            ],
          );
        } else {
          cards = Column(
            children: [
              trend,
              const SizedBox(height: 10),
              status,
              const SizedBox(height: 10),
              arrival,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_StatStrip(summary: summary, t: t), const SizedBox(height: 8), cards],
        );
      },
    );
  }
}

class _StatStrip extends StatelessWidget {
  const _StatStrip({required this.summary, required this.t});

  final AttendanceSummary summary;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = [
      (palette.accent, t.percent(summary.attendanceRate), t.kpiAttendance),
      (attendanceAmber, '${summary.late}', t.kpiLate),
      (palette.danger, '${summary.absent}', t.kpiAbsent),
      (palette.muted, t.hours(summary.averageWorkedMinutes), t.kpiHours),
    ];
    return Semantics(
      container: true,
      label: [for (final item in items) '${item.$3}: ${item.$2}'].join(', '),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: 18,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final item in items)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 8,
                    height: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: item.$1, shape: BoxShape.circle),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.$2,
                    style: AppType.body(
                      context,
                      size: 14,
                      height: 1.2,
                      weight: FontWeight.w600,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(item.$3, style: AppType.body(context, size: 12, height: 1.2)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: _cardHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.line),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.label(context, size: 10, color: palette.muted),
              ),
              const SizedBox(height: 6),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar {
  const _Bar({this.value, required this.color, this.dot = false});

  final double? value;
  final Color color;
  final bool dot;
}

class _Ref {
  const _Ref(this.value, this.label);

  final double value;
  final String? label;
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.bars,
    required this.selected,
    required this.lineColor,
    required this.textColor,
    required this.ink,
    required this.style,
    this.gutter = 0,
    this.topLabel,
    this.bottomLabel,
    this.xLabels = const {},
    this.refs = const [],
    this.dividerAfter,
  });

  final List<_Bar> bars;
  final int? selected;
  final Color lineColor;
  final Color textColor;
  final Color ink;
  final TextStyle style;
  final double gutter;
  final String? topLabel;
  final String? bottomLabel;
  final Map<double, String> xLabels;
  final List<_Ref> refs;
  final int? dividerAfter;

  static const double _bottom = 14;

  void _text(
    Canvas canvas,
    String text,
    Offset anchor, {
    required double align,
    double? minX,
    double? maxX,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style.copyWith(color: textColor)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    var dx = anchor.dx - painter.width * align;
    if (minX != null) dx = math.max(minX, dx);
    if (maxX != null) dx = math.min(maxX - painter.width, dx);
    painter.paint(canvas, Offset(dx, anchor.dy));
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    if (total == 0) return;
    final direction = (b - a) / total;
    var travelled = 0.0;
    while (travelled < total) {
      final end = math.min(travelled + 4, total);
      canvas.drawLine(a + direction * travelled, a + direction * end, paint);
      travelled += 7;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final plot = Rect.fromLTRB(gutter, 2, size.width, size.height - _bottom);
    final line =
        Paint()
          ..color = lineColor
          ..strokeWidth = 1;
    canvas.drawLine(Offset(plot.left, plot.bottom), Offset(plot.right, plot.bottom), line);

    for (final ref in refs) {
      final y = plot.bottom - ref.value * plot.height;
      _dashed(canvas, Offset(plot.left, y), Offset(plot.right, y), line);
      final label = ref.label;
      if (label != null) {
        _text(canvas, label, Offset(plot.right, y - 11), align: 1);
      }
    }

    final slot = plot.width / bars.length;
    final barWidth = math.max(2.0, slot * 0.62);
    for (var i = 0; i < bars.length; i++) {
      final bar = bars[i];
      final x = plot.left + slot * i + (slot - barWidth) / 2;
      final dim = selected != null && selected != i;
      final color = dim ? bar.color.withValues(alpha: bar.color.a * 0.45) : bar.color;
      if (bar.dot) {
        canvas.drawCircle(Offset(x + barWidth / 2, plot.bottom - 3), 2.5, Paint()..color = color);
        continue;
      }
      final value = bar.value;
      if (value == null) continue;
      final height = math.max(2.0, value.clamp(0.0, 1.0) * plot.height);
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x, plot.bottom - height, barWidth, height),
        topLeft: const Radius.circular(2),
        topRight: const Radius.circular(2),
      );
      canvas.drawRRect(rect, Paint()..color = color);
      if (selected == i) {
        canvas.drawRRect(
          rect.inflate(1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = ink,
        );
      }
    }

    final divider = dividerAfter;
    if (divider != null) {
      final x = plot.left + slot * (divider + 1);
      _dashed(
        canvas,
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        line..color = ink.withValues(alpha: 0.45),
      );
    }

    if (topLabel != null) {
      _text(canvas, topLabel!, Offset(gutter - 5, plot.top - 1), align: 1, minX: 0);
    }
    if (bottomLabel != null) {
      _text(canvas, bottomLabel!, Offset(gutter - 5, plot.bottom - 11), align: 1, minX: 0);
    }
    for (final entry in xLabels.entries) {
      _text(
        canvas,
        entry.value,
        Offset(plot.left + slot * entry.key, plot.bottom + 2),
        align: 0.5,
        minX: plot.left,
        maxX: size.width,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) => true;
}

TextStyle _axisStyle(BuildContext context) =>
    AppType.body(context, size: 10, height: 1.1).copyWith(letterSpacing: 0);

class _TrendChart extends StatelessWidget {
  const _TrendChart({super.key, required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  static const double _gutter = 30;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final employee = controller.role == AttendanceRole.employee;
    final days = AttendanceModel.workdays(controller.month);
    final scope = controller.scope;
    final bars = <_Bar>[];
    for (final day in days) {
      if (employee) {
        final record = AttendanceModel.recordFor(AttendanceModel.selfEmployee, day)!;
        final worked = record.workedMinutes;
        final color = attendanceStatusColor(record.status, palette);
        bars.add(
          worked == null
              ? _Bar(color: color, dot: true)
              : _Bar(value: worked / _hoursScale, color: color),
        );
      } else {
        final rate = AttendanceModel.dayRate(scope, day);
        bars.add(
          _Bar(
            value: rate == null ? null : (rate - _rateFloor) / (1 - _rateFloor),
            color: attendanceHeatColor(AttendanceModel.heatLevel(rate), palette),
          ),
        );
      }
    }
    final selectedDay = controller.day;
    final selected = selectedDay == null ? null : days.indexWhere((day) => day == selectedDay);
    final n = days.length;

    return Semantics(
      container: true,
      label: employee ? t.kpiHours : t.chartTrend,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return CursorTarget(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final x = details.localPosition.dx - _gutter;
                  if (x < 0) return;
                  final index = (x / ((constraints.maxWidth - _gutter) / n)).floor().clamp(
                    0,
                    n - 1,
                  );
                  controller.toggleDay(days[index]);
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _BarsPainter(
                    bars: bars,
                    selected: selected == -1 ? null : selected,
                    lineColor: palette.line,
                    textColor: palette.muted,
                    ink: palette.ink,
                    style: _axisStyle(context),
                    gutter: _gutter,
                    topLabel: employee ? '11 h' : '100%',
                    bottomLabel: employee ? '0' : '${(_rateFloor * 100).round()}%',
                    xLabels: {0.5: '${days.first.day}', n - 0.5: '${days.last.day}'},
                    refs:
                        employee
                            ? const [_Ref(540 / _hoursScale, '9 h')]
                            : const [_Ref((0.9 - _rateFloor) / (1 - _rateFloor), null)],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ArrivalChart extends StatelessWidget {
  const _ArrivalChart({super.key, required this.controller, required this.t});

  final AttendanceController controller;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final counts = AttendanceModel.arrivalBuckets(controller.scope, controller.days);
    final peak = counts.fold<int>(0, math.max);
    final bars = [
      for (var i = 0; i < counts.length; i++)
        _Bar(
          value: peak == 0 ? null : counts[i] / peak,
          color: i < AttendanceModel.onTimeBuckets ? palette.accent : attendanceAmber,
        ),
    ];
    return Semantics(
      container: true,
      label: t.chartArrival,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return CustomPaint(
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: _BarsPainter(
                bars: bars,
                selected: null,
                lineColor: palette.line,
                textColor: palette.muted,
                ink: palette.ink,
                style: _axisStyle(context),
                xLabels: {
                  0.5: t.time(8 * 60 + 40),
                  AttendanceModel.onTimeBuckets.toDouble(): t.time(
                    AttendanceModel.lateAfterMinutes,
                  ),
                  counts.length - 0.5: t.time(9 * 60 + 50),
                },
                dividerAfter: AttendanceModel.onTimeBuckets - 1,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatusChart extends StatelessWidget {
  const _StatusChart({super.key, required this.summary, required this.t});

  final AttendanceSummary summary;
  final AttendanceStrings t;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final entries = [
      (AttendanceStatus.present, summary.present),
      (AttendanceStatus.late, summary.late),
      (AttendanceStatus.absent, summary.absent),
      (AttendanceStatus.leave, summary.leave),
    ];
    return Semantics(
      container: true,
      label: [for (final e in entries) '${t.statusName(e.$1)}: ${e.$2}'].join(', '),
      child: ExcludeSemantics(
        child: Row(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DonutPainter(
                        values: [for (final e in entries) e.$2.toDouble()],
                        colors: [for (final e in entries) attendanceStatusColor(e.$1, palette)],
                        track: palette.line,
                      ),
                    ),
                  ),
                  Text(
                    t.percent(summary.attendanceRate),
                    style: AppType.display(context, 15, color: palette.ink),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final entry in entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 8,
                            height: 8,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: attendanceStatusColor(entry.$1, palette),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              t.statusName(entry.$1),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.body(context, size: 12, height: 1.2),
                            ),
                          ),
                          Text(
                            '${entry.$2}',
                            style: AppType.body(
                              context,
                              size: 12,
                              height: 1.2,
                              weight: FontWeight.w600,
                              color: palette.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.values, required this.colors, required this.track});

  final List<double> values;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    final total = values.fold<double>(0, (a, b) => a + b);
    if (total == 0) return;
    final visible = values.where((value) => value > 0).length;
    final gap = visible > 1 ? 0.05 : 0.0;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = values[i] / total * math.pi * 2;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0.01, sweep - gap),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = colors[i],
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => true;
}
