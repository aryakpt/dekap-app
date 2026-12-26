import 'package:dekap/app/routes.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _notEditable = {
  LogKind.kick,
  LogKind.contraction,
  LogKind.supplement,
  LogKind.milkBag
};

class LogHistory extends ConsumerStatefulWidget {
  const LogHistory({super.key, required this.entries});

  final List<LogEntry> entries;

  @override
  ConsumerState<LogHistory> createState() => _LogHistoryState();
}

class _LogHistoryState extends ConsumerState<LogHistory> {
  static const _page = 20;
  static const _maxGap = Duration(hours: 2);
  int _shown = _page;

  /// Jarak antar kontraksi dihitung dari mulai ke mulai.
  Duration? _gapBefore(int i) {
    if (widget.entries[i] is! Contraction || i + 1 >= widget.entries.length) {
      return null;
    }
    final gap = widget.entries[i].at.difference(widget.entries[i + 1].at);
    return gap > _maxGap ? null : gap;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final entries = widget.entries.take(_shown).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LogSectionTitle('Riwayat'),
        if (entries.isEmpty)
          Text('Belum ada catatan.',
              style: DekapType.body.copyWith(color: c.foregroundMuted)),
        for (final (i, e) in entries.indexed) ...[
          if (i == 0 || !isSameDay(entries[i - 1].at, e.at))
            Padding(
              padding: EdgeInsets.only(
                  top: i == 0 ? 0 : DekapSpace.s4, bottom: DekapSpace.s2),
              child: Text(formatTanggalLengkap(e.at),
                  style: DekapType.label.copyWith(color: c.foregroundMuted)),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: DekapSpace.s2),
            child: _LogTile(e, gap: _gapBefore(i)),
          ),
        ],
        if (widget.entries.length > _shown)
          TextButton(
              onPressed: () => setState(() => _shown += _page),
              child: const Text('Tampilkan lebih banyak')),
      ],
    );
  }
}

class _LogTile extends ConsumerWidget {
  const _LogTile(this.entry, {this.gap});

  final LogEntry entry;
  final Duration? gap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editable = !_notEditable.contains(entry.kind);
    final detail = gap == null
        ? logDetail(entry)
        : 'jarak ${formatDurasi(gap!)} dari sebelumnya';
    final card = DekapSurfaceCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: editable
            ? () => context.push(Routes.logForm(entry.kind.name), extra: entry)
            : null,
        leading: IconBubble(
            icon: logIcon(entry.kind),
            tint: logTint(context, entry.kind),
            size: DekapSize.controlSm),
        title: Text(describeLog(entry)),
        subtitle: Text([formatJam(entry.at), detail].nonNulls.join(' · ')),
        trailing: editable
            ? const Icon(DekapIcons.caretRight)
            : IconButton(
                tooltip: 'Hapus catatan',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => deleteLog(context, ref, entry),
              ),
      ),
    );
    if (!editable) return card;
    return FocusRing(radius: DekapComponentSize.cardRadius, child: card);
  }
}

Future<bool> deleteLog(
    BuildContext context, WidgetRef ref, LogEntry entry) async {
  final ok = await confirmAction(context,
      title: 'Hapus catatan ini?',
      body: '${describeLog(entry)}, ${formatTanggalPendek(entry.at)} '
          'pukul ${formatJam(entry.at)}.',
      confirm: 'Hapus',
      destructive: true);
  if (!ok || !context.mounted) return false;
  return trySave(context,
      () => ref.read(logbookProvider.notifier).apply(delete: [entry.id]),
      failureMessage: 'Data belum terhapus.');
}
