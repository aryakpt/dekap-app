import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/domain/usecases/contraction_pattern.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_history.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ContractionPage extends ConsumerWidget {
  const ContractionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer =
        ref.watch(timersProvider)[LogKind.contraction] as ContractionTimer?;
    final entries =
        ref.watch(kindLogsProvider(LogKind.contraction)).cast<Contraction>();
    final preterm = isPretermPregnancy(ref.watch(gestationalWeeksProvider));
    final notifier = ref.read(timersProvider.notifier);
    final c = context.dekapColors;
    const gap = SizedBox(height: DekapSpace.s4);

    Future<void> toggle() {
      final now = ref.read(clockProvider)();
      return trySave(
          context,
          () => timer == null
              ? notifier.put(ContractionTimer(startedAt: now))
              : notifier.finish(LogKind.contraction, [timer.finish(now)]));
    }

    return LogScaffold(
      title: 'Kontraksi',
      kind: LogKind.contraction,
      primaryLabel: timer == null ? 'Kontraksi mulai' : 'Kontraksi selesai',
      onPrimary: toggle,
      children: [
        if (preterm) ...[
          const CareAlert(
              'Kehamilanmu belum 37 minggu. Kontraksi yang berulang bisa '
              'menjadi tanda persalinan dini. Segera hubungi bidan, dokter, '
              'atau rumah sakit, jangan menunggu polanya teratur.',
              emergency: true),
          gap,
        ],
        ClockBuilder(
          interval: Duration(seconds: timer == null ? 30 : 1),
          builder: (context, now) {
            final pattern = ContractionPattern.from(entries, now: now);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (timer != null) ...[
                  DekapSurfaceCard(
                    child: Column(
                      children: [
                        Text('Sedang berlangsung',
                            style: DekapType.bodySm
                                .copyWith(color: c.foregroundMuted)),
                        Text(formatStopwatch(now.difference(timer.startedAt)),
                            style: DekapType.metricXl
                                .copyWith(color: c.foreground)),
                        TextButton(
                          onPressed: () => trySave(context,
                              () => notifier.cancel(LogKind.contraction)),
                          child: const Text('Batalkan, salah tekan'),
                        ),
                      ],
                    ),
                  ),
                  gap,
                ],
                if (pattern.shouldGoToFacility && !preterm) ...[
                  const CareAlert(
                      'Kontraksi sudah teratur: jaraknya 5 menit atau kurang, '
                      'lamanya 1 menit atau lebih, selama sekitar 1 jam. '
                      'Saatnya ke rumah sakit atau bidan.',
                      emergency: true),
                  gap,
                ],
                LogSummaryCard(
                  title: '1 jam terakhir',
                  value: '${pattern.count} kontraksi',
                  detail: pattern.count == 0
                      ? 'Tekan tombol di bawah saat kontraksi mulai dan selesai.'
                      : [
                          'Rata-rata lama ${formatDurasi(pattern.averageDuration!)}',
                          if (pattern.averageInterval != null)
                            'jarak antar mulai '
                                '${formatDurasi(pattern.averageInterval!)}',
                        ].join(', '),
                ),
              ],
            );
          },
        ),
        gap,
        const DisclaimerBanner(
            text: 'Kalau ketuban pecah, ada perdarahan, atau gerakan janin '
                'berkurang, segera ke rumah sakit tanpa menunggu kontraksi '
                'teratur.'),
        LogHistory(entries: entries),
      ],
    );
  }
}
