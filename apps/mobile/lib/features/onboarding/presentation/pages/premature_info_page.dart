import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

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
    final baby = ref.watch(onboardingDraftProvider.select((d) => d.baby));
    final today = ref.watch(todayProvider);

    if (baby == null || baby.gestationalWeeks == null) {
      return OnboardingScaffold(
        progress: 0.75,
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

    return OnboardingScaffold(
      progress: 1,
      title: 'Bayi Ibu tumbuh sesuai waktunya',
      description:
          'Bayi lahir di usia kehamilan ${WeeksDays(baby.gestationalWeeks!, baby.gestationalDays).label}, '
          'jadi Dekap memakai mode prematur.',
      primaryLabel: 'Mengerti, lanjut',
      onPrimary: _saving
          ? null
          : () async {
              setState(() => _saving = true);
              await ref.read(onboardingDraftProvider.notifier).complete();
              if (context.mounted) context.go(Routes.home);
            },
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(DekapComponentSize.cardPadding),
            child: Row(
              children: [
                Expanded(
                    child: _Age(label: 'USIA KRONOLOGIS', value: chrono.label)),
                Expanded(
                    child: _Age(
                        label: 'USIA KOREKSI',
                        value: corrected.label,
                        highlight: true)),
              ],
            ),
          ),
        ),
        const SizedBox(height: DekapSpace.s6),
        const _Explain(
          icon: Icons.cake_outlined,
          title: 'Usia koreksi',
          body:
              'Usia sejak lahir dikurangi berapa minggu bayi lahir lebih awal dari 40 minggu. '
              'Perkembangan dinilai dengan usia ini sampai 2 tahun.',
        ),
        const _Explain(
          icon: Icons.show_chart,
          title: 'Grafik Fenton, lalu WHO',
          body:
              'Pertumbuhan dicatat di kurva khusus prematur (Fenton), lalu berlanjut ke kurva WHO '
              'saat bayi mencapai cukup bulan.',
        ),
        const _Explain(
          icon: Icons.favorite_border,
          title: 'Tanpa label "gagal"',
          body:
              'Kami menampilkan kemajuan, bukan perbandingan yang membuat cemas.',
        ),
        const SizedBox(height: DekapSpace.s2),
        const DisclaimerBanner(),
        Padding(
          padding: const EdgeInsets.only(top: DekapSpace.s2),
          child: Text(
            'Mode prematur bisa dimatikan di profil anak.',
            style: DekapType.caption.copyWith(color: c.foregroundSubtle),
          ),
        ),
      ],
    );
  }
}

class _Age extends StatelessWidget {
  const _Age(
      {required this.label, required this.value, this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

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
            style: DekapType.title
                .copyWith(color: highlight ? c.primary : c.foreground)),
      ],
    );
  }
}

class _Explain extends StatelessWidget {
  const _Explain({required this.icon, required this.title, required this.body});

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
          Icon(icon, size: DekapSize.iconMd, color: c.secondary),
          const SizedBox(width: DekapSpace.s3),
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
