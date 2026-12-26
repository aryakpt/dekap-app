import 'package:dekap/app/routes.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LogHub extends ConsumerWidget {
  const LogHub({super.key, required this.phase});

  final Phase phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timers = ref.watch(timersProvider);
    final weeks = ref.watch(gestationalWeeksProvider);
    final birthDate = ref.watch(babyBirthDateProvider);
    final kinds = ref.watch(visibleKindsProvider);
    return ClockBuilder(
      builder: (context, now) => Column(
        children: [
          for (final kind in LogKind.values)
            // Botol dicatat di halaman Menyusui selama masih menyusui.
            if (kinds.contains(kind) &&
                !(kind == LogKind.bottle && kinds.contains(LogKind.nursing)))
              Padding(
                padding: const EdgeInsets.only(bottom: DekapSpace.s3),
                child: _HubTile(
                  art: logArt(kind),
                  tint: logTint(context, kind),
                  title: kind.label,
                  subtitle: timers.containsKey(kind)
                      ? 'Sedang berjalan'
                      : _latest(ref.watch(kindLogsProvider(kind)), now),
                  attention: needsCare(kind, ref.watch(kindLogsProvider(kind)),
                      now: now, weeks: weeks, birthDate: birthDate),
                  onTap: () => context.push(Routes.logKind(kind.name)),
                ),
              ),
          if (phase == Phase.promil)
            _HubTile(
              art: DekapArt.checklist,
              tint: context.dekapDecor.lilac,
              title: 'Persiapan hamil',
              subtitle: '${ref.watch(checklistProvider).length} selesai',
              onTap: () => context.push(Routes.checklist),
            ),
        ],
      ),
    );
  }

  static String _latest(List<LogEntry> entries, DateTime now) {
    if (entries.isEmpty) return 'Belum ada catatan';
    if (entries.first is MilkBag) {
      final stored = entries.cast<MilkBag>().where((b) => b.isStored);
      final usable = stored.where((b) => !b.isExpired(now));
      final expired = stored.length - usable.length;
      return [
        '${usable.length} kantong siap pakai, '
            '${usable.fold(0, (sum, bag) => sum + bag.ml)} ml',
        if (expired > 0) '$expired kedaluwarsa',
      ].join(' · ');
    }
    final e = entries.first;
    return '${describeLog(e)} · ${formatLalu(e.at, now)}';
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile(
      {required this.art,
      required this.tint,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.attention = false});

  final DekapArt art;
  final DekapTint tint;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool attention;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: DekapSurfaceCard(
          onTap: onTap,
          elevated: false,
          color: tint.background,
          padding: const EdgeInsets.fromLTRB(
              DekapSpace.s5, DekapSpace.s4, DekapSpace.s4, DekapSpace.s4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style:
                            DekapType.bodyStrong.copyWith(color: c.foreground)),
                    const SizedBox(height: DekapSpace.half),
                    Text(subtitle,
                        style: DekapType.bodySm
                            .copyWith(color: c.foregroundMuted)),
                    if (attention) ...[
                      const SizedBox(height: DekapSpace.s1),
                      Text.rich(
                        TextSpan(children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(right: DekapSpace.s1),
                              child: Icon(Icons.error_rounded,
                                  size: DekapSize.iconXs,
                                  color: c.onErrorSubtle),
                            ),
                          ),
                          const TextSpan(
                              text:
                                  'Perlu perhatian, buka untuk lihat anjuran'),
                        ]),
                        style: DekapType.label.copyWith(color: c.onErrorSubtle),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: DekapSpace.s3),
              ArtImage(art, size: DekapSize.controlLg),
            ],
          ),
        ),
      ),
    );
  }
}
