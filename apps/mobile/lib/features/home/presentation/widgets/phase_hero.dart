import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';

class PhaseHero extends StatelessWidget {
  const PhaseHero(
      {super.key,
      required this.profile,
      required this.forecast,
      required this.date,
      required this.today});

  final OnboardingProfile profile;
  final CycleForecast? forecast;
  final DateTime date;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return switch (profile.phase) {
      Phase.promil => _PromilHero(forecast: forecast!, date: date),
      Phase.hamil => _PregnancyHero(
          data: profile.pregnancy!, date: date, isToday: date == today),
      Phase.melahirkan => _BabyHero(data: profile.baby!, date: date),
    };
  }
}

class _HeroLayout extends StatelessWidget {
  const _HeroLayout({
    required this.progress,
    required this.tint,
    required this.overline,
    required this.metric,
    required this.caption,
    required this.chip,
    this.markers = const [],
  });

  const _HeroLayout.empty({
    required this.tint,
    required this.overline,
    required this.caption,
    required this.chip,
  })  : progress = 0,
        metric = '–',
        markers = const [];

  final double progress;
  final DekapTint tint;
  final String overline;
  final String metric;
  final String caption;
  final String chip;
  final List<RingMarker> markers;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Column(
      children: [
        ProgressRing(
          progress: progress,
          color: tint.accent,
          trackColor: c.surface,
          markers: markers,
          child: AnimatedSwitcher(
            duration: DekapMotion.duration(context, DekapDuration.base),
            child: FittedBox(
              key: ValueKey((metric, caption)),
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(overline,
                      style: DekapType.overline
                          .copyWith(color: c.foregroundSubtle)),
                  const SizedBox(height: DekapSpace.s1),
                  Text(metric,
                      textAlign: TextAlign.center,
                      style: DekapType.metricXl.copyWith(color: c.foreground)),
                  const SizedBox(height: DekapSpace.s1),
                  Text(caption,
                      textAlign: TextAlign.center,
                      style:
                          DekapType.bodySm.copyWith(color: c.foregroundMuted)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: DekapSpace.s5),
        AnimatedSwitcher(
          duration: DekapMotion.duration(context, DekapDuration.base),
          child: Container(
            key: ValueKey(chip),
            margin: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
            padding: const EdgeInsets.symmetric(
                horizontal: DekapSpace.s4, vertical: DekapSpace.s2),
            decoration: BoxDecoration(
              color: tint.background,
              borderRadius:
                  const BorderRadius.all(Radius.circular(DekapRadius.pill)),
            ),
            child: Text(chip,
                textAlign: TextAlign.center,
                style: DekapType.label.copyWith(color: tint.foreground)),
          ),
        ),
      ],
    );
  }
}

class _PromilHero extends StatelessWidget {
  const _PromilHero({required this.forecast, required this.date});

  final CycleForecast forecast;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final d = context.dekapDecor;
    final cycle = forecast.dayOf(date);
    if (cycle == null) {
      final before = date.isBefore(forecast.periods.first.start);
      return _HeroLayout.empty(
        tint: d.clay,
        overline: 'HARI KE',
        caption: before
            ? 'Sebelum haid pertama\nyang kamu catat'
            : 'Belum bisa\ndiperkirakan',
        chip: before
            ? 'Haid pertama ${formatTanggal(forecast.periods.first.start)}'
            : 'Haid terakhir ${formatTanggal(forecast.periods.last.start)}',
      );
    }
    final len = cycle.longest;
    final fertile = cycle.fertile;
    return _HeroLayout(
      progress: cycle.day / len,
      tint: d.clay,
      overline: 'HARI KE',
      metric: '${cycle.day}',
      caption: cycle.shortest == len
          ? 'dari siklus $len hari'
          : 'dari siklus ${cycle.shortest}–$len hari',
      chip: _chip(cycle, fertile),
      markers: [
        if (fertile != null)
          RingMarker(
              start: daysBetween(cycle.cycleStart, fertile.start) / len,
              end: (daysBetween(cycle.cycleStart, fertile.end) + 1) / len,
              color: d.peach.background),
      ],
    );
  }

  String _chip(CycleDay cycle, DateRange? fertile) {
    if (cycle.overdueDays > 0) {
      return 'Haid terlambat ${cycle.overdueDays} hari dari perkiraan';
    }
    if (fertile != null) {
      if (fertile.contains(date)) {
        return 'Masa subur · peluang hamil lebih tinggi';
      }
      if (date.isBefore(fertile.start)) {
        return 'Masa subur ${formatTanggalPendek(fertile.start)}–${formatTanggalPendek(fertile.end)}';
      }
    }
    final next = cycle.nextPeriod;
    return next.start == next.end
        ? 'Haid berikutnya sekitar ${formatTanggalPendek(next.start)}'
        : 'Haid berikutnya ${formatTanggalPendek(next.start)}–${formatTanggalPendek(next.end)}';
  }
}

class _PregnancyHero extends StatelessWidget {
  const _PregnancyHero(
      {required this.data, required this.date, required this.isToday});

