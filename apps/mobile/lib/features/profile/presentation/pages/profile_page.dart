import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/emergency_call.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/onboarding/domain/usecases/nicu_policy.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:dekap/features/profile/presentation/widgets/nicu_actions.dart';
import 'package:dekap/features/profile/presentation/widgets/phase_details.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(savedProfileProvider);
    if (profile == null) return const Scaffold();
    final c = context.dekapColors;
    final history = [
      for (final r in profile.history.reversed)
        if (!r.isMemory) r
    ];
    const gap = SizedBox(height: DekapSpace.s3);
    const section = SizedBox(height: DekapSpace.s8);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              DekapLayout.gutter(context),
              DekapSpace.s4,
              DekapLayout.gutter(context),
              DekapSpace.s10 + MediaQuery.paddingOf(context).bottom),
          children: [
            Text('Profil', style: DekapType.h2.copyWith(color: c.foreground)),
            const SizedBox(height: DekapSpace.s5),
            FadeSlideIn(child: _PhaseCard(data: profile.data)),
            if (profile.undo case final undo?
                when undo.isAvailable(ref.watch(todayProvider))) ...[
              const SizedBox(height: DekapSpace.s4),
              _UndoCard(current: profile.data, undo: undo),
            ],
            if (profile.baby case final baby?
                when needsCorrectedAgeDecision(
                    baby, ref.watch(todayProvider))) ...[
              section,
              const _CorrectedAgeCard(),
            ],
            if (profile.baby case final baby?
                when baby.nicuBabies.isNotEmpty ||
                    canStartNicu(baby, ref.watch(todayProvider))) ...[
              section,
              const SectionHeader('Perawatan di rumah sakit'),
              gap,
              NicuProfileCard(
                  data: baby,
                  babies: canStartNicu(baby, ref.watch(todayProvider))
                      ? baby.babies
                      : baby.nicuBabies),
            ],
            if (profile.baby case final baby?) ...[
              section,
              const SectionHeader('Menyusui'),
              gap,
              _NursingCard(endedAt: baby.nursingEndedAt),
            ],
            if (profile.pregnancy case final pregnancy?
                when pregnancy.changes.isNotEmpty) ...[
              section,
              const SectionHeader('Riwayat perkiraan lahir'),
              gap,
              _DueDateHistoryCard(changes: pregnancy.changes.reversed.toList()),
            ],
            if (history.isNotEmpty) ...[
              section,
              const SectionHeader('Riwayat fase'),
              gap,
              _HistoryCard(records: history),
            ],
            section,
            const SectionHeader('Laporan'),
            gap,
            const _ReportCard(),
            section,
            const EmergencyCard(),
            section,
            const SectionHeader('Privasi'),
            gap,
            _PrivacyCard(
                consent: profile.consent,
                hasMemories: profile.memories.isNotEmpty),
            if (kDebugMode) ...[
              section,
              const SectionHeader('Pengembang'),
              gap,
              const _DeveloperCard(),
            ],
            const SizedBox(height: DekapSpace.s6),
            const DisclaimerBanner(),
          ],
        ),
      ),
    );
  }
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({required this.data});

  final PhaseData data;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final style = PhaseStyle.of(context, data.phase);
    return DekapSurfaceCard(
      elevated: false,
      color: style.tint.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fase saat ini',
                        style: DekapType.bodySm
                            .copyWith(color: c.foregroundMuted)),
                    Text(data.phase.label,
                        style: DekapType.h3.copyWith(color: c.foreground)),
                  ],
                ),
              ),
              if (data is! RecoveryData) ...[
                const SizedBox(width: DekapSpace.s3),
                ArtImage(style.art, size: DekapSize.artLg),
              ],
            ],
          ),
          const SizedBox(height: DekapSpace.s4),
          for (final (label, value) in phaseDetails(data))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: DekapSpace.s2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(label,
                        style: DekapType.bodySm
                            .copyWith(color: c.foregroundMuted)),
                  ),
                  const SizedBox(width: DekapSpace.s3),
                  Expanded(
                    child: Text(value,
                        textAlign: TextAlign.end,
                        style: DekapType.label.copyWith(color: c.foreground)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: DekapSpace.s4),
          IntrinsicHeight(
              child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (data is! RecoveryData) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push(Routes.editPhase),
                    child: const Text('Ubah data'),
                  ),
                ),
                const SizedBox(width: DekapSpace.s3),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: () => context.push(Routes.switchPhase),
                  child: const Text('Ganti fase'),
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }
}

class _UndoCard extends ConsumerStatefulWidget {
  const _UndoCard({required this.current, required this.undo});

