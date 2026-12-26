import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/emergency_call.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/cycle/presentation/widgets/cycle_calendar_sheet.dart';
import 'package:dekap/features/home/presentation/providers/selected_date_provider.dart';
import 'package:dekap/features/home/presentation/widgets/insight_card.dart';
import 'package:dekap/features/home/presentation/widgets/phase_hero.dart';
import 'package:dekap/features/home/presentation/widgets/quick_action_tile.dart';
import 'package:dekap/features/home/presentation/widgets/week_strip.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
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
    final c = context.dekapColors;
    if (profile == null) return const Scaffold();

    return Scaffold(
      body: DekapBackdrop(
        intensity: 0.8,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
                DekapLayout.gutter(context, min: 0),
                DekapSpace.s4,
                DekapLayout.gutter(context, min: 0),
                DekapSpace.s10 + MediaQuery.paddingOf(context).bottom),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(formatTanggalLengkap(selected),
                              style: DekapType.label
                                  .copyWith(color: c.foregroundMuted)),
                          Text('Halo, apa kabar?',
                              style:
                                  DekapType.h1.copyWith(color: c.foreground)),
                        ],
                      ),
                    ),
                    _CalendarButton(
                      selected: selected,
                      today: today,
                      forecast: forecast,
                      onPicked: selection.select,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DekapSpace.s4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s3),
                child: WeekStrip(
                  selected: selected,
                  today: today,
                  onSelected: selection.select,
                  highlight: _weekHighlight(context, forecast),
                ),
              ),
              ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: DekapSize.touchMin),
                child: AnimatedSwitcher(
                  duration: DekapMotion.duration(context, DekapDuration.base),
                  child: selected == today
                      ? const SizedBox.shrink()
                      : Center(
                          child: TextButton.icon(
                            onPressed: selection.backToToday,
                            icon: const Icon(Icons.today_rounded,
                                size: DekapSize.iconSm),
                            label: const Text('Kembali ke hari ini'),
                          ),
                        ),
                ),
              ),
              FadeSlideIn(
                  child: PhaseHero(
                      profile: profile,
                      forecast: forecast,
                      date: selected,
                      today: today)),
              const SizedBox(height: DekapSpace.s8),
              const _SectionTitle('Yang perlu diingat'),
              const SizedBox(height: DekapSpace.s3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
                child: FadeSlideIn(
                    order: 2,
                    child:
                        InsightSection(insights: _insights(context, profile))),
              ),
              const SizedBox(height: DekapSpace.s8),
              const _SectionTitle('Catat cepat'),
              const SizedBox(height: DekapSpace.s3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
                child: ClockBuilder(
                    builder: (context, now) => _TwoColumn(
                        children:
                            _quickActions(context, ref, profile.phase, now))),
              ),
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
      ),
    );
  }

  Color? Function(DateTime)? _weekHighlight(
      BuildContext context, CycleForecast? forecast) {
    if (forecast == null) return null;
    final d = context.dekapDecor;
    return (day) => switch (forecast.markOf(day)) {
          DayMark.none => null,
          DayMark.period || DayMark.predictedPeriod => d.clay.accent,
          DayMark.fertile || DayMark.ovulation => d.peach.accent,
        };
  }

  List<Insight> _insights(BuildContext context, OnboardingProfile profile) {
    final d = context.dekapDecor;
    switch (profile.phase) {
      case Phase.promil:
        return [
          Insight(
              tint: d.peach,
              icon: Icons.medication_rounded,
              title: 'Asam folat',
              body: 'Minum 400 mcg setiap hari sejak program hamil sampai usia '
                  'kehamilan 12 minggu.',
              source: 'WHO'),
          Insight(
              tint: d.clay,
              icon: Icons.event_available_rounded,
              title: 'Catat haid',
              body: 'Perkiraan mengikuti siklusmu setelah beberapa siklus '
                  'tercatat.'),
        ];
      case Phase.hamil:
        return [
          Insight(
              tint: d.peach,
              icon: Icons.local_hospital_rounded,
              title: 'Kontrol kehamilan',
              body: 'Minimal 6 kali: 1 kali di trimester pertama, 2 kali di '
                  'trimester kedua, dan 3 kali di trimester ketiga.',
              source: 'Kemenkes RI'),
          Insight(
              tint: d.clay,
              icon: Icons.menu_book_rounded,
              title: 'Buku KIA',
              body: 'Bawa saat kontrol supaya hasil pemeriksaan tercatat di '
                  'satu tempat.'),
        ];
      case Phase.melahirkan:
        final premature = profile.baby!.isPremature;
        return [
          if (premature) ...[
            Insight(
                tint: d.clay,
                icon: Icons.cake_rounded,
                title: 'Apa itu usia koreksi?',
                body: 'Usia yang dihitung dari perkiraan lahir, bukan dari '
                    'tanggal lahir. Dipakai untuk menilai perkembangan sampai '
                    'usia 2 tahun.',
                source: 'American Academy of Pediatrics'),
            Insight(
                tint: d.sage,
                icon: Icons.favorite_rounded,
                title: 'Metode kanguru',
                body: 'Kontak kulit ke kulit membantu bayi prematur tetap '
                    'hangat.',
                source: 'WHO'),
          ],
          Insight(
              tint: d.peach,
              icon: Icons.vaccines_rounded,
              title: 'Imunisasi',
              body: premature
                  ? 'Jadwal bayi prematur memakai usia sejak lahir. Tanyakan '
                      'tanggalnya ke dokter anak.'
                  : 'Ikuti jadwal dari dokter anak atau posyandu.',
              source: premature ? 'Canadian Paediatric Society' : null),
          Insight(
              tint: d.clay,
              icon: Icons.self_improvement_rounded,
              title: 'Jaga dirimu',
              body: 'Istirahat saat bayi tidur. Minta bantuan itu wajar.'),
        ];
    }
  }

  List<Widget> _quickActions(
      BuildContext context, WidgetRef ref, Phase phase, DateTime now) {
    final d = context.dekapDecor;
    VoidCallback open(LogKind kind) =>
        () => context.push(Routes.logKind(kind.name));
    bool attention(LogKind kind) =>
        needsCare(kind, ref.watch(kindLogsProvider(kind)),
            now: now, weeks: ref.watch(gestationalWeeksProvider));
    String latest(LogKind kind) {
      final logs = ref.watch(kindLogsProvider(kind));
      if (logs.isEmpty) return 'Belum ada catatan';
      final ago = formatLalu(logs.first.at, now);
      return ago[0].toUpperCase() + ago.substring(1);
    }

    return switch (phase) {
      Phase.promil => [
          QuickActionTile(
              tint: d.clay,
              icon: Icons.water_drop_rounded,
              label: 'Haid',
              detail: switch (ref.watch(cycleForecastProvider)) {
                final f? =>
                  'Mulai ${formatTanggalPendek(f.periods.last.start)}',
                null => 'Belum ada catatan',
              },
              onTap: () => context.push(Routes.periodForm)),
          QuickActionTile(
              tint: d.peach,
              icon: Icons.thermostat_rounded,
              label: 'Suhu basal',
              detail: latest(LogKind.temperature),
              onTap: open(LogKind.temperature)),
          QuickActionTile(
              tint: d.sage,
              icon: Icons.medication_rounded,
              label: 'Asam folat',
              detail: latest(LogKind.supplement),
              onTap: open(LogKind.supplement)),
          QuickActionTile(
              tint: d.clay,
              icon: Icons.mood_rounded,
              label: 'Gejala',
              detail: latest(LogKind.symptom),
              onTap: open(LogKind.symptom)),
        ],
      Phase.hamil => [
          QuickActionTile(
              tint: d.peach,
              icon: Icons.touch_app_rounded,
              label: 'Gerakan janin',
              attention: attention(LogKind.kick),
              detail: latest(LogKind.kick),
              onTap: open(LogKind.kick)),
          QuickActionTile(
              tint: d.clay,
              icon: Icons.timer_rounded,
              label: 'Kontraksi',
              attention: attention(LogKind.contraction),
              detail: latest(LogKind.contraction),
              onTap: open(LogKind.contraction)),
          QuickActionTile(
              tint: d.sage,
              icon: Icons.medication_rounded,
              label: 'Vitamin',
              detail: latest(LogKind.supplement),
              onTap: open(LogKind.supplement)),
        ],
      Phase.melahirkan => [
          QuickActionTile(
              tint: d.clay,
              icon: logIcon(LogKind.nursing),
              label: 'Menyusui',
              detail: latest(LogKind.nursing),
              onTap: open(LogKind.nursing)),
          QuickActionTile(
              tint: d.sage,
              icon: Icons.favorite_rounded,
              label: 'Metode kanguru',
              detail: latest(LogKind.kmc),
              onTap: open(LogKind.kmc)),
          QuickActionTile(
              tint: d.peach,
              icon: Icons.baby_changing_station_rounded,
              label: 'Popok',
              attention: attention(LogKind.diaper),
              detail: latest(LogKind.diaper),
              onTap: open(LogKind.diaper)),
          QuickActionTile(
              tint: d.sage,
              icon: Icons.monitor_weight_rounded,
              label: 'Berat',
              detail: latest(LogKind.growth),
              onTap: open(LogKind.growth)),
        ],
    };
  }
}

