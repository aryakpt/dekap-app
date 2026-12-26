import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/milk_storage.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MilkPage extends ConsumerWidget {
  const MilkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bags = ref.watch(kindLogsProvider(LogKind.milkBag)).cast<MilkBag>();
    final c = context.dekapColors;
    final inNicu = ref.watch(babiesProvider).any((b) => b.inNicu);
    return LogScaffold(
      title: LogKind.milkBag.label,
      kind: LogKind.milkBag,
      primaryLabel: 'Tambah ASI perah',
      onPrimary: () => context.push(Routes.logForm(LogKind.milkBag.name)),
      children: [
        if (inNicu) ...[
          Text(
              'Untuk ASI yang diantar ke rumah sakit, ikuti aturan simpan dari '
              'rumah sakit. Batasnya bisa lebih pendek daripada di sini.',
              style: DekapType.body.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s4),
        ],
        ClockBuilder(
          builder: (context, now) {
            final usable = bags.where((b) => b.isStored && !b.isExpired(now));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LogSummaryCard(
                  title: 'Siap dipakai',
                  value: '${usable.fold(0, (sum, bag) => sum + bag.ml)} ml',
                  detail: '${usable.length} kantong',
                ),
                for (final location in MilkLocation.values)
                  ..._section(
                      context, location, milkQueue(bags, location), now),
                if (!bags.any((b) => b.isStored)) ...[
                  const SizedBox(height: DekapSpace.s6),
                  Text('Belum ada ASI perah yang disimpan.',
                      style: DekapType.body.copyWith(color: c.foregroundMuted)),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: DekapSpace.s6),
        const DisclaimerBanner(
            text: 'Batas simpan bawaan: suhu ruang 4 jam, kulkas 4 hari, '
                'freezer 6 bulan. ASI yang sudah dicairkan: 24 jam di kulkas '
                'atau 2 jam di suhu ruang, dan jangan dibekukan lagi. Ikuti '
                'anjuran dokter untuk bayi prematur. Sumber: CDC.'),
      ],
    );
  }

  List<Widget> _section(BuildContext context, MilkLocation location,
      List<MilkBag> queue, DateTime now) {
    if (queue.isEmpty) return const [];
    final usable = queue.where((b) => !b.isExpired(now));
    final next = usable.firstOrNull;
    return [
      LogSectionTitle('${location.label} · '
          '${usable.fold(0, (sum, bag) => sum + bag.ml)} ml siap pakai'),
      for (final bag in queue)
        Padding(
          padding: const EdgeInsets.only(bottom: DekapSpace.s3),
          child: _BagCard(bag: bag, now: now, useFirst: identical(bag, next)),
        ),
    ];
  }
}

class _BagCard extends ConsumerWidget {
  const _BagCard(
      {required this.bag, required this.now, required this.useFirst});

  final MilkBag bag;
  final DateTime now;
  final bool useFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final expired = bag.isExpired(now);
    final left = bag.expiresAt.difference(now);
    final soon = !expired &&
        left <=
            (bag.location == MilkLocation.room
                ? const Duration(hours: 1)
                : const Duration(days: 1));
    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${bag.ml} ml',
              style: DekapType.title.copyWith(color: c.foreground)),
          Text(
              'Diperah ${formatTanggalPendek(bag.at)} pukul ${formatJam(bag.at)}'
              '${bag.thawed ? ' · sudah dicairkan' : ''}',
              style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
          Text(
            expired
                ? 'Kedaluwarsa, jangan diberikan'
                : 'Baik sampai ${formatTanggalPendek(bag.expiresAt)} '
                    'pukul ${formatJam(bag.expiresAt)}',
            style: DekapType.label.copyWith(
                color: expired
                    ? c.error
                    : soon
                        ? c.warning
                        : c.foreground),
          ),
          if (useFirst)
            Text('Pakai ini dulu',
                style: DekapType.label.copyWith(color: c.primary)),
          const SizedBox(height: DekapSpace.s2),
          Wrap(
            spacing: DekapSpace.s2,
            runSpacing: DekapSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (!expired)
                OutlinedButton(
                    onPressed: () => _use(context, ref),
                    child: const Text('Pakai')),
              if (milkMoves(bag, now).isNotEmpty)
                TextButton(
                    onPressed: () => _move(context, ref),
                    child: const Text('Pindah')),
              TextButton(
                  style: expired
                      ? DekapButtonStyles.destructiveText(context)
                          .merge(DekapButtonStyles.inline)
                      : DekapButtonStyles.destructiveText(context),
                  onPressed: () => _discard(context, ref),
                  child: const Text('Buang')),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _use(BuildContext context, WidgetRef ref) async {
    final choice = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Pakai ASI perah ${bag.ml} ml?'),
        children: [
          SimpleDialogOption(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Pakai dan catat minum')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Pakai saja')),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
        ],
      ),
    );
    if (choice == null || !context.mounted) return;
    var baby = ref.read(babiesProvider).first.number;
    if (choice && ref.read(babiesProvider).length > 1) {
      final picked = await _pickOneBaby(context, ref);
      if (picked == null || !context.mounted) return;
      baby = picked;
    }
    final at = ref.read(clockProvider)();
    if (bag.isExpired(at)) return;
    await _apply(context, ref, [
      closeMilk(bag, MilkStatus.used, at),
      if (choice)
        BottleFeed(
            id: newLogId(LogKind.bottle),
            at: at,
            baby: baby,
            ml: bag.ml,
            source: MilkSource.expressed),
    ]);
  }

  Future<int?> _pickOneBaby(BuildContext context, WidgetRef ref) =>
      showDialog<int>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Diminum siapa?'),
          children: [
            for (final baby in ref.read(babiesProvider))
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, baby.number),
                  child: Text(baby.label)),
          ],
        ),
      );

  Future<void> _move(BuildContext context, WidgetRef ref) async {
    final to = await showDialog<MilkLocation>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Pindah ke mana?'),
        children: [
          for (final l in milkMoves(bag, now))
            SimpleDialogOption(
                onPressed: () => Navigator.pop(context, l),
                child: Text(l.label)),
        ],
      ),
    );
    if (to == null || !context.mounted) return;
    final at = ref.read(clockProvider)();
    if (!milkMoves(bag, at).contains(to)) return;
    await _apply(context, ref, [moveMilk(bag, to, at)]);
  }

  Future<void> _discard(BuildContext context, WidgetRef ref) async {
    final ok = await confirmAction(context,
        title: 'Buang ASI perah ${bag.ml} ml?',
        body: 'Kantong ini dikeluarkan dari stok.',
        confirm: 'Buang',
        destructive: true);
    if (!ok || !context.mounted) return;
    await _apply(context, ref,
        [closeMilk(bag, MilkStatus.discarded, ref.read(clockProvider)())]);
  }

  Future<void> _apply(
          BuildContext context, WidgetRef ref, List<LogEntry> entries) =>
      trySave(context,
          () => ref.read(logbookProvider.notifier).apply(save: entries));
}