  final PhaseData current;
  final PhaseUndo undo;

  @override
  ConsumerState<_UndoCard> createState() => _UndoCardState();
}

class _UndoCardState extends ConsumerState<_UndoCard> {
  bool _saving = false;

  String get _previous => widget.undo.data.phase.label;

  /// Kosong bila yang dibatalkan adalah pergantian fase.
  String get _closedBabies => switch ((widget.current, widget.undo.data)) {
        (final BabyData now, final BabyData before) =>
          babyNames(before.babies.where((b) => now.babyOf(b.number) == null)),
        _ => '',
      };

  Future<void> _undo() async {
    final current = widget.current;
    final babies = _closedBabies;
    final ok = await confirmAction(
      context,
      title: babies.isEmpty
          ? 'Kembali ke fase $_previous?'
          : 'Kembalikan catatan $babies?',
      body: babies.isNotEmpty
          ? 'Catatan $babies akan tampil lagi di Beranda. Tanggal dan catatan '
              'pribadi yang kamu isi saat menutupnya akan dihapus.'
          : current is RecoveryData
              ? 'Info fase $_previous akan tampil lagi di Beranda. Tanggal dan '
                  'catatan pribadi yang kamu isi saat menutupnya akan dihapus.'
              : 'Data fase ${current.phase.label} yang baru kamu isi akan dihapus. '
                  'Catatan harian tetap tersimpan.',
      confirm: babies.isEmpty ? 'Ya, kembali' : 'Ya, kembalikan',
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    await trySave(context, () => ref.read(profileActionsProvider).undoSwitch());
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) => DekapSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
                _closedBabies.isEmpty
                    ? 'Salah ganti fase? Kamu bisa kembali ke $_previous sampai '
                        '${formatTanggal(widget.undo.lastDay)}.'
                    : 'Salah menutup catatan $_closedBabies? Kamu bisa '
                        'mengembalikannya sampai '
                        '${formatTanggal(widget.undo.lastDay)}.',
                style: DekapType.bodySm
                    .copyWith(color: context.dekapColors.foreground)),
            const SizedBox(height: DekapSpace.s3),
            OutlinedButton(
                onPressed: _saving ? null : _undo,
                child: Text(_closedBabies.isEmpty
                    ? 'Kembali ke $_previous'
                    : 'Kembalikan catatan $_closedBabies')),
          ],
        ),
      );
}

class _NursingCard extends ConsumerStatefulWidget {
  const _NursingCard({required this.endedAt});

  final DateTime? endedAt;

  @override
  ConsumerState<_NursingCard> createState() => _NursingCardState();
}

class _NursingCardState extends ConsumerState<_NursingCard> {
  bool _saving = false;

  Future<void> _set(bool ended) async {
    if (ended) {
      final ok = await confirmAction(
        context,
        title: 'Selesai menyusui?',
        body: 'Menyusui dan perah ASI tidak tampil lagi di Beranda dan Catat. '
            'Catatannya tetap tersimpan. Stok ASI perah tetap tampil sampai '
            'habis, dan minum dari botol tetap bisa dicatat.',
        confirm: 'Ya, selesai',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    await trySave(
        context, () => ref.read(profileActionsProvider).setNursingEnded(ended));
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final endedAt = widget.endedAt;
    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
              endedAt == null
                  ? 'Kalau sudah tidak menyusui, Dekap bisa menyembunyikan '
                      'catatan menyusui dan perah ASI.'
                  : 'Selesai menyusui sejak ${formatTanggal(endedAt)}.',
              style: DekapType.bodySm
                  .copyWith(color: context.dekapColors.foreground)),
          const SizedBox(height: DekapSpace.s3),
          OutlinedButton(
              onPressed: _saving ? null : () => _set(endedAt == null),
              child: Text(endedAt == null
                  ? 'Selesai menyusui'
                  : 'Mulai menyusui lagi')),
        ],
      ),
    );
  }
}

class _DueDateHistoryCard extends StatelessWidget {
  const _DueDateHistoryCard({required this.changes});

  final List<DueDateChange> changes;

  @override
  Widget build(BuildContext context) => _ListCard(
        children: [
          for (final change in changes)
            ListTile(
              title: Text(formatTanggal(change.previous.dueDate)),
              subtitle: Text('${basisLabel(change.previous)}\n'
                  'Diganti ${formatTanggal(change.changedAt)}'),
            ),
        ],
      );
}

class _CorrectedAgeCard extends ConsumerStatefulWidget {
  const _CorrectedAgeCard();

  @override
  ConsumerState<_CorrectedAgeCard> createState() => _CorrectedAgeCardState();
}

