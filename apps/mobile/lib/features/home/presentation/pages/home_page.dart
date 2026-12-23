import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(savedProfileProvider);
    final today = ref.watch(todayProvider);
    final c = context.dekapColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Menu',
            onSelected: (v) async {
              if (v == 'ds') context.push(Routes.designSystem);
              if (v == 'reset') {
                await ref.read(savedProfileProvider.notifier).reset();
                if (context.mounted) context.go(Routes.welcome);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'ds', child: Text('Design system')),
              if (kDebugMode)
                const PopupMenuItem(
                    value: 'reset', child: Text('Atur ulang onboarding')),
            ],
          ),
        ],
      ),
      body: profile == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(DekapSpace.screenX),
              children: [
                _PhaseBadge(phase: profile.phase),
                const SizedBox(height: DekapSpace.s4),
                switch (profile.phase) {
                  Phase.promil =>
                    _PromilCard(data: profile.promil!, today: today),
                  Phase.hamil =>
                    _PregnancyCard(data: profile.pregnancy!, today: today),
                  Phase.melahirkan =>
                    _BabyCard(data: profile.baby!, today: today),
                },
                const SizedBox(height: DekapSpace.s4),
                const DisclaimerBanner(),
                const SizedBox(height: DekapSpace.s6),
                Text(
                  'Fitur pencatatan harian sedang disiapkan.',
                  style: DekapType.bodySm.copyWith(color: c.foregroundSubtle),
                ),
              ],
            ),
    );
  }
}

class _PhaseBadge extends StatelessWidget {
  const _PhaseBadge({required this.phase});

  final Phase phase;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: DekapComponentSize.badgePaddingX,
            vertical: DekapSpace.half),
        decoration: BoxDecoration(
          color: c.secondarySubtle,
          borderRadius:
              const BorderRadius.all(Radius.circular(DekapRadius.badge)),
        ),
        child: Text(phase.label,
            style: DekapType.caption.copyWith(color: c.onSecondarySubtle)),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.overline, required this.metric, required this.lines});

  final String overline;
  final String metric;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DekapComponentSize.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(overline,
                style: DekapType.overline.copyWith(color: c.foregroundSubtle)),
            const SizedBox(height: DekapComponentSize.cardGap),
            Text(metric, style: DekapType.metric.copyWith(color: c.foreground)),
            for (final line in lines) ...[
              const SizedBox(height: DekapSpace.s1),
              Text(line,
                  style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
            ],
          ],
        ),
      ),
    );
  }
}

class _PromilCard extends StatelessWidget {
  const _PromilCard({required this.data, required this.today});

  final PromilData data;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final day = daysBetween(data.lastPeriodStart, today) % data.cycleLength + 1;
    return _SummaryCard(
      overline: 'SIKLUS SAAT INI',
      metric: 'Hari ke-$day',
      lines: [
        'Haid terakhir ${formatTanggal(data.lastPeriodStart)}',
        'Rata-rata siklus ${data.cycleLength} hari',
      ],
    );
  }
}

class _PregnancyCard extends StatelessWidget {
  const _PregnancyCard({required this.data, required this.today});

  final PregnancyData data;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return _SummaryCard(
      overline: 'USIA KEHAMILAN',
      metric: gestationalAge(data.lmp, today: today).label,
      lines: [
        'HPL ${formatTanggal(data.dueDate)}',
        'Dihitung dari HPHT ${formatTanggal(data.lmp)}'
      ],
    );
  }
}

class _BabyCard extends StatelessWidget {
  const _BabyCard({required this.data, required this.today});

  final BabyData data;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final corrected = data.gestationalWeeks == null
        ? null
        : correctedAge(
            data.birthDate,
            gestationalWeeksAtBirth: data.gestationalWeeks!,
            gestationalDaysAtBirth: data.gestationalDays,
            today: today,
          );
    return _SummaryCard(
      overline: 'USIA BAYI',
      metric: chronologicalAge(data.birthDate, today: today).label,
      lines: [
        if (corrected != null) 'Usia koreksi ${corrected.label}',
        [
          'Lahir ${formatTanggal(data.birthDate)}',
          if (data.gestationalWeeks != null) '${data.gestationalWeeks} minggu',
          formatGram(data.weightGram),
        ].join(' · '),
      ],
    );
  }
}
