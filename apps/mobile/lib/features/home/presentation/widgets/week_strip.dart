import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.selected,
    required this.today,
    required this.onSelected,
    this.highlight,
  });

  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;
  final Color? Function(DateTime day)? highlight;

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(
        selected.year, selected.month, selected.day - (selected.weekday - 1));
    return MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: _DayCell(
                  day: DateTime(monday.year, monday.month, monday.day + i),
                  selected: i == selected.weekday - 1,
                  today: today,
                  onSelected: onSelected,
                  dot: highlight?.call(
                      DateTime(monday.year, monday.month, monday.day + i)),
                ),
              ),
          ],
        ));
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.today,
    required this.onSelected,
    required this.dot,
  });

  final DateTime day;
  final bool selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelected;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final isToday = day == today;
    return Semantics(
      button: true,
      selected: selected,
      label: isToday
          ? '${formatHariTanggal(day)}, hari ini'
          : formatHariTanggal(day),
      excludeSemantics: true,
      onTap: () => onSelected(day),
      child: FocusRing(
          child: InkWell(
        onTap: () => onSelected(day),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DekapSpace.s1),
          child: Column(
            children: [
              Text(
                hariPendek[day.weekday - 1],
                maxLines: 1,
                style: DekapType.caption
                    .copyWith(color: isToday ? c.primary : c.foregroundSubtle),
              ),
              const SizedBox(height: DekapSpace.s1),
              AnimatedContainer(
                duration: DekapMotion.duration(context, DekapDuration.fast),
                curve: DekapEasing.standard,
                width: DekapSize.controlSm,
                height: DekapSize.controlSm,
                padding: const EdgeInsets.all(DekapSpace.s1),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? c.accent : c.accent.withValues(alpha: 0),
                  border: Border.all(
                      color: selected
                          ? c.accent
                          : (isToday ? c.primary : c.border),
                      width: DekapBorderWidth.thick),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${day.day}',
                    style: DekapType.bodyStrong.copyWith(
                        color: selected
                            ? c.onAccent
                            : (isToday ? c.primary : c.foreground)),
                  ),
                ),
              ),
              const SizedBox(height: DekapSpace.s1),
              Container(
                width: DekapSpace.s1 + DekapSpace.half,
                height: DekapSpace.s1 + DekapSpace.half,
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: dot ?? Colors.transparent),
              ),
            ],
          ),
        ),
      )),
    );
  }
}
