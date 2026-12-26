import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/emergency_call.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/calendar/presentation/widgets/phase_calendar_sheet.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/cycle/presentation/widgets/cycle_calendar_sheet.dart';
import 'package:dekap/features/home/presentation/providers/selected_date_provider.dart';
import 'package:dekap/features/home/presentation/widgets/home_prompts.dart';
import 'package:dekap/features/home/presentation/widgets/insight_card.dart';
import 'package:dekap/features/home/presentation/widgets/nicu_card.dart';
import 'package:dekap/features/home/presentation/widgets/phase_hero.dart';
import 'package:dekap/features/home/presentation/widgets/quick_action_tile.dart';
import 'package:dekap/features/home/presentation/widgets/recovery_home.dart';
import 'package:dekap/features/home/presentation/widgets/week_strip.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/onboarding/domain/usecases/home_prompts.dart';
import 'package:dekap/features/onboarding/domain/usecases/nicu_policy.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(savedProfileProvider);
    final today = ref.watch(todayProvider);
    final selected = ref.watch(selectedDateProvider);
    final forecast = ref.watch(cycleForecastProvider);
    final selection = ref.read(selectedDateProvider.notifier);
    if (profile == null) return const Scaffold();
    if (profile.recovery case final recovery?) {
      return RecoveryHome(data: recovery);
    }
    final canRecordBirth =
        (ref.watch(gestationalWeeksProvider) ?? 0) >= minGestationalWeeks;
    final overdue = switch (profile.pregnancy) {
      final pregnancy? => overdueDaysToAsk(pregnancy, today),
      null => null,
    };
    final baby = profile.baby;
    final question = baby == null ? null : babyToAskNicu(baby, today);
    final noWeight = baby == null || question != null
        ? const <Baby>[]
        : babiesMissingWeight(baby, today);
    final focus = baby?.allInNicu ?? false;
    final calendar = [
      _inset(DekapSurfaceCard(
        padding: const EdgeInsets.symmetric(
            horizontal: DekapSpace.s1, vertical: DekapSpace.s2),
        child: Column(
          children: [
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s4),
                child: SectionHeader(formatBulan(selected),
                    action: 'Buka kalender',
                    actionTooltip: switch (profile.phase) {
                      Phase.promil => 'Kalender siklus',
                      Phase.hamil => 'Kalender kehamilan',
                      Phase.melahirkan => 'Kalender si kecil',
                      Phase.pemulihan => null,
                    },
                    onAction: () => _pickDate(context,
                        selected: selected,
                        phase: profile.phase,
                        onPicked: selection.select))),
            WeekStrip(
              selected: selected,
              today: today,
              onSelected: selection.select,
              highlight: _weekHighlight(context, forecast),
            ),
            if (selected != today)
              TextButton.icon(
                onPressed: selection.backToToday,
                icon: const Icon(Icons.today_rounded, size: DekapSize.iconSm),
                label: const Text('Kembali ke hari ini'),
              ),
          ],
        ),
      )),
    ];
    final quick = [
      _inset(SectionHeader('Catat cepat',
          action: 'Lihat semua', onAction: () => context.go(Routes.log))),
      const SizedBox(height: DekapSpace.s1),
      ClockBuilder(
          builder: (context, now) => _QuickRow(
              children: _quickActions(context, ref, profile.phase, now,
                  nicu: focus))),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              DekapLayout.gutter(context, min: 0),
              DekapSpace.s4,
              DekapLayout.gutter(context, min: 0),
              DekapSpace.s10 + MediaQuery.paddingOf(context).bottom),
          children: [
            _inset(_Greeting(selected: selected)),
            const SizedBox(height: DekapSpace.s5),
            _inset(FadeSlideIn(
                child: PhaseHero(
                    profile: profile,
                    forecast: forecast,
                    date: selected,
                    today: today))),
            const SizedBox(height: DekapSpace.s3),
            if (overdue != null) ...[
              _inset(OverdueCard(days: overdue)),
              const SizedBox(height: DekapSpace.s3),
            ] else if (canRecordBirth) ...[
              _inset(const BirthCard()),
              const SizedBox(height: DekapSpace.s3),
            ],
            if (question != null) ...[
              _inset(NicuQuestionCard(data: baby!, baby: question)),
              const SizedBox(height: DekapSpace.s3),
            ],
            if (baby != null && baby.nicuBabies.isNotEmpty) ...[
              _inset(NicuCard(data: baby)),
              const SizedBox(height: DekapSpace.s3),
            ],
            if (noWeight.isNotEmpty) ...[
              _inset(BirthWeightCard(data: baby!, missing: noWeight)),
              const SizedBox(height: DekapSpace.s3),
            ],
            if (focus) const SizedBox(height: DekapSpace.s3),
            ...(focus ? quick : calendar),
            const SizedBox(height: DekapSpace.s6),
            ...(focus ? calendar : quick),
            const SizedBox(height: DekapSpace.s8),
            _inset(const SectionHeader('Yang perlu diingat')),
            const SizedBox(height: DekapSpace.s3),
            _inset(FadeSlideIn(
                order: 2,
                child: InsightSection(
                    insights: _insights(context, profile, today,
                        milk: ref
                            .watch(visibleKindsProvider)
                            .contains(LogKind.pumping))))),
            const SizedBox(height: DekapSpace.s6),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: DekapSpace.s5),
              child: Column(
                children: [
                  EmergencyCard(),
                  SizedBox(height: DekapSpace.s4),
                  DisclaimerBanner(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
      child: child);

  static Future<void> _pickDate(BuildContext context,
      {required DateTime selected,
      required Phase phase,
      required ValueChanged<DateTime> onPicked}) async {
    final picked = phase == Phase.promil
        ? await showCycleCalendar(context, selected: selected)
        : await showPhaseCalendar(context, selected: selected);
    if (picked != null && context.mounted) onPicked(picked);
  }

  Color? Function(DateTime)? _weekHighlight(
      BuildContext context, CycleForecast? forecast) {
    if (forecast == null) return null;
    final d = context.dekapDecor;
    return (day) => switch (forecast.markOf(day)) {
          DayMark.none => null,
          DayMark.period || DayMark.predictedPeriod => d.coral.accent,
          DayMark.fertile || DayMark.ovulation => d.butter.accent,
        };
  }

  List<Insight> _insights(
      BuildContext context, OnboardingProfile profile, DateTime today,
      {required bool milk}) {
    final d = context.dekapDecor;
    switch (profile.phase) {
      case Phase.promil:
        return [
          Insight(
              tint: d.mint,
              art: DekapArt.vitamin,
              title: 'Asam folat',
              body: 'Minum 400 mcg setiap hari sejak program hamil sampai usia '
                  'kehamilan 12 minggu.',
              source: 'WHO'),
          Insight(
              tint: d.coral,
              art: DekapArt.cycle,
              title: 'Catat haid',
              body: 'Perkiraan mengikuti siklusmu setelah beberapa siklus '
                  'tercatat.'),
        ];
      case Phase.hamil:
        return [
          Insight(
              tint: d.lilac,
              art: DekapArt.mother,
              title: 'Kontrol kehamilan',
              body: 'Minimal 6 kali selama hamil. Simpan tanggal kontrol '
                  'berikutnya di tab Jadwal.',
              source: 'Kemenkes RI'),
          Insight(
              tint: d.sky,
              art: DekapArt.checklist,
              title: 'Buku KIA',
              body: 'Bawa saat kontrol supaya hasil pemeriksaan tercatat di '
                  'satu tempat.'),
        ];
      case Phase.melahirkan:
        final premature = profile.baby!.isPremature;
        final correctedAge = [
          if (usesCorrectedAge(profile.baby!, today))
            Insight(
                tint: d.lilac,
                art: DekapArt.baby,
                title: 'Apa itu usia koreksi?',
                body: 'Usia yang dihitung dari perkiraan lahir, bukan dari '
                    'tanggal lahir. Dipakai untuk menilai perkembangan sampai '
                    'usia 2 tahun.',
                source: 'American Academy of Pediatrics'),
        ];
        if (profile.baby!.allInNicu) {
          return [
            Insight(
                tint: d.coral,
                art: DekapArt.kangaroo,
                title: 'Metode kanguru',
                body: '${premature ? 'Kontak kulit ke kulit membantu bayi '
                        'prematur tetap hangat. ' : ''}'
                    'Tanyakan ke perawat apakah sudah bisa dimulai dan '
                    'bagaimana caranya.',
                source: premature ? 'WHO' : null),
            if (milk)
              Insight(
                  tint: d.sky,
                  art: DekapArt.milk,
                  title: 'Mengantar ASI perah',
                  body: 'Tanyakan ke rumah sakit cara menyimpan, memberi '
                      'label, dan membawanya.'),
            ...correctedAge,
            Insight(
                tint: d.butter,
                art: DekapArt.mood,
                title: 'Jaga dirimu',
                body: 'Istirahat kalau sempat. Minta bantuan itu wajar.'),
          ];
        }
        return [
          if (premature) ...[
            ...correctedAge,
            Insight(
                tint: d.coral,
                art: DekapArt.kangaroo,
                title: 'Metode kanguru',
                body: 'Kontak kulit ke kulit membantu bayi prematur tetap '
                    'hangat.',
                source: 'WHO'),
          ],
          Insight(
              tint: d.sky,
              art: DekapArt.vaccine,
              title: 'Imunisasi',
              body: premature
                  ? 'Jadwal bayi prematur memakai usia sejak lahir. Lihat di '
                      'tab Jadwal, lalu pastikan ke dokter anak.'
                  : 'Lihat jadwal dan catat yang sudah diberikan di tab '
                      'Jadwal.',
              source: premature ? 'Canadian Immunization Guide' : null),
          Insight(
              tint: d.butter,
              art: DekapArt.mood,
              title: 'Jaga dirimu',
              body: 'Istirahat saat bayi tidur. Minta bantuan itu wajar.'),
        ];
      case Phase.pemulihan:
        return const [];
    }
  }

  List<QuickActionTile> _quickActions(
      BuildContext context, WidgetRef ref, Phase phase, DateTime now,
      {required bool nicu}) {
    VoidCallback open(LogKind kind) =>
        () => context.push(Routes.logKind(kind.name));
    String? attention(LogKind kind) =>
        needsCare(kind, ref.watch(kindLogsProvider(kind)),
                now: now,
                weeks: ref.watch(gestationalWeeksProvider),
                birthDate: ref.watch(babyBirthDateProvider))
            ? 'Perlu perhatian'
            : null;
    String latest(LogKind kind) {
      if (ref.watch(timersProvider).containsKey(kind)) return 'Sedang berjalan';
      final logs = ref.watch(kindLogsProvider(kind));
      if (logs.isEmpty) return 'Belum ada catatan';
      final ago = formatLalu(logs.first.at, now);
      return ago[0].toUpperCase() + ago.substring(1);
    }

    QuickActionTile diaper() {
      final worrying = ref.watch(stoolAttentionProvider);
      return QuickActionTile(
          tint: logTint(context, LogKind.diaper),
          art: logArt(LogKind.diaper),
          label: 'Popok',
          attention: worrying.isEmpty
              ? null
              : ref.watch(babiesProvider).length == 1
                  ? 'Perlu perhatian'
                  : '${babyNames(worrying)} perlu perhatian',
          detail: latest(LogKind.diaper),
          onTap: () {
            final selected = ref.read(selectedBabyProvider);
            if (worrying.isNotEmpty &&
                worrying.every((b) => b.number != selected)) {
              ref
                  .read(selectedBabyProvider.notifier)
                  .select(worrying.first.number);
            }
            context.push(Routes.logKind(LogKind.diaper.name));
          });
    }

    return switch (phase) {
      Phase.promil => [
          QuickActionTile(
              tint: context.dekapDecor.coral,
              art: DekapArt.drop,
              label: 'Haid',
              detail: switch (ref.watch(cycleForecastProvider)) {
                final f? =>
                  'Mulai ${formatTanggalPendek(f.periods.last.start)}',
                null => 'Belum ada catatan',
              },
              onTap: () => context.push(Routes.periodForm)),
          QuickActionTile(
              tint: logTint(context, LogKind.temperature),
              art: logArt(LogKind.temperature),
              label: 'Suhu basal',
              detail: latest(LogKind.temperature),
              onTap: open(LogKind.temperature)),
          QuickActionTile(
              tint: logTint(context, LogKind.supplement),
              art: logArt(LogKind.supplement),
              label: 'Asam folat',
              detail: latest(LogKind.supplement),
              onTap: open(LogKind.supplement)),
          QuickActionTile(
              tint: logTint(context, LogKind.symptom),
              art: logArt(LogKind.symptom),
              label: 'Gejala',
              detail: latest(LogKind.symptom),
              onTap: open(LogKind.symptom)),
        ],
      Phase.hamil => [
          QuickActionTile(
              tint: logTint(context, LogKind.kick),
              art: logArt(LogKind.kick),
              label: 'Gerakan janin',
              attention: attention(LogKind.kick),
              detail: latest(LogKind.kick),
              onTap: open(LogKind.kick)),
          QuickActionTile(
              tint: logTint(context, LogKind.contraction),
              art: logArt(LogKind.contraction),
              label: 'Kontraksi',
              attention: attention(LogKind.contraction),
              detail: latest(LogKind.contraction),
              onTap: open(LogKind.contraction)),
          QuickActionTile(
              tint: logTint(context, LogKind.supplement),
              art: logArt(LogKind.supplement),
              label: 'Vitamin',
              detail: latest(LogKind.supplement),
              onTap: open(LogKind.supplement)),
        ],
      Phase.melahirkan when nicu => [
          if (ref.watch(stoolAttentionProvider).isNotEmpty) diaper(),
          for (final kind in const [
            LogKind.pumping,
            LogKind.milkBag,
            LogKind.kmc,
            LogKind.growth
          ])
            if (ref.watch(visibleKindsProvider).contains(kind))
              QuickActionTile(
                  tint: logTint(context, kind),
                  art: logArt(kind),
                  label: switch (kind) {
                    LogKind.kmc => 'Metode kanguru',
                    LogKind.growth => 'Berat',
                    _ => kind.label,
                  },
                  detail: latest(kind),
                  onTap: open(kind)),
        ],
      Phase.melahirkan => [
          if (ref.watch(visibleKindsProvider).contains(LogKind.nursing))
            QuickActionTile(
                tint: logTint(context, LogKind.nursing),
                art: logArt(LogKind.nursing),
                label: 'Menyusui',
                detail: latest(LogKind.nursing),
                onTap: open(LogKind.nursing))
          else
            QuickActionTile(
                tint: logTint(context, LogKind.bottle),
                art: logArt(LogKind.bottle),
                label: 'Botol',
                detail: latest(LogKind.bottle),
                onTap: open(LogKind.bottle)),
          QuickActionTile(
              tint: logTint(context, LogKind.kmc),
              art: logArt(LogKind.kmc),
              label: 'Metode kanguru',
              detail: latest(LogKind.kmc),
              onTap: open(LogKind.kmc)),
          diaper(),
          QuickActionTile(
              tint: logTint(context, LogKind.growth),
              art: logArt(LogKind.growth),
              label: 'Berat',
              detail: latest(LogKind.growth),
              onTap: open(LogKind.growth)),
        ],
      Phase.pemulihan => const [],
    };
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.selected});

  final DateTime selected;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final d = context.dekapDecor;
    return Row(
      children: [
        Container(
          width: DekapSize.controlMd,
          height: DekapSize.controlMd,
          alignment: Alignment.center,
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: d.coral.background),
          child: DekapMark(
              size: DekapSize.iconLg, parent: c.brand, child: c.surface),
        ),
        const SizedBox(width: DekapSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(formatTanggalLengkap(selected),
                  style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
              Text('Halo, apa kabar?',
                  style: DekapType.h3.copyWith(color: c.foreground)),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickRow extends StatelessWidget {
  const _QuickRow({required this.children});

  final List<QuickActionTile> children;

  /// Yang perlu perhatian didahulukan supaya tidak tertutup tepi layar.
  List<QuickActionTile> get _ordered => [
        for (final first in const [true, false])
          for (final tile in children)
            if ((tile.attention != null) == first) tile,
      ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in _ordered.indexed) ...[
                if (i > 0) const SizedBox(width: DekapSpace.s3),
                child,
              ],
            ],
          ),
        ),
      );
}