  final PregnancyData data;
  final DateTime date;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final tint = context.dekapDecor.peach;
    final dueDate = formatTanggal(data.dueDate);
    final elapsed = daysBetween(data.lmp, date);
    if (elapsed < 0) {
      return _HeroLayout.empty(
        tint: tint,
        overline: 'MINGGU',
        caption: 'Sebelum hari pertama\nhaid terakhir',
        chip: 'Perkiraan lahir $dueDate',
      );
    }
    if (elapsed > maxPregnancyDays) {
      return _HeroLayout.empty(
        tint: tint,
        overline: 'MINGGU',
        caption: 'Sudah melewati\nperkiraan lahir',
        chip: 'Perkiraan lahir $dueDate',
      );
    }
    final age = gestationalAge(data.lmp, today: date);
    final daysLeft = daysBetween(date, data.dueDate);
    final trimester = age.weeks < 14 ? 1 : (age.weeks < 28 ? 2 : 3);
    return _HeroLayout(
      progress: elapsed / pregnancyDays,
      tint: tint,
      overline: 'MINGGU',
      metric: '${age.weeks}',
      caption: age.days == 0
          ? 'Trimester $trimester'
          : 'lebih ${age.days} hari · Trimester $trimester',
      chip: daysLeft <= 0
          ? 'Perkiraan lahir $dueDate'
          : isToday
              ? 'Perkiraan lahir $dueDate · $daysLeft hari lagi'
              : '$daysLeft hari sebelum perkiraan lahir $dueDate',
    );
  }
}

class _BabyHero extends StatelessWidget {
  const _BabyHero({required this.data, required this.date});

  final BabyData data;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final tint = context.dekapDecor.sage;
    if (daysBetween(data.birthDate, date) < 0) {
      return _HeroLayout.empty(
        tint: tint,
        overline: 'USIA SEJAK LAHIR',
        caption: 'Si kecil belum lahir\npada tanggal ini',
        chip: 'Lahir ${formatTanggal(data.birthDate)}',
      );
    }
    final chrono = chronologicalAge(data.birthDate, today: date);
    final corrected = data.gestationalWeeks == null
        ? null
        : correctedAge(
            data.birthDate,
            gestationalWeeksAtBirth: data.gestationalWeeks!,
            gestationalDaysAtBirth: data.gestationalDays,
            today: date,
          );
    final correctedFrom = data.gestationalWeeks == null
        ? null
        : correctedAgeStart(data.birthDate,
            gestationalWeeksAtBirth: data.gestationalWeeks!,
            gestationalDaysAtBirth: data.gestationalDays);
    return _HeroLayout(
      progress: daysBetween(data.birthDate, date) / 365,
      tint: tint,
      overline: 'USIA SEJAK LAHIR',
      metric: '${chrono.weeks}',
      caption: chrono.days == 0 ? 'minggu' : 'minggu ${chrono.days} hari',
      chip: corrected != null
          ? date.isBefore(correctedFrom!)
              ? 'Usia koreksi dihitung mulai ${formatTanggal(correctedFrom)}'
              : 'Usia koreksi ${corrected.label}'
          : 'Lahir ${formatTanggal(data.birthDate)} · ${formatGram(data.weightGram)}',
    );
  }
}
