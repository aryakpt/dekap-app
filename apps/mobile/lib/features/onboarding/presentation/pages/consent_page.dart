import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

class ConsentPage extends ConsumerStatefulWidget {
  const ConsentPage({super.key});

  @override
  ConsumerState<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends ConsumerState<ConsentPage> {
  bool _disclaimer = false;
  bool _healthData = false;
  bool _analytics = false;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final canContinue = _disclaimer && _healthData;

    return OnboardingScaffold(
      progress: 0.25,
      title: 'Sebelum mulai',
      description: 'Mohon baca dan setujui hal berikut.',
      primaryLabel: 'Setuju & lanjut',
      onPrimary: canContinue
          ? () {
              ref
                  .read(onboardingDraftProvider.notifier)
                  .acceptConsent(analytics: _analytics);
              context.push(Routes.phase);
            }
          : null,
      children: [
        Container(
          padding: const EdgeInsets.all(DekapSpace.insetMd),
          decoration: BoxDecoration(
            color: c.surfaceMuted,
            borderRadius:
                const BorderRadius.all(Radius.circular(DekapRadius.card)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('DISCLAIMER MEDIS',
                  style:
                      DekapType.overline.copyWith(color: c.foregroundSubtle)),
              const SizedBox(height: DekapSpace.s2),
              Text(
                'Dekap adalah alat pencatatan dan edukasi, bukan pengganti diagnosis, saran, atau perawatan '
                'dari tenaga kesehatan.',
                style: DekapType.body.copyWith(color: c.foreground),
              ),
              const SizedBox(height: DekapSpace.s3),
              Row(
                children: [
                  Icon(Icons.call_outlined,
                      size: DekapSize.iconSm, color: c.error),
                  const SizedBox(width: DekapSpace.s2),
                  Expanded(
                    child: Text(
                      'Dalam keadaan darurat, hubungi 119 atau faskes terdekat.',
                      style: DekapType.label.copyWith(color: c.foreground),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: DekapSpace.s4),
        CheckboxListTile(
          key: const Key('consent-disclaimer'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _disclaimer,
          onChanged: (v) => setState(() => _disclaimer = v ?? false),
          title: const Text('Saya memahami disclaimer medis di atas'),
          subtitle: const Text('Wajib'),
        ),
        CheckboxListTile(
          key: const Key('consent-health'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _healthData,
          onChanged: (v) => setState(() => _healthData = v ?? false),
          title: const Text(
              'Saya setuju data kesehatan saya dan anak diproses untuk fitur Dekap'),
          subtitle:
              const Text('Wajib · Tidak dijual dan tidak dipakai untuk iklan'),
        ),
        const Divider(),
        SwitchListTile(
          key: const Key('consent-analytics'),
          contentPadding: EdgeInsets.zero,
          value: _analytics,
          onChanged: (v) => setState(() => _analytics = v),
          title: const Text('Bantu kami memperbaiki aplikasi'),
          subtitle: const Text(
              'Opsional · Hanya jenis aktivitas, tanpa isi data kesehatan. Bisa diubah di Pengaturan.'),
        ),
      ],
    );
  }
}
