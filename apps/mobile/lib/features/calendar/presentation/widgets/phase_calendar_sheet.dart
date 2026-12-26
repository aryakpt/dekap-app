import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/info_row.dart';
import 'package:dekap/core/widgets/month_calendar.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/calendar/domain/entities/calendar_mark.dart';
import 'package:dekap/features/calendar/domain/usecases/calendar_marks.dart';
import 'package:dekap/features/calendar/domain/usecases/day_logs.dart';
import 'package:dekap/features/calendar/presentation/providers/calendar_providers.dart';
import 'package:dekap/features/calendar/presentation/widgets/calendar_mark_style.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<DateTime?> showPhaseCalendar(BuildContext context,
        {required DateTime selected}) =>
    showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _PhaseCalendarSheet(initial: selected),
    );

class _PhaseCalendarSheet extends ConsumerStatefulWidget {
  const _PhaseCalendarSheet({required this.initial});

  final DateTime initial;

  @override
  ConsumerState<_PhaseCalendarSheet> createState() =>
      _PhaseCalendarSheetState();
}

class _PhaseCalendarSheetState extends ConsumerState<_PhaseCalendarSheet> {
  late DateTime _selected = widget.initial;

  void _select(DateTime day) => setState(() => _selected = day);

  void _openLogs(LogGroup group) {
    final router = GoRouter.of(context);
    if (group.baby case final baby?) {
      ref.read(selectedBabyProvider.notifier).select(baby);
    }
    Navigator.pop(context);
    router.push(Routes.logKind(group.kind.name));
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(savedProfileProvider)?.data;
    if (data == null || data is PromilData || data is RecoveryData) {
      return const SizedBox.shrink();
    }
    final today = ref.watch(todayProvider);
    final logs = ref.watch(logsByDayProvider);
    const gap = SizedBox(height: DekapSpace.s4);

    CalendarMark markOf(DateTime day) => switch (data) {
          PregnancyData() => pregnancyMark(data, day),
          BabyData() => babyMark(data, day),
          _ => CalendarMark.none,
        };
    final marks = switch (data) {
      PregnancyData() => const [
          CalendarMark.trimester1,
          CalendarMark.trimester2,
          CalendarMark.trimester3,
          CalendarMark.dueDate,
        ],
      _ => [
          CalendarMark.birth,
          CalendarMark.monthAge,
          if (data is BabyData && data.isPremature) CalendarMark.correctedStart,
        ],
    };
    final (jumpLabel, jumpTo) = switch (data) {
      PregnancyData(:final dueDate) => ('Ke perkiraan lahir', dueDate),
      BabyData(:final birthDate) => ('Ke hari lahir', birthDate),
      _ => ('Ke hari ini', today),
    };

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(DekapSpace.s5, 0, DekapSpace.s5,
          DekapSpace.s5 + MediaQuery.paddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MonthCalendar(
            today: today,
            selected: _selected,
            futureEnabled: true,
            elevated: false,
            onDayTap: _select,
            styleOf: (day) => markStyle(context, markOf(day),
                dot: logs.containsKey(day), label: _markLabel(data, day)),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: DekapSpace.s2,
            children: [
              TextButton(
                  onPressed: _selected == today ? null : () => _select(today),
                  child: const Text('Ke hari ini')),
              TextButton(
                  onPressed: _selected == jumpTo ? null : () => _select(jumpTo),
                  child: Text(jumpLabel)),
            ],
          ),
          const SizedBox(height: DekapSpace.s2),
          CalendarLegend(items: [
            for (final mark in marks) (markStyle(context, mark), mark.label!),
            (const CalendarDayStyle(dot: true), 'Ada catatan'),
          ]),
          gap,
          _DayDetail(data: data, day: _selected),
          if (!_selected.isAfter(today)) ...[
            gap,
            _DayLogs(
                day: _selected,
                entries: logs[_selected] ?? const [],
                babies: data is BabyData ? data.babies : const [],
                onOpen: _openLogs),
          ],
          gap,
          FilledButton(
            onPressed: () => Navigator.pop(context, _selected),
            child: const Text('Tampilkan di Beranda'),
          ),
          gap,
          const DisclaimerBanner(),
        ],
      ),
    );
  }

  static String? _markLabel(PhaseData data, DateTime day) {
    if (data is! BabyData || babyMark(data, day) != CalendarMark.monthAge) {
      return null;
    }
    return 'Genap ${completedMonthOn(data.birthDate, day)} bulan';
  }
}

class _DayDetail extends StatelessWidget {
  const _DayDetail({required this.data, required this.day});

