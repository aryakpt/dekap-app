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
    return ClockBuilder(
      builder: (context, now) => Column(
        children: [
          for (final kind in LogKind.values)
            if (kind.phases.contains(phase) && kind != LogKind.bottle)
              Padding(
                padding: const EdgeInsets.only(bottom: DekapSpace.s3),
                child: _HubTile(
                  icon: logIcon(kind),
                  tint: logTint(context, kind),
                  title: kind.label,
                  subtitle: timers.containsKey(kind)
                      ? 'Sedang berjalan'
                      : _latest(ref.watch(kindLogsProvider(kind)), now),
                  attention: needsCare(kind, ref.watch(kindLogsProvider(kind)),
                      now: now, weeks: weeks),
                  onTap: () => context.push(Routes.logKind(kind.name)),
                ),
              ),
          if (phase == Phase.promil)
            _HubTile(
              icon: Icons.checklist_rounded,
              tint: context.dekapDecor.peach,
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
      {required this.icon,
      required this.tint,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.attention = false});

  final IconData icon;
  final DekapTint tint;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool attention;

  @override
  Widget build(BuildContext context) => DekapSurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: DekapSpace.s1),
        child: FocusRing(
            radius: DekapComponentSize.cardRadius,
            child: ListTile(
              onTap: onTap,
              leading:
                  IconBubble(icon: icon, tint: tint, size: DekapSize.controlMd),
              title: Text(title),
              subtitle: attention
                  ? Text.rich(TextSpan(children: [
                      TextSpan(text: '$subtitle\n'),
                      TextSpan(
                          text: 'Perlu perhatian, buka untuk lihat anjuran',
                          style: DekapType.label
                              .copyWith(color: context.dekapColors.error)),
                    ]))
                  : Text(subtitle),
              trailing: attention
                  ? Icon(Icons.error_rounded, color: context.dekapColors.error)
                  : const Icon(DekapIcons.caretRight),
            )),
      );
}
