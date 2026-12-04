import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'attendance_model.dart';

const Color attendanceAmber = Color(0xFFE0A526);

Color attendanceStatusColor(AttendanceStatus status, AppPalette palette) {
  switch (status) {
    case AttendanceStatus.present:
      return palette.accent;
    case AttendanceStatus.late:
      return attendanceAmber;
    case AttendanceStatus.absent:
      return palette.danger;
    case AttendanceStatus.leave:
      return palette.muted;
  }
}

Color attendanceHeatColor(int level, AppPalette palette) {
  switch (level) {
    case 4:
      return palette.accent.withValues(alpha: 0.85);
    case 3:
      return palette.accent.withValues(alpha: 0.5);
    case 2:
      return palette.accent.withValues(alpha: 0.26);
    case 1:
      return palette.danger.withValues(alpha: 0.5);
    default:
      return palette.surface;
  }
}