  final PhaseData data;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final (headline, rows) = switch (data) {
      PregnancyData() => _pregnancy(data as PregnancyData),
      BabyData() => _baby(data as BabyData),
      _ => ('', const <(String, String)>[]),
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatTanggalLengkap(day),
              style: DekapType.title.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s1),
          Text(headline,
              style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
          const SizedBox(height: DekapSpace.s3),
          for (final (label, value) in rows) InfoRow(label, value),
        ],
      ),
    );
  }

  (String, List<(String, String)>) _pregnancy(PregnancyData data) {
    final elapsed = daysBetween(data.lmp, day);
    final left = daysBetween(day, data.dueDate);
    final due = ('Perkiraan lahir', formatTanggal(data.dueDate));
    if (elapsed < 0) return ('Sebelum hari pertama haid terakhir.', [due]);
    if (elapsed > maxPregnancyDays) {
      return ('Sudah melewati perkiraan lahir.', [due]);
    }
    final age = gestationalAge(data.lmp, today: day);
    return (
      left == 0
          ? 'Hari perkiraan lahir'
          : 'Trimester ${trimesterOf(age.weeks)}',
      [
        ('Usia kehamilan', age.label),
        due,
        if (left > 0) ('Menuju perkiraan lahir', '$left hari'),
        if (left < 0) ('Lewat perkiraan lahir', '${-left} hari'),
      ]
    );
  }

  (String, List<(String, String)>) _baby(BabyData data) {
    final born = ('Tanggal lahir', formatTanggal(data.birthDate));
    if (day.isBefore(data.birthDate)) {
      return ('Si kecil belum lahir pada tanggal ini.', [born]);
    }
    final months = completedMonthOn(data.birthDate, day);
    final correctedFrom =
        usesCorrectedAge(data, day) ? correctedStartOf(data) : null;
    final started = correctedFrom != null && !day.isBefore(correctedFrom);
    return (
      [
        if (day == data.birthDate)
          'Hari lahir si kecil'
        else if (months != null)
          'Genap $months bulan'
        else
          'Hari ke-${daysBetween(data.birthDate, day)} sejak lahir',
        if (day == correctedFrom) 'usia koreksi mulai dihitung',
      ].join(' · '),
      [
        (
          'Usia sejak lahir',
          chronologicalAge(data.birthDate, today: day).label
        ),
        if (correctedFrom != null)
          (
            'Usia koreksi',
            started
                ? correctedAge(data.birthDate,
                        gestationalWeeksAtBirth: data.gestationalWeeks!,
                        gestationalDaysAtBirth: data.gestationalDays,
                        today: day)!
                    .label
                : 'Mulai ${formatTanggal(correctedFrom)}'
          ),
        born,
      ]
    );
  }
}

class _DayLogs extends StatelessWidget {
  const _DayLogs(
      {required this.day,
      required this.entries,
      required this.babies,
      required this.onOpen});

  final DateTime day;
  final List<LogEntry> entries;
  final List<Baby> babies;
  final ValueChanged<LogGroup> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final groups = groupLogs(entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Catatan di tanggal ini'),
        const SizedBox(height: DekapSpace.s2),
        if (groups.isEmpty)
          Text('Belum ada catatan.',
              style: DekapType.body.copyWith(color: c.foregroundMuted)),
        for (final MapEntry(key: group, value: logs) in groups.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: DekapSpace.s2),
            child: FocusRing(
              radius: DekapComponentSize.cardRadius,
              child: DekapSurfaceCard(
                elevated: false,
                padding: EdgeInsets.zero,
                child: ListTile(
                  onTap: () => onOpen(group),
                  leading: ArtBubble(logArt(group.kind),
                      color: logTint(context, group.kind).background),
                  title: Text([
                    group.kind.label,
                    if (babies.length > 1)
                      for (final b in babies)
                        if (b.number == group.baby) b.label,
                  ].join(' · ')),
                  subtitle: Text(summarizeLogs(day, logs)),
                  trailing: const Icon(DekapIcons.caretRight),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String summarizeLogs(DateTime day, List<LogEntry> logs) {
  final count = '${logs.length} kali';
  return switch (logs.first) {
    KmcSession() => formatDurasi(kmcOn(day, logs.cast<KmcSession>())),
    BottleFeed() => '$count · ${bottleMlOn(day, logs.cast<BottleFeed>())} ml',
    Pumping() =>
      '$count · ${logs.cast<Pumping>().fold(0, (sum, p) => sum + p.totalMl)} ml',
    MilkBag() => '${logs.length} kantong',
    SupplementIntake() =>
      {for (final s in logs.cast<SupplementIntake>()) s.type.label}.join(', '),
    GrowthMeasurement() => describeLog(logs.first),
    _ => count,
  };
}
