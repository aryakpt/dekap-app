import 'package:dekap/core/widgets/month_calendar.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/calendar/domain/entities/calendar_mark.dart';
import 'package:material_ui/material_ui.dart';

extension CalendarMarkLabel on CalendarMark {
  String? get label => switch (this) {
        CalendarMark.none => null,
        CalendarMark.trimester1 => 'Trimester 1',
        CalendarMark.trimester2 => 'Trimester 2',
        CalendarMark.trimester3 => 'Trimester 3',
        CalendarMark.dueDate => 'Perkiraan lahir',
        CalendarMark.birth => 'Hari lahir',
        CalendarMark.monthAge => 'Genap bulan',
        CalendarMark.correctedStart => 'Usia koreksi mulai',
      };
}

CalendarDayStyle markStyle(BuildContext context, CalendarMark mark,
    {bool dot = false, String? label}) {
  final d = context.dekapDecor;
  final c = context.dekapColors;
  final tint = switch (mark) {
    CalendarMark.trimester1 => d.mint,
    CalendarMark.trimester2 || CalendarMark.correctedStart => d.sky,
    CalendarMark.trimester3 => d.lilac,
    CalendarMark.monthAge => d.butter,
    _ => null,
  };
  final (background, foreground) = switch (mark) {
    CalendarMark.dueDate || CalendarMark.birth => (c.accent, c.onAccent),
    _ => (tint?.background, tint?.foreground),
  };
  return CalendarDayStyle(
    label: label ?? mark.label,
    foreground: foreground,
    dot: dot,
    decoration: BoxDecoration(shape: BoxShape.circle, color: background),
  );
}
