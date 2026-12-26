import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/cycle/presentation/pages/period_form_page.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/cycle/presentation/widgets/cycle_calendar.dart';
import 'package:dekap/features/cycle/presentation/widgets/cycle_info_row.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_hub.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CyclePage extends ConsumerWidget {
  const CyclePage({super.key});

  static const disclaimer =
      'Perkiraan, bukan diagnosis, dan bukan alat kontrasepsi. '
      'Diskusikan dengan tenaga kesehatan.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecast = ref.watch(cycleForecastProvider);
    if (forecast == null) return const Scaffold();
    final c = context.dekapColors;
    const gap = SizedBox(height: DekapSpace.s4);

    void openForm([PeriodFormArgs args = const PeriodFormArgs()]) =>
        context.push(Routes.periodForm, extra: args);

    return Scaffold(
      body: DekapBackdrop(
        intensity: 0.6,
        calm: true,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
                DekapLayout.gutter(context),
                DekapSpace.s4,
                DekapLayout.gutter(context),
                DekapSpace.s10 + MediaQuery.paddingOf(context).bottom),
            children: [
              Text('Catat', style: DekapType.h1.copyWith(color: c.foreground)),
              gap,
              FadeSlideIn(child: _SummaryCard(forecast: forecast)),
              gap,
              FilledButton.icon(
                onPressed: openForm,
                icon: const Icon(DekapIcons.plusBold, size: DekapSize.iconSm),
                label: const Text('Catat haid'),
              ),
              gap,
              FadeSlideIn(
                order: 1,
                child: CycleCalendar(
                  forecast: forecast,
                  onDayTap: (day) => openForm(PeriodFormArgs(
                      period: forecast.loggedOn(day), start: day)),
                ),
              ),
              const SizedBox(height: DekapSpace.s3),
              const CycleLegend(),
              if (forecast.shouldConsult) ...[
                gap,
                const DisclaimerBanner(
                    text:
                        'Panjang siklusmu berubah-ubah selama 3 bulan atau lebih. '
                        'Sebaiknya konsultasikan dengan bidan atau dokter.'),
              ],
              gap,
              const DisclaimerBanner(text: disclaimer),
              const SizedBox(height: DekapSpace.s8),
              Text('Catatan lain',
                  style: DekapType.h3.copyWith(color: c.foreground)),
              const SizedBox(height: DekapSpace.s3),
              const LogHub(phase: Phase.promil),
              const SizedBox(height: DekapSpace.s8),
              Text('Riwayat haid',
                  style: DekapType.h3.copyWith(color: c.foreground)),
              const SizedBox(height: DekapSpace.s3),
              _History(
                  periods: forecast.periods,
                  onTap: (p) => openForm(PeriodFormArgs(period: p))),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.forecast});

  final CycleForecast forecast;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final now = forecast.current;
    final upcoming = forecast.upcoming;
    final overdue = now?.overdueDays ?? 0;
    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(now == null ? 'Belum bisa diperkirakan' : 'Hari ke-${now.day}',
              style: DekapType.h2.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s1),
          Text(
            now == null
                ? 'Haid terakhir yang tercatat sudah lama. Catat haid terbaru untuk melihat perkiraan.'
                : overdue > 0
                    ? 'Haid terlambat $overdue hari dari perkiraan. Kalau belum mulai, kamu bisa mencoba test pack.'
                    : _cycleNote,
            style: DekapType.bodySm.copyWith(color: c.foregroundMuted),
          ),
          if (now != null && overdue == 0) ...[
            const SizedBox(height: DekapSpace.s4),
            CycleInfoRow('Haid berikutnya', formatRentang(now.nextPeriod)),
            if (upcoming?.fertile case final fertile?)
              CycleInfoRow('Masa subur', formatRentang(fertile)),
            if (upcoming?.ovulation case final ovulation?)
              CycleInfoRow('Ovulasi', formatTanggalPendek(ovulation)),
          ],
          if (forecast.needsMoreCycles) ...[
            const SizedBox(height: DekapSpace.s3),
            Text(
                'Perkiraan mengikuti siklusmu setelah beberapa siklus tercatat.',
                style: DekapType.caption.copyWith(color: c.foregroundSubtle)),
          ],
        ],
      ),
    );
  }

  String get _cycleNote {
    if (forecast.isIrregular) {
      return 'Siklusmu bervariasi, jadi perkiraan ditampilkan sebagai rentang.';
    }
    return forecast.usesFallback
        ? 'Perkiraan memakai siklus ${forecast.averageLength} hari dari profilmu.'
        : 'Perkiraan dari rata-rata ${forecast.averageLength} hari '
            '(${forecast.lengths.length} siklus terakhir).';
  }
}

class _History extends StatelessWidget {
  const _History({required this.periods, required this.onTap});

  final List<Period> periods;
  final ValueChanged<Period> onTap;

  @override
  Widget build(BuildContext context) {
    return DekapSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: DekapSpace.s2),
      child: Column(
        children: [
          for (var i = periods.length - 1; i >= 0; i--)
            FocusRing(
                child: ListTile(
              onTap: () => onTap(periods[i]),
              title: Text(formatTanggal(periods[i].start)),
              subtitle: Text([
                switch (periods[i].durationDays) {
                  null => 'Tanggal selesai belum diisi',
                  final n => 'Haid $n hari',
                },
                if (i < periods.length - 1)
                  'siklus ${daysBetween(periods[i].start, periods[i + 1].start)} hari',
              ].join(' · ')),
              trailing: const Icon(DekapIcons.caretRight),
            )),
        ],
      ),
    );
  }
}
