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
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
                DekapSpace.s5,
                DekapSpace.s4,
                DekapSpace.s5,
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
                  onDayTap: (day) {
                    final logged = forecast.periods
                        .where((p) =>
                            p.start == day ||
                            (p.end != null &&
                                !day.isBefore(p.start) &&
                                !day.isAfter(p.end!)))
                        .firstOrNull;
                    openForm(PeriodFormArgs(period: logged, start: day));
                  },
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

String formatRentang(DateRange range) => range.start == range.end
    ? formatTanggalPendek(range.start)
    : '${formatTanggalPendek(range.start)} – ${formatTanggalPendek(range.end)}';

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
            _Row('Haid berikutnya', formatRentang(now.nextPeriod)),
            if (upcoming?.fertile case final fertile?)
              _Row('Masa subur', formatRentang(fertile)),
            if (upcoming?.ovulation case final ovulation?)
              _Row('Ovulasi', formatTanggalPendek(ovulation)),
          ],
          if (forecast.needsMoreCycles) ...[
            const SizedBox(height: DekapSpace.s3),
            Text('Akurasi meningkat setelah 3 siklus tercatat.',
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

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DekapSpace.s1),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: DekapType.bodySm.copyWith(color: c.foregroundMuted))),
          const SizedBox(width: DekapSpace.s3),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: DekapType.label.copyWith(color: c.foreground)),
          ),
        ],
      ),
    );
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
            ListTile(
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
            ),
        ],
      ),
    );
  }
}
