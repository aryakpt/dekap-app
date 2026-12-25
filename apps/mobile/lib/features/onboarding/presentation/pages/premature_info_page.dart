import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PrematureInfoPage extends ConsumerStatefulWidget {
  const PrematureInfoPage({super.key});

  @override
  ConsumerState<PrematureInfoPage> createState() => _PrematureInfoPageState();
}

class _PrematureInfoPageState extends ConsumerState<PrematureInfoPage> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final d = context.dekapDecor;
    final baby = ref.watch(onboardingDraftProvider.select((d) => d.baby));
    final today = ref.watch(todayProvider);

    if (baby == null || baby.gestationalWeeks == null) {
      return OnboardingScaffold(
        step: 2,
        title: 'Data bayi belum ada',
        primaryLabel: 'Kembali',
        onPrimary: () => context.go(Routes.phaseData),
        children: const [],
      );
    }

    final chrono = chronologicalAge(baby.birthDate, today: today);
    final corrected = correctedAge(
      baby.birthDate,
      gestationalWeeksAtBirth: baby.gestationalWeeks!,
      gestationalDaysAtBirth: baby.gestationalDays,
      today: today,
    )!;

    final correctedFrom = correctedAgeStart(baby.birthDate,
        gestationalWeeksAtBirth: baby.gestationalWeeks!,
        gestationalDaysAtBirth: baby.gestationalDays);

    return OnboardingScaffold(
      step: 3,
      hero: Align(
        alignment: Alignment.centerLeft,
        child: IconBubble(
            icon: Icons.spa_rounded, tint: d.sage, size: 72, halo: true),
      ),
      title: 'Si kecil tumbuh sesuai waktunya',
      description:
          'Lahir di usia kehamilan ${WeeksDays(baby.gestationalWeeks!, baby.gestationalDays).label}. '
          'Dekap otomatis memakai mode prematur.',
      primaryLabel: 'Mengerti, lanjut',
      onPrimary: _saving ? null : _submit,
      children: [
        DekapSurfaceCard(
          padding: const EdgeInsets.all(DekapSpace.s5),
          child: Row(
            children: [
              Expanded(
                child: _Age(
                    label: 'USIA KOREKSI',
                    value: today.isBefore(correctedFrom)
                        ? 'Mulai ${formatTanggal(correctedFrom)}'
                        : corrected.label,
                    color: c.primary,
                    big: true),
              ),
              Container(
                  width: DekapBorderWidth.thin,
                  height: DekapSpace.s12,
                  color: c.border),
              const SizedBox(width: DekapSpace.s4),
              Expanded(
                  child: _Age(
                      label: 'SEJAK LAHIR',
                      value: chrono.label,
                      color: c.foreground)),
            ],
          ),
        ),
        const SizedBox(height: DekapSpace.s6),
        _Explain(
          tint: d.clay,
          icon: Icons.cake_rounded,
          title: 'Usia koreksi',
          body:
              'Usia sejak lahir dikurangi berapa minggu ia lahir lebih awal dari 40 minggu. '
              'Perkembangan dinilai dengan usia ini sampai 2 tahun.',
        ),
        _Explain(
          tint: d.peach,
          icon: Icons.show_chart_rounded,
          title: 'Kurva pertumbuhan khusus',
          body:
              'Dokter menilai pertumbuhan bayi prematur dengan kurva khusus (Fenton), lalu kurva WHO saat cukup bulan. Grafiknya belum ada di Dekap; untuk sekarang, catat beratnya di tab Catat.',
        ),
        _Explain(
          tint: d.sage,
          icon: Icons.favorite_rounded,
          title: 'Tanpa label "gagal"',
          body:
              'Kami menampilkan kemajuan, bukan perbandingan yang membuat cemas.',
        ),
        const DisclaimerBanner(),
      ],
    );
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final saved = await trySave(
        context, ref.read(onboardingDraftProvider.notifier).complete);
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    context.go(Routes.home);
  }
}

class _Age extends StatelessWidget {
  const _Age(
      {required this.label,
      required this.value,
      required this.color,
      this.big = false});

  final String label;
  final String value;
  final Color color;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: DekapType.overline.copyWith(color: c.foregroundSubtle)),
        const SizedBox(height: DekapSpace.s1),
        Text(value,
            style:
                (big ? DekapType.h3 : DekapType.title).copyWith(color: color)),
      ],
    );
  }
}

class _Explain extends StatelessWidget {
  const _Explain(
      {required this.tint,
      required this.icon,
      required this.title,
      required this.body});

  final DekapTint tint;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: DekapSpace.s5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBubble(icon: icon, tint: tint, size: 44),
          const SizedBox(width: DekapSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: DekapType.bodyStrong.copyWith(color: c.foreground)),
                const SizedBox(height: DekapSpace.s1),
                Text(body,
                    style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
