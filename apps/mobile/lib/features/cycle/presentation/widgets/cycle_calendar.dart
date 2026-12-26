import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:material_ui/material_ui.dart';

class CycleCalendar extends StatefulWidget {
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
  State<CycleCalendar> createState() => _CycleCalendarState();
}

class _CycleCalendarState extends State<CycleCalendar> {
  late DateTime _month = _monthOf(widget.selected ?? widget.forecast.today);

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final leading = _month.weekday - 1;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    return DekapSurfaceCard(
      elevated: widget.elevated,
      padding: const EdgeInsets.symmetric(
          horizontal: DekapSpace.s1, vertical: DekapSpace.s4),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                  tooltip: 'Bulan sebelumnya',
                  onPressed: () => _move(-1),
                  icon: const Icon(Icons.chevron_left_rounded)),
              Expanded(
                child: Text(formatBulan(_month),
                    textAlign: TextAlign.center,
                    style: DekapType.title.copyWith(color: c.foreground)),
              ),
              IconButton(
                  tooltip: 'Bulan berikutnya',
                  onPressed: () => _move(1),
                  icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
          const SizedBox(height: DekapSpace.s2),
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Row(
              children: [
                for (final name in hariPendek)
                  Expanded(
                    child: Text(name,
                        textAlign: TextAlign.center,
                        style: DekapType.caption
                            .copyWith(color: c.foregroundSubtle)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: DekapSpace.s1),
          for (var week = 0; week * 7 < leading + days; week++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(child: _cell(week * 7 + i - leading + 1, days)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(int day, int days) {
    if (day < 1 || day > days) return const SizedBox.shrink();
    final date = DateTime(_month.year, _month.month, day);
    final today = widget.forecast.today;
    return _DayCell(
      date: date,
      mark: widget.forecast.markOf(date),
      isToday: date == today,
      selected: date == widget.selected,
      onTap: date.isAfter(today) && !widget.futureEnabled
          ? null
          : () => widget.onDayTap(date),
    );
  }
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

BoxDecoration _markDecoration(BuildContext context, DayMark mark) {
  final d = context.dekapDecor;
  final c = context.dekapColors;
  final fertile = Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(d.butter.background, d.butter.accent, 0.3)!
      : d.butter.background;
  return switch (mark) {
    DayMark.none => const BoxDecoration(shape: BoxShape.circle),
    DayMark.period => BoxDecoration(shape: BoxShape.circle, color: c.accent),
    DayMark.predictedPeriod => BoxDecoration(
        shape: BoxShape.circle,
        border:
            Border.all(color: d.coral.accent, width: DekapBorderWidth.thick)),
    DayMark.fertile => BoxDecoration(shape: BoxShape.circle, color: fertile),
    DayMark.ovulation => BoxDecoration(
        shape: BoxShape.circle,
        color: fertile,
        border:
            Border.all(color: d.butter.accent, width: DekapBorderWidth.thick)),
  };
}

class _DayCell extends StatelessWidget {
  const _DayCell(
      {required this.date,
      required this.mark,
      required this.isToday,
      required this.selected,
      required this.onTap});

  final DateTime date;
  final DayMark mark;
  final bool isToday;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final d = context.dekapDecor;
    final color = switch (mark) {
      DayMark.period => c.onAccent,
      DayMark.fertile || DayMark.ovulation => d.butter.foreground,
      _ => isToday ? c.primary : c.foreground,
    };
    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected,
      label: [
        formatTanggal(date),
        if (isToday) 'hari ini',
        if (mark.label case final label?) label,
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: FocusRing(
          circle: true,
          child: InkResponse(
            onTap: onTap,
            radius: DekapSize.controlSm / 2,
            child: SizedBox(
              height: DekapSize.touchMin,
              child: Center(
                child: Container(
                  width: DekapSize.controlSm,
                  height: DekapSize.controlSm,
                  alignment: Alignment.center,
                  decoration: selected
                      ? _markDecoration(context, mark).copyWith(
                          border: Border.all(
                              color: c.foreground,
                              width: DekapBorderWidth.thick))
                      : _markDecoration(context, mark),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${date.day}',
                      style: (isToday ? DekapType.bodyStrong : DekapType.bodySm)
                          .copyWith(
                        color: color,
                        decoration: isToday ? TextDecoration.underline : null,
                        decorationColor: color,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )),
    );
  }
}

class CycleLegend extends StatelessWidget {
  const CycleLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Wrap(
      spacing: DekapSpace.s4,
      runSpacing: DekapSpace.s2,
      children: [
        for (final mark in DayMark.values)
          if (mark.label case final label?)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: DekapSize.iconXs,
                    height: DekapSize.iconXs,
                    decoration: _markDecoration(context, mark)),
                const SizedBox(width: DekapSpace.s2),
                Flexible(
                  child: Text(label,
                      style:
                          DekapType.caption.copyWith(color: c.foregroundMuted)),
                ),
              ],
            ),
      ],
    );
  }
}
