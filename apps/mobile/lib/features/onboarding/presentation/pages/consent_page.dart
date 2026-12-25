import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    final d = context.dekapDecor;
    final canContinue = _disclaimer && _healthData;

    return OnboardingScaffold(
      step: 0,
      hero: Align(
        alignment: Alignment.centerLeft,
        child: IconBubble(
            icon: Icons.health_and_safety_rounded,
            tint: d.sage,
            size: 72,
            halo: true),
      ),
      title: 'Sebelum kita mulai',
      description: 'Dekap menemani, tapi tidak menggantikan tenaga kesehatan.',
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
        DekapSurfaceCard(
          elevated: false,
          color: d.clay.background,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dekap adalah alat pencatatan dan edukasi, bukan pengganti diagnosis, saran, atau perawatan dari tenaga kesehatan.',
                style: DekapType.body.copyWith(color: d.clay.foreground),
              ),
              const SizedBox(height: DekapSpace.s4),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: DekapSpace.s3, vertical: DekapSpace.s2),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(DekapRadius.pill)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.call_rounded,
                        size: DekapSize.iconSm, color: c.error),
                    const SizedBox(width: DekapSpace.s2),
                    Flexible(
                      child: Text(
                        'Darurat? Hubungi 119 atau faskes terdekat',
                        style: DekapType.label.copyWith(color: c.foreground),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DekapSpace.s4),
        DekapSurfaceCard(
          padding: const EdgeInsets.symmetric(
              vertical: DekapSpace.s2, horizontal: DekapSpace.s2),
          child: Column(
            children: [
              CheckboxListTile(
                key: const Key('consent-disclaimer'),
                controlAffinity: ListTileControlAffinity.leading,
                value: _disclaimer,
                onChanged: (v) => setState(() => _disclaimer = v ?? false),
                title: const Text('Saya memahami disclaimer medis'),
                subtitle: const Text('Wajib'),
              ),
              Divider(
                  color: c.border,
                  indent: DekapSpace.s4,
                  endIndent: DekapSpace.s4),
              CheckboxListTile(
                key: const Key('consent-health'),
                controlAffinity: ListTileControlAffinity.leading,
                value: _healthData,
                onChanged: (v) => setState(() => _healthData = v ?? false),
                title: const Text(
                    'Data kesehatan saya dan anak boleh diproses untuk fitur Dekap'),
                subtitle: const Text('Wajib · Tidak dijual, tidak untuk iklan'),
              ),
            ],
          ),
        ),
        const SizedBox(height: DekapSpace.s4),
        DekapSurfaceCard(
          padding: const EdgeInsets.symmetric(
              vertical: DekapSpace.s2, horizontal: DekapSpace.s2),
          child: SwitchListTile(
            key: const Key('consent-analytics'),
            value: _analytics,
            onChanged: (v) => setState(() => _analytics = v),
            title: const Text('Bantu kami memperbaiki aplikasi'),
            subtitle: const Text(
                'Opsional · Hanya jenis aktivitas, tanpa isi data kesehatan'),
          ),
        ),
      ],
    );
  }
}
