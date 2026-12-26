import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_history.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SupplementPage extends ConsumerWidget {
  const SupplementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final intakes = ref
        .watch(kindLogsProvider(LogKind.supplement))
        .cast<SupplementIntake>();
    return LogScaffold(
      title: 'Vitamin & suplemen',
      kind: LogKind.supplement,
      children: [
        ClockBuilder(
          builder: (context, now) => Column(
            children: [
              for (final type in SupplementType.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: DekapSpace.s3),
                  child: _TypeCard(type: type, now: now, intakes: [
                    for (final i in intakes)
                      if (i.type == type) i
                  ]),
                ),
            ],
          ),
        ),
        const DisclaimerBanner(
            text: 'Jenis dan dosis mengikuti anjuran bidan atau dokter.'),
        LogHistory(entries: intakes),
      ],
    );
  }
}

class _TypeCard extends ConsumerWidget {
  const _TypeCard(
      {required this.type, required this.now, required this.intakes});

  final SupplementType type;
  final DateTime now;
  final List<SupplementIntake> intakes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final week = [for (var i = 6; i >= 0; i--) addDays(now, -i)];
    bool taken(DateTime day) => intakes.any((i) => isSameDay(i.at, day));
    final today = intakes.where((i) => isSameDay(i.at, now)).toList();
    final streak = intakeStreak(intakes, now);
    final count = week.where(taken).length;

    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(type.label,
              style: DekapType.title.copyWith(color: c.foreground)),
          Text(
              streak > 1
                  ? '$streak hari berturut-turut'
                  : '$count dari 7 hari terakhir',
              style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
          const SizedBox(height: DekapSpace.s3),
          Semantics(
            label: '$count dari 7 hari terakhir sudah minum',
            excludeSemantics: true,
            child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Row(
                  children: [
                    for (final day in week)
                      Expanded(
                        child: Column(
                          children: [
                            Text(hariPendek[day.weekday - 1],
                                maxLines: 1,
                                style: DekapType.caption
                                    .copyWith(color: c.foregroundMuted)),
                            Icon(
                                taken(day)
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: taken(day) ? c.success : c.borderStrong),
                          ],
                        ),
                      ),
                  ],
                )),
          ),
          const SizedBox(height: DekapSpace.s3),
          if (today.isEmpty)
            FilledButton(
              key: Key('take-${type.name}'),
              onPressed: () => trySave(
                  context,
                  () => ref.read(logbookProvider.notifier).apply(save: [
                        SupplementIntake(
                            id: newLogId(LogKind.supplement),
                            at: ref.read(clockProvider)(),
                            type: type)
                      ])),
              child: const Text('Sudah minum'),
            )
          else
            Row(
              children: [
                Icon(Icons.check_circle_rounded,
                    size: DekapSize.iconSm, color: c.success),
                const SizedBox(width: DekapSpace.s2),
                Expanded(
                  child: Text('Sudah diminum hari ini',
                      style: DekapType.label.copyWith(color: c.foreground)),
                ),
                TextButton(
                  key: Key('undo-${type.name}'),
                  onPressed: () => trySave(
                      context,
                      () => ref
                          .read(logbookProvider.notifier)
                          .apply(delete: [for (final i in today) i.id])),
                  child: const Text('Batalkan'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
