import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/emergency_call.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RecoveryHome extends ConsumerWidget {
  const RecoveryHome({super.key, required this.data});

  final RecoveryData data;

  static const _warnings = [
    'Perdarahan yang memenuhi satu pembalut atau lebih dalam 1 jam',
    'Demam 38 °C atau lebih',
    'Nyeri perut bawah yang berat',
    'Cairan dari vagina berbau tidak sedap',
    'Nyeri dada, sesak napas, atau hampir pingsan',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final body = DekapType.body.copyWith(color: c.foreground);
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
            Text(formatTanggalLengkap(ref.watch(todayProvider)),
                style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
            const SizedBox(height: DekapSpace.s1),
            Text('Kami turut berduka',
                style: DekapType.h2.copyWith(color: c.foreground)),
            const SizedBox(height: DekapSpace.s4),
            DekapSurfaceCard(
              child: Text(
                  'Istirahatlah sebanyak yang kamu perlukan. Tidak ada yang '
                  'harus diisi di sini. Catatanmu tersimpan di Kenangan, di '
                  'halaman Profil, dan hanya terbuka kalau kamu membukanya.',
                  style: body),
            ),
            if (data.bodyCare) ...[
              section,
              const SectionHeader('Segera ke dokter kalau ada'),
              gap,
              DekapSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final warning in _warnings)
                      Padding(
                        padding: const EdgeInsets.only(bottom: DekapSpace.s3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.local_hospital_rounded,
                                size: DekapSize.iconSm, color: c.error),
                            const SizedBox(width: DekapSpace.s3),
                            Expanded(child: Text(warning, style: body)),
                          ],
                        ),
                      ),
                    Text(
                        'Sumber: Centers for Disease Control and Prevention '
                        '(Amerika Serikat)',
                        style: DekapType.caption
                            .copyWith(color: c.foregroundMuted)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: DekapSpace.s4),
            const EmergencyCard(),
            section,
            const SectionHeader('Kalau kamu ingin bicara'),
            gap,
            DekapSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                      'Healing119 dari Kementerian Kesehatan menerima telepon '
                      '24 jam dan gratis. Tekan 119, lalu pilih 8. Kamu juga '
                      'bisa membuka healing119.id.',
                      style: body),
                  const SizedBox(height: DekapSpace.s4),
                  OutlinedButton(
                      onPressed: () => openEmergencyDialer(context, ref),
                      child: const Text('Telepon 119, lalu pilih 8')),
                  const SizedBox(height: DekapSpace.s3),
                  Text('Sumber: Kemenkes RI',
                      style:
                          DekapType.caption.copyWith(color: c.foregroundMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
