import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/home/presentation/providers/selected_date_provider.dart';
import 'package:dekap/features/home/presentation/widgets/insight_card.dart';
import 'package:dekap/features/home/presentation/widgets/phase_hero.dart';
import 'package:dekap/features/home/presentation/widgets/quick_action_tile.dart';
import 'package:dekap/features/home/presentation/widgets/week_strip.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(savedProfileProvider);
    final today = ref.watch(todayProvider);
    final selected = ref.watch(selectedDateProvider);
    final selection = ref.read(selectedDateProvider.notifier);
    final c = context.dekapColors;
    if (profile == null) return const Scaffold();

    return Scaffold(
      body: DekapBackdrop(
        intensity: 0.8,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(0, DekapSpace.s4, 0,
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
                          Text('Halo, Bunda',
                              style:
                                  DekapType.h1.copyWith(color: c.foreground)),
                        ],
                      ),
                    ),
                    _CalendarButton(
                      selected: selected,
                      today: today,
                      onPicked: selection.select,
                    ),
                    const SizedBox(width: DekapSpace.s2),
                    _MenuButton(onReset: () async {
                      await ref.read(savedProfileProvider.notifier).reset();
                      if (context.mounted) context.go(Routes.welcome);
                    }),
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
                  highlight: _weekHighlight(context, profile),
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
                      profile: profile, date: selected, today: today)),
              const SizedBox(height: DekapSpace.s8),
              const _SectionTitle('Untukmu hari ini'),
              const SizedBox(height: DekapSpace.s3),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, card)
                          in _insights(context, profile.phase).indexed) ...[
                        if (i > 0) const SizedBox(width: DekapSpace.s3),
                        FadeSlideIn(order: i + 2, child: card),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DekapSpace.s8),
              const _SectionTitle('Catat cepat'),
              const SizedBox(height: DekapSpace.s3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
                child:
                    _TwoColumn(children: _quickActions(context, profile.phase)),
              ),
              const SizedBox(height: DekapSpace.s6),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: DekapSpace.s5),
                child: DisclaimerBanner(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color? Function(DateTime)? _weekHighlight(
      BuildContext context, OnboardingProfile profile) {
    final data = profile.promil;
    if (data == null) return null;
    final d = context.dekapDecor;
    return (day) {
      final n = cycleDay(data.lastPeriodStart,
          cycleLength: data.cycleLength, today: day);
      final w =
          fertileWindow(data.lastPeriodStart, cycleLength: data.cycleLength);
      if (daysBetween(data.lastPeriodStart, day) < 0) return null;
      if (n <= 5) return d.clay.accent;
      if (n >= w.startDay && n <= w.endDay) return d.peach.accent;
      return null;
    };
  }

  List<Widget> _insights(BuildContext context, Phase phase) {
    final d = context.dekapDecor;
    return switch (phase) {
      Phase.promil => [
          InsightCard(
              tint: d.peach,
              icon: Icons.medication_rounded,
              title: 'Asam folat',
              body: 'Minum 400 mcg setiap hari sejak program hamil.'),
          InsightCard(
              tint: d.sage,
              icon: Icons.bedtime_rounded,
              title: 'Tidur cukup',
              body: 'Pola tidur teratur membantu siklus lebih stabil.'),
          InsightCard(
              tint: d.clay,
              icon: Icons.event_available_rounded,
              title: 'Catat rutin',
              body: 'Perkiraan membaik setelah 3 siklus tercatat.'),
        ],
      Phase.hamil => [
          InsightCard(
              tint: d.peach,
              icon: Icons.local_hospital_rounded,
              title: 'Kontrol kehamilan',
              body: 'Minimal 6 kali selama hamil sesuai anjuran Kemenkes.'),
          InsightCard(
              tint: d.sage,
              icon: Icons.water_drop_rounded,
              title: 'Cukup minum',
              body: 'Air putih membantu mengurangi pusing dan sembelit.'),
          InsightCard(
              tint: d.clay,
              icon: Icons.menu_book_rounded,
              title: 'Buku KIA',
              body: 'Bawa setiap kali kontrol agar catatan lengkap.'),
        ],
      Phase.melahirkan => [
          InsightCard(
              tint: d.sage,
              icon: Icons.favorite_rounded,
              title: 'Dekapan kulit',
              body:
                  'Kontak kulit ke kulit menenangkan dan menghangatkan bayi.'),
          InsightCard(
              tint: d.peach,
              icon: Icons.vaccines_rounded,
              title: 'Imunisasi',
              body:
                  'Ikuti jadwal IDAI; bayi prematur memakai usia kronologis.'),
          InsightCard(
              tint: d.clay,
              icon: Icons.self_improvement_rounded,
              title: 'Jaga dirimu',
              body: 'Istirahat saat bayi tidur. Minta bantuan itu wajar.'),
        ],
    };
  }

  List<Widget> _quickActions(BuildContext context, Phase phase) {
    final d = context.dekapDecor;
    return switch (phase) {
      Phase.promil => [
          QuickActionTile(
              tint: d.clay, icon: Icons.water_drop_rounded, label: 'Haid'),
          QuickActionTile(
              tint: d.peach,
              icon: Icons.thermostat_rounded,
              label: 'Suhu basal'),
          QuickActionTile(
              tint: d.sage,
              icon: Icons.medication_rounded,
              label: 'Asam folat'),
          QuickActionTile(
              tint: d.clay, icon: Icons.mood_rounded, label: 'Gejala'),
        ],
      Phase.hamil => [
          QuickActionTile(
              tint: d.peach,
              icon: Icons.touch_app_rounded,
              label: 'Gerakan janin'),
          QuickActionTile(
              tint: d.clay, icon: Icons.timer_rounded, label: 'Kontraksi'),
          QuickActionTile(
              tint: d.sage, icon: Icons.medication_rounded, label: 'Vitamin'),
          QuickActionTile(
              tint: d.peach, icon: Icons.event_rounded, label: 'Kontrol'),
        ],
      Phase.melahirkan => [
          QuickActionTile(
              tint: d.clay,
              icon: Icons.child_friendly_rounded,
              label: 'Menyusui'),
          QuickActionTile(
              tint: d.sage, icon: Icons.favorite_rounded, label: 'KMC'),
          QuickActionTile(
              tint: d.peach,
              icon: Icons.baby_changing_station_rounded,
              label: 'Popok'),
          QuickActionTile(
              tint: d.sage, icon: Icons.monitor_weight_rounded, label: 'Berat'),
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
                const SizedBox(width: DekapSpace.s3),
                Expanded(
                    child: i + 1 < children.length
                        ? children[i + 1]
                        : const SizedBox()),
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
    required this.onPicked,
  });

  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onPicked;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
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
        tooltip: 'Pilih tanggal',
        icon: Icon(PhosphorIconsFill.calendarDots, color: c.primary),
        onPressed: () => _pick(context),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Material(
      color: c.surface,
      shape: const CircleBorder(),
      child: PopupMenuButton<String>(
        tooltip: 'Menu',
        icon: Icon(PhosphorIconsFill.user, color: c.primary),
        onSelected: (v) {
          if (v == 'ds') context.push(Routes.designSystem);
          if (v == 'reset') onReset();
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'ds', child: Text('Design system')),
          if (kDebugMode)
            const PopupMenuItem(
                value: 'reset', child: Text('Atur ulang onboarding')),
        ],
      ),
    );
  }
}
