import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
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

class KmcPage extends ConsumerWidget {
  const KmcPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(timersProvider)[LogKind.kmc] as KmcTimer?;
    final sessions =
        ref.watch(kindLogsProvider(LogKind.kmc)).cast<KmcSession>();
    final target = ref.watch(babyTargetsProvider).kmc;
    final notifier = ref.read(timersProvider.notifier);
    final baby = ref.watch(selectedBabyProvider);
    final c = context.dekapColors;
    const gap = SizedBox(height: DekapSpace.s4);

    Future<void> toggle() async {
      if (timer != null) {
        await trySave(
            context,
            () => notifier.finish(
                LogKind.kmc, timer.finish(ref.read(clockProvider)())));
        return;
      }
      final babies = await pickBabies(context, ref);
      if (babies == null || !context.mounted) return;
      await trySave(
          context,
          () => notifier.put(
              KmcTimer(startedAt: ref.read(clockProvider)(), babies: babies)));
    }

    return LogScaffold(
      title: 'Metode kanguru',
      kind: LogKind.kmc,
      primaryLabel: timer == null ? 'Mulai mendekap' : 'Selesai mendekap',
      onPrimary: toggle,
      children: [
        const BabyFilter(),
        ClockBuilder(
          interval: Duration(seconds: timer == null ? 30 : 1),
          builder: (context, now) {
            final running = timer != null && timer.babies.contains(baby)
                ? timer.finish(now).where((s) => s.baby == baby)
                : const <KmcSession>[];
            final today = kmcOn(now, [...sessions, ...running]);
            final left = target == null ? Duration.zero : target - today;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (timer != null) ...[
                  DekapSurfaceCard(
                    child: Column(
                      children: [
                        Text('Sedang mendekap',
                            style: DekapType.bodySm
                                .copyWith(color: c.foregroundMuted)),
                        Text(formatStopwatch(now.difference(timer.startedAt)),
                            style: DekapType.metricXl
                                .copyWith(color: c.foreground)),
                      ],
                    ),
                  ),
                  gap,
                ],
                LogSummaryCard(
                  title: 'Hari ini',
                  value: today == Duration.zero
                      ? 'Belum ada'
                      : formatDurasi(today),
                  progress: target == null
                      ? null
                      : today.inSeconds / target.inSeconds,
                  detail: target == null
                      ? 'Isi target harian sesuai anjuran dokter.'
                      : left > Duration.zero
                          ? '${percentOf(today.inSeconds, target.inSeconds)}% '
                              'dari ${formatDurasi(target)}, '
                              'sisa ${formatDurasi(left)}.'
                          : 'Target ${formatDurasi(target)} tercapai.',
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
        OutlinedButton(
            onPressed: () => context.push(Routes.logForm(LogKind.kmc.name)),
            child: const Text('Isi manual')),
        gap,
        const DisclaimerBanner(
            text: 'Metode kanguru (KMC atau PMK) berarti mendekap bayi dengan '
                'kontak kulit ke kulit di dada. Lama dan caranya mengikuti '
                'anjuran dokter atau bidan yang merawat bayimu.'),
        LogHistory(entries: sessions),
      ],
    );
  }
}