class _TwoColumn extends StatelessWidget {
  const _TwoColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          if (i > 0) const SizedBox(height: DekapSpace.s3),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[i]),
                if (i + 1 < children.length) ...[
                  const SizedBox(width: DekapSpace.s3),
                  Expanded(child: children[i + 1]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
        child: Text(text,
            style:
                DekapType.h3.copyWith(color: context.dekapColors.foreground)),
      );
}

class _CalendarButton extends StatelessWidget {
  const _CalendarButton({
    required this.selected,
    required this.today,
    required this.forecast,
    required this.onPicked,
  });

  final DateTime selected;
  final DateTime today;
  final CycleForecast? forecast;
  final ValueChanged<DateTime> onPicked;

  Future<void> _pick(BuildContext context) async {
    final picked = forecast != null
        ? await showCycleCalendar(context, selected: selected)
        : await showDatePicker(
            context: context,
            initialDate: selected,
            currentDate: today,
            firstDate: DateTime(1900),
            lastDate: DateTime(2100, 12, 31),
            helpText: 'Pilih tanggal',
          );
    if (picked != null && context.mounted) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Material(
      color: c.surface,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: forecast != null ? 'Kalender siklus' : 'Pilih tanggal',
        icon: Icon(DekapIcons.calendarDotsFill, color: c.primary),
        onPressed: () => _pick(context),
      ),
    );
  }
}
