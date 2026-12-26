import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/home/presentation/widgets/tinted_card.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/profile/presentation/widgets/nicu_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class NicuQuestionCard extends StatelessWidget {
  const NicuQuestionCard({super.key, required this.data, required this.baby});

  final BabyData data;
  final Baby baby;

  @override
  Widget build(BuildContext context) => TintedCard(
        title: 'Apakah ${nicuBabyName(data, baby)} masih dirawat di NICU atau '
            'perina?',
        body: 'Kalau ya, Beranda mendahulukan perah ASI, stok ASI, dan metode '
            'kanguru, dan pengingat imunisasi dijeda. Kamu bisa mengubahnya '
            'nanti di Profil.',
        children: [
          NicuButton(
              key: Key('nicu-yes-${baby.number}'),
              data: data,
              baby: baby,
              status: NicuStatus.inCare,
              label: 'Ya, masih dirawat',
              filled: true),
          const SizedBox(height: DekapSpace.s2),
          NicuButton(
              key: Key('nicu-no-${baby.number}'),
              data: data,
              baby: baby,
              status: NicuStatus.home,
              label: 'Tidak'),
        ],
      );
}

class NicuCard extends ConsumerWidget {
  const NicuCard({super.key, required this.data});

  final BabyData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kinds = ref.watch(visibleKindsProvider);
    final babies = data.nicuBabies;
    final names = data.babyCount == 1
        ? nicuBabyName(data, babies.first)
        : babyNames(babies);
    return TintedCard(
      title: '${capitalize(names)} sedang dirawat',
      body: data.allInNicu
          ? 'Pengingat imunisasi dijeda sampai pulang.'
          : 'Pengingat imunisasi $names dijeda sampai pulang.',
      children: [
        if (kinds.contains(LogKind.pumping) ||
            kinds.contains(LogKind.milkBag)) ...[
          ClockBuilder(
              builder: (context, now) => Semantics(
                  container: true,
                  child: Text(
                      [
                        if (kinds.contains(LogKind.pumping))
                          _pumped(
                              ref
                                  .watch(kindLogsProvider(LogKind.pumping))
                                  .cast<Pumping>(),
                              now),
                        if (kinds.contains(LogKind.milkBag))
                          _stock(
                              ref
                                  .watch(kindLogsProvider(LogKind.milkBag))
                                  .cast<MilkBag>(),
                              now),
                      ].join('\n'),
                      style: DekapType.bodyStrong
                          .copyWith(color: context.dekapColors.foreground)))),
          const SizedBox(height: DekapSpace.s4),
        ],
        if (kinds.contains(LogKind.pumping)) ...[
          FilledButton(
              onPressed: () =>
                  context.push(Routes.logKind(LogKind.pumping.name)),
              child: const Text('Catat perah ASI')),
          const SizedBox(height: DekapSpace.s2),
        ],
        for (final (i, baby) in babies.indexed) ...[
          if (i > 0) const SizedBox(height: DekapSpace.s2),
          NicuDischargeButton(data: data, baby: baby),
        ],
      ],
    );
  }

  static String _pumped(List<Pumping> all, DateTime now) {
    final today = all.where((p) => isSameDay(p.at, now));
    return today.isEmpty
        ? 'Perah ASI hari ini belum dicatat'
        : 'Perah ASI hari ini ${today.length} kali, '
            '${today.fold(0, (sum, p) => sum + p.totalMl)} ml';
  }

  static String _stock(List<MilkBag> all, DateTime now) {
    final usable = all.where((b) => b.isStored && !b.isExpired(now));
    if (usable.isEmpty) return 'Belum ada stok ASI perah';
    return 'Stok ${usable.length} kantong, '
        '${usable.fold(0, (sum, b) => sum + b.ml)} ml';
  }
}