class _CorrectedAgeCardState extends ConsumerState<_CorrectedAgeCard> {
  bool _saving = false;

  Future<void> _choose(bool keep) async {
    setState(() => _saving = true);
    await trySave(
        context, () => ref.read(profileActionsProvider).keepCorrectedAge(keep));
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return DekapSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Si kecil sudah 2 tahun',
              style: DekapType.title.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s2),
          Text(
            'Usia koreksi umumnya dipakai sampai usia 2 tahun. Sekarang Dekap '
            'memakai usia sejak lahir. Kalau dokter menyarankan usia koreksi '
            'dilanjutkan, kamu bisa tetap menampilkannya. '
            'Sumber: American Academy of Pediatrics.',
            style: DekapType.bodySm.copyWith(color: c.foregroundMuted),
          ),
          const SizedBox(height: DekapSpace.s4),
          FilledButton(
              onPressed: _saving ? null : () => _choose(false),
              child: const Text('Pakai usia sejak lahir')),
          const SizedBox(height: DekapSpace.s2),
          OutlinedButton(
              onPressed: _saving ? null : () => _choose(true),
              child: const Text('Tetap tampilkan usia koreksi')),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.records});

  final List<PhaseRecord> records;

  @override
  Widget build(BuildContext context) => _ListCard(
        children: [
          for (final r in records)
            Builder(builder: (context) {
              final style = PhaseStyle.of(context, r.data.phase);
              return ListTile(
                leading: ArtBubble(style.art, color: style.tint.background),
                title: Text(r.data.phase.label),
                subtitle: Text(
                    '${phaseSummary(r.data)}\nSampai ${formatTanggal(r.endedAt)}'),
              );
            }),
        ],
      );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard();

  @override
  Widget build(BuildContext context) => _ListCard(children: [
        FocusRing(
            child: ListTile(
          title: const Text('Buat PDF catatan'),
          subtitle: const Text('Untuk dibawa ke dokter atau bidan'),
          trailing: const Icon(DekapIcons.caretRight),
          onTap: () => context.push(Routes.report),
        )),
      ]);
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard({required this.consent, required this.hasMemories});

  final Consent consent;
  final bool hasMemories;

  @override
  Widget build(BuildContext context) => _ListCard(
        children: [
          ListTile(
            title: const Text('Izin data kesehatan'),
            subtitle: Text(
                'Disetujui ${formatTanggal(consent.acceptedAt.toLocal())}'),
            trailing: Icon(DekapIcons.shieldCheckFill,
                color: context.dekapColors.success),
          ),
          if (hasMemories)
            FocusRing(
                child: ListTile(
              title: const Text('Kenangan'),
              subtitle: const Text('Disimpan terpisah dari riwayat'),
              trailing: const Icon(DekapIcons.caretRight),
              onTap: () => context.push(Routes.memories),
            )),
          FocusRing(
              child: ListTile(
            title: Text('Hapus semua data',
                style: TextStyle(color: context.dekapColors.error)),
            subtitle: const Text('Hapus permanen dari HP ini'),
            trailing: const Icon(DekapIcons.caretRight),
            onTap: () => context.push(Routes.deleteData),
          )),
        ],
      );
}

class _DeveloperCard extends ConsumerWidget {
  const _DeveloperCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _ListCard(
        children: [
          FocusRing(
              child: ListTile(
            leading: const Icon(DekapIcons.palette),
            title: const Text('Design system'),
            trailing: const Icon(DekapIcons.caretRight),
            onTap: () => context.push(Routes.designSystem),
          )),
          FocusRing(
              child: ListTile(
            leading: const Icon(DekapIcons.arrowCounterClockwise),
            title: const Text('Atur ulang onboarding'),
            onTap: () => _reset(context, ref),
          )),
        ],
      );

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Atur ulang onboarding?'),
        content: const Text(
            'Data fase, catatan haid, catatan harian, dan riwayat di HP ini akan dihapus dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              style: DekapButtonStyles.destructive(context),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus & ulang')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final erased = await trySave(
      context,
      () async {
        await ref.read(logbookProvider.notifier).clear();
        await ref.read(loggedPeriodsProvider.notifier).clear();
        await ref.read(savedProfileProvider.notifier).reset();
      },
      failureMessage: 'Data belum terhapus.',
    );
    if (erased && context.mounted) context.go(Routes.welcome);
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DekapSurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: DekapSpace.s2),
        child: Column(
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                Divider(
                    color: context.dekapColors.border,
                    indent: DekapSpace.s4,
                    endIndent: DekapSpace.s4),
              child,
            ],
          ],
        ),
      );
}
