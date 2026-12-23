import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:flutter/material.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.today, this.highlight});

  final DateTime today;
  final Color? Function(DateTime day)? highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final monday =
        DateTime(today.year, today.month, today.day - (today.weekday - 1));
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(builder: (context) {
              final day = DateTime(monday.year, monday.month, monday.day + i);
              final isToday = day == today;
              final dot = highlight?.call(day);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: DekapSpace.half),
                padding: const EdgeInsets.symmetric(vertical: DekapSpace.s2),
                decoration: BoxDecoration(
                  color: isToday ? c.primary : Colors.transparent,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(DekapRadius.pill)),
                ),
                child: Column(
                  children: [
                    Text(
                      hariPendek[i],
                      style: DekapType.caption.copyWith(
                          color: isToday ? c.onPrimary : c.foregroundSubtle),
                    ),
                    const SizedBox(height: DekapSpace.s1),
                    Text(
                      '${day.day}',
                      style: DekapType.bodyStrong.copyWith(
                          color: isToday ? c.onPrimary : c.foreground),
                    ),
                    const SizedBox(height: DekapSpace.s1),
                    Container(
                      width: DekapSpace.s1 + DekapSpace.half,
                      height: DekapSpace.s1 + DekapSpace.half,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dot == null
                            ? Colors.transparent
                            : (isToday ? c.onPrimary : dot),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
      ],
    );
  }
}
