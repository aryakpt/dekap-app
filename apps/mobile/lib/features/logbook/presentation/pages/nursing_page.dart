import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/baby_picker.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_history.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NursingPage extends ConsumerWidget {
  const NursingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(timersProvider)[LogKind.nursing] as NursingTimer?;
    final nursing =
        ref.watch(kindLogsProvider(LogKind.nursing)).cast<Nursing>();
    final bottles =
        ref.watch(kindLogsProvider(LogKind.bottle)).cast<BottleFeed>();
    final targets = ref.watch(babyTargetsProvider);
    final milkTarget =
        targets.dailyMilk(weightGram: ref.watch(latestWeightProvider));
    final latest = nursing.firstOrNull;
    final ended = !ref.watch(visibleKindsProvider).contains(LogKind.nursing);
    final kind = ended ? LogKind.bottle : LogKind.nursing;
    const gap = SizedBox(height: DekapSpace.s4);

    return LogScaffold(
      title: kind.label,
      kind: kind,
      children: [
        const BabyFilter(),
        ClockBuilder(
          interval: Duration(seconds: timer == null ? 30 : 1),
          builder: (context, now) {
            final drunk = bottleMlOn(now, bottles);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!ended) ...[
                  _TimerCard(timer: timer, latest: latest, now: now),
                  gap,
                ],
                LogSummaryCard(
                  title: 'Minum dari botol hari ini',
                  value: milkTarget == null
                      ? '$drunk ml'
                      : '$drunk dari $milkTarget ml',
                  progress: milkTarget == null ? null : drunk / milkTarget,
                  detail: milkTarget == null
                      ? targets.milkMlPerKg != null
                          ? 'Catat berat bayi supaya target bisa dihitung.'
                          : 'Isi target kalau dokter memberi target minum.'
                      : drunk >= milkTarget
                          ? 'Target hari ini tercapai.'
                          : 'Sisa ${milkTarget - drunk} ml dari target hari ini.',
                  action: TextButton(
                      style: DekapButtonStyles.inline,
                      onPressed: () => context.push(Routes.careTargets),
                      child: const Text('Atur target')),
                ),
              ],
            );
          },
        ),
        gap,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!ended) ...[
                Expanded(
                  child: OutlinedButton(
                      onPressed: () =>
                          context.push(Routes.logForm(LogKind.nursing.name)),
                      child: const Text('Isi manual',
                          textAlign: TextAlign.center)),
                ),
                const SizedBox(width: DekapSpace.s3),
              ],
              Expanded(
                child: OutlinedButton(
                    onPressed: () =>
                        context.push(Routes.logForm(LogKind.bottle.name)),
                    child:
                        const Text('Catat botol', textAlign: TextAlign.center)),
              ),
            ],
          ),
        ),
        LogHistory(
            entries: [...nursing, ...bottles]
              ..sort((a, b) => b.at.compareTo(a.at))),
      ],
    );
  }
}

class _TimerCard extends ConsumerWidget {
  const _TimerCard(
      {required this.timer, required this.latest, required this.now});

  final NursingTimer? timer;
  final Nursing? latest;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final timer = this.timer;
    final notifier = ref.read(timersProvider.notifier);
    DateTime clock() => ref.read(clockProvider)();

    Future<void> choose(BreastSide side) async {
      if (timer != null) {
        await trySave(context, () => notifier.put(timer.resume(clock(), side)));
        return;
      }
      final babies = await pickBabies(context, ref);
      if (babies == null || !context.mounted) return;
      await trySave(context,
          () => notifier.put(NursingTimer.start(clock(), babies, side)));
    }

    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (timer == null)
            Text(
              latest == null
                  ? 'Pilih sisi untuk mulai.'
                  : 'Terakhir ${formatLalu(latest!.at, now)}, sisi '
                      '${latest!.lastSide.label.toLowerCase()}. '
                      'Coba mulai dari ${latest!.lastSide.other.label.toLowerCase()}.',
              style: DekapType.body.copyWith(color: c.foregroundMuted),
            )
          else
            Column(
              children: [
                Text(timer.isPaused ? 'Dijeda' : 'Sisi ${timer.side.label}',
                    style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
                Text(formatStopwatch(timer.total(now)),
                    style: DekapType.metricXl.copyWith(color: c.foreground)),
              ],
            ),
          const SizedBox(height: DekapSpace.s4),
          Row(
            children: [
              for (final side in BreastSide.values) ...[
                if (side == BreastSide.right)
                  const SizedBox(width: DekapSpace.s3),
                Expanded(
                  child: _SideButton(
                    side: side,
                    time: timer?.elapsed(side, now),
                    active:
                        timer != null && !timer.isPaused && timer.side == side,
                    onTap: () => choose(side),
                  ),
                ),
              ],
            ],
          ),
          if (timer != null) ...[
            const SizedBox(height: DekapSpace.s4),
            OutlinedButton(
              onPressed: () => trySave(
                  context,
                  () => notifier.put(timer.isPaused
                      ? timer.resume(clock())
                      : timer.pause(clock()))),
              child: Text(timer.isPaused ? 'Lanjutkan' : 'Jeda'),
            ),
            const SizedBox(height: DekapSpace.s2),
            FilledButton(
              onPressed: () => trySave(
                  context,
                  () =>
                      notifier.finish(LogKind.nursing, timer.finish(clock()))),
              child: const Text('Selesai'),
            ),
            TextButton(
              onPressed: () async {
                final ok = await confirmAction(context,
                    title: 'Batalkan sesi ini?',
                    body: 'Waktu yang sudah berjalan tidak disimpan.',
                    confirm: 'Batalkan sesi',
                    cancel: 'Lanjutkan sesi',
                    destructive: true);
                if (ok && context.mounted) {
                  await trySave(
                      context, () => notifier.cancel(LogKind.nursing));
                }
              },
              child: const Text('Batalkan sesi'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton(
      {required this.side,
      required this.time,
      required this.active,
      required this.onTap});

  final BreastSide side;
  final Duration? time;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final color = active ? c.onPrimary : c.onPrimarySubtle;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        key: Key('side-${side.name}'),
        color: active ? c.primary : c.primarySubtle,
        borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.xl)),
        clipBehavior: Clip.antiAlias,
        child: FocusRing(
            radius: DekapRadius.xl,
            child: InkWell(
              onTap: active ? null : onTap,
              child: Padding(
                padding: const EdgeInsets.all(DekapSpace.s4),
                child: Column(
                  children: [
                    Text(side.label,
                        style: DekapType.title.copyWith(color: color)),
                    Text(time == null ? 'Mulai' : formatStopwatch(time!),
                        style: DekapType.bodySm.copyWith(color: color)),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}
