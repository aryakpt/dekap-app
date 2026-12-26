import 'package:dekap/core/widgets/month_calendar.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:material_ui/material_ui.dart';

class CycleCalendar extends StatelessWidget {
  const CycleCalendar(
      {super.key,
      required this.forecast,
      required this.onDayTap,
      this.selected,
      this.futureEnabled = false,
      this.elevated = true});

  final CycleForecast forecast;
  final ValueChanged<DateTime> onDayTap;
  final DateTime? selected;
  final bool futureEnabled;
  final bool elevated;

  @override
  Widget build(BuildContext context) => MonthCalendar(
        today: forecast.today,
        styleOf: (day) => _styleOf(context, forecast.markOf(day)),
        onDayTap: onDayTap,
        selected: selected,
        futureEnabled: futureEnabled,
        elevated: elevated,
      );
}

extension DayMarkLabel on DayMark {
  String? get label => switch (this) {
        DayMark.none => null,
        DayMark.period => 'Haid',
        DayMark.predictedPeriod => 'Perkiraan haid',
        DayMark.fertile => 'Masa subur',
        DayMark.ovulation => 'Ovulasi',
      };
}

CalendarDayStyle _styleOf(BuildContext context, DayMark mark) {
  final d = context.dekapDecor;
  final c = context.dekapColors;
  final fertile = Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(d.butter.background, d.butter.accent, 0.3)!
      : d.butter.background;
  return CalendarDayStyle(
    label: mark.label,
    foreground: switch (mark) {
      DayMark.period => c.onAccent,
      DayMark.fertile || DayMark.ovulation => d.butter.foreground,
      _ => null,
    },
    decoration: switch (mark) {
      DayMark.none => CalendarDayStyle.plain,
      DayMark.period => BoxDecoration(shape: BoxShape.circle, color: c.accent),
      DayMark.predictedPeriod => BoxDecoration(
          shape: BoxShape.circle,
          border:
              Border.all(color: d.coral.accent, width: DekapBorderWidth.thick)),
      DayMark.fertile => BoxDecoration(shape: BoxShape.circle, color: fertile),
      DayMark.ovulation => BoxDecoration(
          shape: BoxShape.circle,
          color: fertile,
          border: Border.all(
              color: d.butter.accent, width: DekapBorderWidth.thick)),
    },
  );
}

class CycleLegend extends StatelessWidget {
  const CycleLegend({super.key});

  @override
  Widget build(BuildContext context) => CalendarLegend(items: [
        for (final mark in DayMark.values)
          if (mark.label case final label?) (_styleOf(context, mark), label),
      ]);
}
