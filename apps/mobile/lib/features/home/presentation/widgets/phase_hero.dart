import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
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
      Phase.pemulihan => const SizedBox.shrink(),
    };
  }
}

class _HeroLayout extends StatelessWidget {
  const _HeroLayout({
    required this.phase,
    required double this.progress,
    required this.overline,
    required this.metric,
    required this.caption,
    required this.chip,
    this.marker,
  });

  const _HeroLayout.empty({
    required this.phase,
    required this.overline,
    required this.caption,
    required this.chip,
  })  : progress = null,
        metric = '–',
        marker = null;

  final Phase phase;
  final double? progress;
  final String overline;
  final String metric;
  final String caption;
  final String chip;
  final BarMarker? marker;

  Widget _switcher(BuildContext context, Object key, Widget child) =>
      AnimatedSwitcher(
        duration: DekapMotion.duration(context, DekapDuration.base),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topLeft,
          children: [...previous, if (current != null) current],
        ),
        child:
            SizedBox(key: ValueKey(key), width: double.infinity, child: child),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final style = PhaseStyle.of(context, phase);
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.4;
    return DekapBanner(
      tint: style.tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _switcher(
                  context,
                  (metric, caption),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(overline,
                          style: DekapType.label.copyWith(color: c.foreground)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(metric,
                            maxLines: 1,
                            style: DekapType.metricHero
                                .copyWith(color: c.foreground)),
                      ),
                      const SizedBox(height: DekapSpace.s1),
                      Text(caption,
                          style:
                              DekapType.bodySm.copyWith(color: c.foreground)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: DekapSpace.s3),
              if (largeText)
                ArtImage(style.art, size: DekapSize.artMd)
              else
                BannerArt(style.art, size: DekapSize.artXl),
            ],
          ),
          if (progress != null) ...[
            const SizedBox(height: DekapSpace.s4),
            DekapProgressBar(value: progress!, color: c.brand, marker: marker),
          ],
          const SizedBox(height: DekapSpace.s3),
          _switcher(
            context,
            chip,
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: DekapSpace.s3,
                    vertical: DekapSpace.s1 + DekapSpace.half),
                decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(DekapRadius.md)),
                child: Text(chip,
                    style: DekapType.label.copyWith(color: c.foreground)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromilHero extends StatelessWidget {
  const _PromilHero({required this.forecast, required this.date});

  final CycleForecast forecast;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final cycle = forecast.dayOf(date);
    if (cycle == null) {
      final before = date.isBefore(forecast.periods.first.start);
      return _HeroLayout.empty(
        phase: Phase.promil,
        overline: 'Hari ke',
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
      phase: Phase.promil,
      overline: 'Hari ke',
      metric: '${cycle.day}',
      caption: cycle.shortest == len
          ? 'dari siklus $len hari'
          : 'dari siklus ${cycle.shortest}–$len hari',
      chip: _chip(cycle, fertile),
      marker: fertile == null
          ? null
          : BarMarker(
              start: daysBetween(cycle.cycleStart, fertile.start) / len,
              end: (daysBetween(cycle.cycleStart, fertile.end) + 1) / len,
              tint: context.dekapDecor.butter),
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
    final dueDate = formatTanggal(data.dueDate);
    final elapsed = daysBetween(data.lmp, date);
    if (elapsed < 0) {
      return _HeroLayout.empty(
        phase: Phase.hamil,
        overline: 'Minggu',
        caption: 'Sebelum hari pertama\nhaid terakhir',
        chip: 'Perkiraan lahir $dueDate',
      );
    }
    if (elapsed > maxPregnancyDays) {
      return _HeroLayout.empty(
        phase: Phase.hamil,
        overline: 'Minggu',
        caption: 'Sudah melewati\nperkiraan lahir',
        chip: 'Perkiraan lahir $dueDate',
      );
    }
    final age = gestationalAge(data.lmp, today: date);
    final daysLeft = daysBetween(date, data.dueDate);
    final trimester = trimesterOf(age.weeks);
    return _HeroLayout(
      progress: elapsed / pregnancyDays,
      phase: Phase.hamil,
      overline: 'Minggu',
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
    if (daysBetween(data.birthDate, date) < 0) {
      return _HeroLayout.empty(
        phase: Phase.melahirkan,
        overline: 'Usia sejak lahir',
        caption: 'Si kecil belum lahir\npada tanggal ini',
        chip: 'Lahir ${formatTanggal(data.birthDate)}',
      );
    }
    final chrono = chronologicalAge(data.birthDate, today: date);
    final corrected = !usesCorrectedAge(data, date)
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
      phase: Phase.melahirkan,
      overline: 'Usia sejak lahir',
      metric: '${chrono.weeks == 0 ? chrono.days : chrono.weeks}',
      caption: chrono.weeks == 0
          ? 'hari'
          : chrono.days == 0
              ? 'minggu'
              : 'minggu ${chrono.days} hari',
      chip: corrected != null
          ? date.isBefore(correctedFrom!)
              ? 'Usia koreksi dihitung mulai ${formatTanggal(correctedFrom)}'
              : 'Usia koreksi ${corrected.label}'
          : [
              'Lahir ${formatTanggal(data.birthDate)}',
              if (data.babies case [Baby(:final weightGram?)])
                formatGram(weightGram),
            ].join(' · '),
    );
  }
}
