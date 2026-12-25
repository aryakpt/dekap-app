import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';

class PhaseHero extends StatelessWidget {
  const PhaseHero(
      {super.key,
      required this.profile,
      required this.date,
      required this.today});

  final OnboardingProfile profile;
  final DateTime date;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return switch (profile.phase) {
      Phase.promil => _PromilHero(data: profile.promil!, date: date),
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
            child: Column(
              key: ValueKey((metric, caption)),
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(overline,
                    style:
                        DekapType.overline.copyWith(color: c.foregroundSubtle)),
                const SizedBox(height: DekapSpace.s1),
                Text(metric,
                    textAlign: TextAlign.center,
                    style: DekapType.metricXl.copyWith(color: c.foreground)),
                const SizedBox(height: DekapSpace.s1),
                Text(caption,
                    textAlign: TextAlign.center,
                    style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
              ],
            ),
          ),
        ),
        const SizedBox(height: DekapSpace.s5),
        AnimatedSwitcher(
          duration: DekapMotion.duration(context, DekapDuration.base),
          child: Container(
            key: ValueKey(chip),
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
  const _PromilHero({required this.data, required this.date});

  final PromilData data;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final d = context.dekapDecor;
    final len = data.cycleLength;
    if (daysBetween(data.lastPeriodStart, date) < 0) {
      return _HeroLayout.empty(
        tint: d.clay,
        overline: 'HARI KE',
        caption: 'Sebelum haid terakhir\nyang kamu catat',
        chip: 'Haid terakhir ${formatTanggal(data.lastPeriodStart)}',
      );
    }
    final day = cycleDay(data.lastPeriodStart, cycleLength: len, today: date);
    final window = fertileWindow(
        currentCycleStart(data.lastPeriodStart, cycleLength: len, today: date),
        cycleLength: len);
    final inWindow = day >= window.startDay && day <= window.endDay;
    final upcoming = day < window.startDay;
    final chip = inWindow
        ? 'Masa subur · peluang hamil lebih tinggi'
        : upcoming
            ? 'Masa subur ${formatTanggalPendek(window.start)}–${formatTanggalPendek(window.end)}'
            : 'Haid berikutnya sekitar ${formatTanggalPendek(DateTime(window.cycleStart.year, window.cycleStart.month, window.cycleStart.day + len))}';
    return _HeroLayout(
      progress: day / len,
      tint: d.clay,
      overline: 'HARI KE',
      metric: '$day',
      caption: 'dari siklus $len hari',
      chip: chip,
      markers: [
        RingMarker(
            start: (window.startDay - 1) / len,
            end: window.endDay / len,
            color: d.peach.background),
      ],
    );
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
        chip: 'HPL $dueDate',
      );
    }
    if (elapsed > maxPregnancyDays) {
      return _HeroLayout.empty(
        tint: tint,
        overline: 'MINGGU',
        caption: 'Sudah melewati\nperkiraan lahir',
        chip: 'HPL $dueDate',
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
          : '+${age.days} hari · Trimester $trimester',
      chip: daysLeft <= 0
          ? 'HPL $dueDate'
          : isToday
              ? 'HPL $dueDate · $daysLeft hari lagi'
              : '$daysLeft hari sebelum HPL $dueDate',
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
    return _HeroLayout(
      progress: daysBetween(data.birthDate, date) / 365,
      tint: tint,
      overline: 'USIA SEJAK LAHIR',
      metric: '${chrono.weeks}',
      caption: chrono.days == 0 ? 'minggu' : 'minggu ${chrono.days} hari',
      chip: corrected != null
          ? 'Usia koreksi ${corrected.label}'
          : 'Lahir ${formatTanggal(data.birthDate)} · ${formatGram(data.weightGram)}',
    );
  }
}
