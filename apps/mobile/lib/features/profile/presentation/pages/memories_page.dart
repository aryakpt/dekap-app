import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/info_row.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/memory_logs.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:dekap/features/profile/presentation/widgets/phase_details.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MemoriesPage extends ConsumerWidget {
  const MemoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = <DateTime, List<PhaseRecord>>{};
    for (final r
        in ref.watch(savedProfileProvider)?.memories ?? const <PhaseRecord>[]) {
      (groups[r.loss!.closedAt] ??= []).add(r);
    }
    return LogScaffold(
      title: 'Kenangan',
      children: [
        if (groups.isEmpty)
          Text('Tidak ada yang tersimpan di sini.',
              style: DekapType.body
                  .copyWith(color: context.dekapColors.foregroundMuted)),
        for (final records in groups.values.toList().reversed)
          Padding(
            padding: const EdgeInsets.only(bottom: DekapSpace.s4),
            child: _MemoryCard(records: records),
          ),
      ],
    );
  }
}

class _MemoryCard extends ConsumerStatefulWidget {
  const _MemoryCard({required this.records});

  final List<PhaseRecord> records;

  @override
  ConsumerState<_MemoryCard> createState() => _MemoryCardState();
}

class _MemoryCardState extends ConsumerState<_MemoryCard> {
  static const _page = 20;
  int _shown = 0;
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final loss = widget.records.last.loss!;
    final logs = logsOfMemory(ref.watch(logbookProvider), widget.records);
    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (loss.date case final date?)
            InfoRow('Tanggal', formatTanggal(date)),
          if (_unnamed case final baby?) InfoRow('Bayi', baby.label),
          for (final record in widget.records)
            for (final (label, value) in phaseDetails(record.data))
              InfoRow(label, value),
          if (loss.note.isNotEmpty) ...[
            const SizedBox(height: DekapSpace.s3),
            Text(loss.note,
                style: DekapType.body.copyWith(color: c.foreground)),
          ],
          if (_shown > 0) ...[
            const SizedBox(height: DekapSpace.s3),
            for (final e in logs.take(_shown)) _LogLine(e, baby: _nameOf(e)),
          ],
          const SizedBox(height: DekapSpace.s3),
          if (logs.length > _shown)
            TextButton(
                onPressed: () => setState(() => _shown += _page),
                child: Text(_shown == 0
                    ? 'Buka ${logs.length} catatan harian'
                    : 'Tampilkan lebih banyak')),
          TextButton(
              onPressed: () =>
                  context.push(Routes.report, extra: loss.closedAt),
              child: const Text('Simpan sebagai PDF')),
          TextButton(
              style: DekapButtonStyles.destructiveText(context),
              onPressed: _deleting ? null : () => _delete(loss, logs.length),
              child: const Text('Hapus permanen')),
        ],
      ),
    );
  }

  /// Tanpa nama panggilan, nomornya perlu tampil agar tidak tertukar.
  Baby? get _unnamed => switch (widget.records.last) {
        PhaseRecord(
          loss: Loss(siblingsRemain: true),
          data: BabyData(babies: [final baby])
        )
            when baby.name.isEmpty =>
          baby,
        _ => null,
      };

  String? _nameOf(LogEntry entry) => switch (widget.records.last.data) {
        final BabyData data when data.babyCount > 1 && entry.baby != null =>
          data.babyOf(entry.baby!)?.label,
        _ => null,
      };

  Future<void> _delete(Loss loss, int logCount) async {
    final first = await confirmAction(context,
        title: 'Hapus kenangan ini?',
        body: [
          'Yang dihapus: data ini, catatan pribadimu',
          if (logCount > 0) ', dan $logCount catatan harian dari masa itu',
          '. Kalau ragu, biarkan saja tersimpan.',
        ].join(),
        confirm: 'Lanjut',
        cancel: 'Simpan saja');
    if (!first || !mounted) return;
    final second = await confirmAction(context,
        title: 'Hapus permanen?',
        body: 'Setelah dihapus, kenangan ini tidak bisa dikembalikan.',
        confirm: 'Ya, hapus',
        destructive: true);
    if (!second || !mounted) return;
    setState(() => _deleting = true);
    await trySave(
        context, () => ref.read(profileActionsProvider).deleteMemory(loss),
        failureMessage: 'Data belum terhapus semua.');
    if (mounted) setState(() => _deleting = false);
  }
}

class _LogLine extends StatelessWidget {
  const _LogLine(this.entry, {this.baby});

  final LogEntry entry;
  final String? baby;

  @override
  Widget build(BuildContext context) => InfoRow(
      '${formatTanggalPendek(entry.at)}, ${formatJam(entry.at)}',
      [
        if (baby != null) baby,
        '${entry.kind.label}: ${describeLog(entry)}',
      ].join(' · '));
}
