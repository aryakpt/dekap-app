import 'package:dekap/app/routes.dart';
import 'package:dekap/core/widgets/emergency_call.dart';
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
            size: 56,
            halo: true),
      ),
      title: 'Sebelum kita mulai',
      primaryLabel: 'Setuju & lanjut',
      onPrimary: canContinue
          ? () {
              ref
                  .read(onboardingDraftProvider.notifier)
                  .acceptConsent(analytics: false);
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
                style: DekapType.bodySm.copyWith(color: d.clay.foreground),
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
              FocusRing(
                  child: CheckboxListTile(
                key: const Key('consent-disclaimer'),
                controlAffinity: ListTileControlAffinity.leading,
                value: _disclaimer,
                onChanged: (v) => setState(() => _disclaimer = v ?? false),
                title: Text(
                    'Saya mengerti bahwa Dekap tidak menggantikan dokter atau bidan',
                    style: DekapType.label.copyWith(color: c.foreground)),
                subtitle: const Text('Wajib'),
              )),
              Divider(
                  color: c.border,
                  indent: DekapSpace.s4,
                  endIndent: DekapSpace.s4),
              FocusRing(
                  child: CheckboxListTile(
                key: const Key('consent-health'),
                controlAffinity: ListTileControlAffinity.leading,
                value: _healthData,
                onChanged: (v) => setState(() => _healthData = v ?? false),
                title: Text(
                    'Data kesehatan saya dan anak boleh diproses untuk fitur Dekap',
                    style: DekapType.label.copyWith(color: c.foreground)),
                subtitle: const Text('Wajib · Tidak dijual, tidak untuk iklan'),
              )),
            ],
          ),
        ),
        const SizedBox(height: DekapSpace.s4),
        const EmergencyCard(),
      ],
    );
  }
}
