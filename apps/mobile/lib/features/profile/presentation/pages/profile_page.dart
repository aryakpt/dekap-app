import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/emergency_call.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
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
    const gap = SizedBox(height: DekapSpace.s3);
    const section = SizedBox(height: DekapSpace.s8);

    return Scaffold(
      body: DekapBackdrop(
        intensity: 0.6,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
                DekapLayout.gutter(context),
                DekapSpace.s4,
                DekapLayout.gutter(context),
                DekapSpace.s10 + MediaQuery.paddingOf(context).bottom),
            children: [
              Text('Profil', style: DekapType.h1.copyWith(color: c.foreground)),
              const SizedBox(height: DekapSpace.s5),
              FadeSlideIn(child: _PhaseCard(data: profile.data)),
              if (profile.history.isNotEmpty) ...[
                section,
                const _SectionTitle('Riwayat fase'),
                gap,
                _HistoryCard(records: profile.history.reversed.toList()),
              ],
              section,
              const EmergencyCard(),
              section,
              const _SectionTitle('Privasi'),
              gap,
              _PrivacyCard(consent: profile.consent),
              if (kDebugMode) ...[
                section,
                const _SectionTitle('Pengembang'),
                gap,
                const _DeveloperCard(),
              ],
              const SizedBox(height: DekapSpace.s6),
              const DisclaimerBanner(),
            ],
          ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBubble(icon: style.icon, tint: style.tint),
              const SizedBox(width: DekapSpace.s4),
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
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push(Routes.editPhase),
                  child: const Text('Ubah data'),
                ),
              ),
              const SizedBox(width: DekapSpace.s3),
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
                leading:
                    IconBubble(icon: style.icon, tint: style.tint, size: 40),
                title: Text(r.data.phase.label),
                subtitle: Text(
                    '${phaseSummary(r.data)}\nSampai ${formatTanggal(r.endedAt)}'),
              );
            }),
        ],
      );
}

class _PrivacyCard extends ConsumerWidget {
  const _PrivacyCard({required this.consent});

  final Consent consent;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _ListCard(
        children: [
          SwitchListTile(
            key: const Key('profile-analytics'),
            value: consent.analytics,
            onChanged: (allowed) => trySave(
              context,
              () => ref.read(profileActionsProvider).setAnalytics(allowed),
              failureMessage: 'Izin belum berubah.',
            ),
            title: const Text('Bantu kami memperbaiki aplikasi'),
            subtitle: const Text(
                'Opsional · Hanya jenis aktivitas, tanpa isi data kesehatan'),
          ),
          ListTile(
            title: const Text('Izin data kesehatan'),
            subtitle: Text(
                'Disetujui ${formatTanggal(consent.acceptedAt.toLocal())}'),
            trailing: Icon(DekapIcons.shieldCheckFill,
                color: context.dekapColors.success),
          ),
        ],
      );
}

class _DeveloperCard extends ConsumerWidget {
  const _DeveloperCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _ListCard(
        children: [
          ListTile(
            leading: const Icon(DekapIcons.palette),
            title: const Text('Design system'),
            trailing: const Icon(DekapIcons.caretRight),
            onTap: () => context.push(Routes.designSystem),
          ),
          ListTile(
            leading: const Icon(DekapIcons.arrowCounterClockwise),
            title: const Text('Atur ulang onboarding'),
            onTap: () => _reset(context, ref),
          ),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      style: DekapType.h3.copyWith(color: context.dekapColors.foreground));
}
