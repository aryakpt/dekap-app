import 'package:dekap/app/routes.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/cycle/presentation/pages/cycle_page.dart';
import 'package:dekap/features/cycle/presentation/pages/period_form_page.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/cycle/presentation/widgets/cycle_calendar.dart';
import 'package:dekap/core/widgets/info_row.dart';
import 'package:dekap/features/cycle/presentation/widgets/format_range.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

Future<DateTime?> showCycleCalendar(BuildContext context,
        {required DateTime selected}) =>
    showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _CycleCalendarSheet(initial: selected),
    );

class _CycleCalendarSheet extends ConsumerStatefulWidget {
  const _CycleCalendarSheet({required this.initial});

  final DateTime initial;

  @override
  ConsumerState<_CycleCalendarSheet> createState() =>
      _CycleCalendarSheetState();
}

class _CycleCalendarSheetState extends ConsumerState<_CycleCalendarSheet> {
  late DateTime _selected = widget.initial;

  void _log(CycleForecast forecast) {
    final router = GoRouter.of(context);
    final args =
        PeriodFormArgs(period: forecast.loggedOn(_selected), start: _selected);
    Navigator.pop(context);
    router.push(Routes.periodForm, extra: args);
  }

  @override
  Widget build(BuildContext context) {
    final forecast = ref.watch(cycleForecastProvider);
    if (forecast == null) return const SizedBox.shrink();
    const gap = SizedBox(height: DekapSpace.s4);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(DekapSpace.s5, 0, DekapSpace.s5,
          DekapSpace.s5 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CycleCalendar(
            forecast: forecast,
            selected: _selected,
            futureEnabled: true,
            elevated: false,
            onDayTap: (day) => setState(() => _selected = day),
          ),
          const SizedBox(height: DekapSpace.s3),
          const CycleLegend(),
          gap,
          _DayDetail(forecast: forecast, day: _selected),
          gap,
          FilledButton(
            onPressed: () => Navigator.pop(context, _selected),
            child: const Text('Tampilkan di Beranda'),
          ),
          if (!_selected.isAfter(forecast.today)) ...[
            const SizedBox(height: DekapSpace.s2),
            TextButton(
              onPressed: () => _log(forecast),
              child: Text(forecast.loggedOn(_selected) == null
                  ? 'Catat haid di tanggal ini'
                  : 'Ubah catatan haid'),
            ),
          ],
          gap,
          const DisclaimerBanner(text: CyclePage.disclaimer),
        ],
      ),
    );
  }
}

class _DayDetail extends StatelessWidget {
  const _DayDetail({required this.forecast, required this.day});

  final CycleForecast forecast;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final cycle = forecast.dayOf(day);
    final overdue = cycle?.overdueDays ?? 0;
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatTanggalLengkap(day),
              style: DekapType.title.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s1),
          Text(_headline(cycle, overdue),
              style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
          if (cycle != null) ...[
            const SizedBox(height: DekapSpace.s3),
            if (!cycle.projected && forecast.isPeriodEndEstimated(cycle)) ...[
              InfoRow('Haid mulai', formatTanggalPendek(cycle.cycleStart)),
              InfoRow('Perkiraan haid selesai',
                  formatTanggalPendek(forecast.periodOf(cycle).end)),
            ] else
              InfoRow(cycle.projected ? 'Perkiraan haid' : 'Haid',
                  formatRentang(forecast.periodOf(cycle))),
            if (cycle.fertile case final fertile?)
              InfoRow('Masa subur', formatRentang(fertile)),
            if (cycle.ovulation case final ovulation?)
              InfoRow('Ovulasi', formatTanggalPendek(ovulation)),
            if (overdue == 0)
              InfoRow('Haid berikutnya', formatRentang(cycle.nextPeriod)),
          ],
        ],
      ),
    );
  }

  String _headline(CycleDay? cycle, int overdue) {
    if (cycle == null) {
      return day.isBefore(forecast.periods.first.start)
          ? 'Sebelum haid pertama yang kamu catat.'
          : 'Belum bisa diperkirakan. Catat haid terbaru untuk melihat perkiraan.';
    }
    final mark = forecast.markOf(day).label;
    return [
      'Hari ke-${cycle.day} siklus',
      if (overdue > 0)
        'haid terlambat $overdue hari'
      else if (mark != null)
        mark,
    ].join(' · ');
  }
}
