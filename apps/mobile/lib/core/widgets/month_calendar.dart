import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class CalendarDayStyle {
  const CalendarDayStyle(
      {this.decoration = plain, this.foreground, this.label, this.dot = false});

  static const plain = BoxDecoration(shape: BoxShape.circle);

  final BoxDecoration decoration;
  final Color? foreground;
  final String? label;
  final bool dot;
}

class MonthCalendar extends StatefulWidget {
  const MonthCalendar(
      {super.key,
      required this.today,
      required this.styleOf,
      required this.onDayTap,
      this.selected,
      this.futureEnabled = false,
      this.elevated = true});

  final DateTime today;
  final CalendarDayStyle Function(DateTime day) styleOf;
  final ValueChanged<DateTime> onDayTap;
  final DateTime? selected;
  final bool futureEnabled;
  final bool elevated;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = _monthOf(widget.selected ?? widget.today);

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  @override
  void didUpdateWidget(MonthCalendar old) {
    super.didUpdateWidget(old);
    final selected = widget.selected;
    if (selected != null && selected != old.selected) {
      _month = _monthOf(selected);
    }
  }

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
    return _DayCell(
      date: date,
      style: widget.styleOf(date),
      isToday: date == widget.today,
      selected: date == widget.selected,
      onTap: date.isAfter(widget.today) && !widget.futureEnabled
          ? null
          : () => widget.onDayTap(date),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell(
      {required this.date,
      required this.style,
      required this.isToday,
      required this.selected,
      required this.onTap});

  final DateTime date;
  final CalendarDayStyle style;
  final bool isToday;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final color = style.foreground ?? (isToday ? c.primary : c.foreground);
    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected,
      label: [
        formatTanggal(date),
        if (isToday) 'hari ini',
        if (style.label case final label?) label,
        if (style.dot) 'ada catatan',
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
                  decoration: selected
                      ? style.decoration.copyWith(
                          border: Border.all(
                              color: c.foreground,
                              width: DekapBorderWidth.thick))
                      : style.decoration,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${date.day}',
                          style: (isToday
                                  ? DekapType.bodyStrong
                                  : DekapType.bodySm)
                              .copyWith(
                            color: color,
                            decoration:
                                isToday ? TextDecoration.underline : null,
                            decorationColor: color,
                          ),
                        ),
                      ),
                      if (style.dot)
                        Positioned(
                            bottom: DekapSpace.s1,
                            child: CalendarDot(color: color)),
                    ],
                  ),
                ),
              ),
            ),
          )),
    );
  }
}

class CalendarDot extends StatelessWidget {
  const CalendarDot({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: DekapSpace.s1,
        height: DekapSpace.s1,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key, required this.items});

  final List<(CalendarDayStyle, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Wrap(
      spacing: DekapSpace.s4,
      runSpacing: DekapSpace.s2,
      children: [
        for (final (style, label) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: DekapSize.iconXs,
                height: DekapSize.iconXs,
                alignment: Alignment.center,
                decoration: style.decoration,
                child: style.dot ? CalendarDot(color: c.foreground) : null,
              ),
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
