import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Bayi tunggal tanpa nama tidak disebut "Bayi 1".
String nicuBabyName(BabyData data, Baby baby) =>
    data.babyCount == 1 && baby.name.isEmpty ? 'si kecil' : baby.label;

String capitalize(String text) => text[0].toUpperCase() + text.substring(1);

class NicuButton extends ConsumerStatefulWidget {
  const NicuButton(
      {super.key,
      required this.data,
      required this.baby,
      required this.status,
      required this.label,
      this.filled = false});

  final BabyData data;
  final Baby baby;
  final NicuStatus status;
  final String label;
  final bool filled;

  @override
  ConsumerState<NicuButton> createState() => _NicuButtonState();
}

class _NicuButtonState extends ConsumerState<NicuButton> {
  bool _saving = false;

  Future<void> _submit() async {
    final baby = widget.baby;
    if (baby.inNicu && widget.status == NicuStatus.home) {
      final last = widget.data.nicuBabies.length == 1;
      final ok = await confirmAction(
        context,
        title: '${capitalize(nicuBabyName(widget.data, baby))} sudah pulang?',
        body: '${last ? 'Beranda kembali seperti biasa. ' : ''}'
            'Pengingat imunisasi berjalan lagi kalau kamu menyalakannya. '
            'Tanyakan ke rumah sakit imunisasi apa yang sudah diberikan, lalu '
            'catat di tab Jadwal.',
        confirm: 'Ya, sudah pulang',
      );
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    await trySave(
        context,
        () => ref
            .read(profileActionsProvider)
            .setNicu(baby.number, widget.status));
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = _saving ? null : _submit;
    final label = Text(widget.label, textAlign: TextAlign.center);
    return widget.filled
        ? FilledButton(onPressed: onPressed, child: label)
        : OutlinedButton(onPressed: onPressed, child: label);
  }
}

class NicuDischargeButton extends StatelessWidget {
  const NicuDischargeButton(
      {super.key, required this.data, required this.baby});

  final BabyData data;
  final Baby baby;

  @override
  Widget build(BuildContext context) => NicuButton(
        key: Key('nicu-home-${baby.number}'),
        data: data,
        baby: baby,
        status: NicuStatus.home,
        label: data.babyCount == 1
            ? 'Bayi sudah pulang'
            : '${baby.label} sudah pulang',
      );
}

class NicuProfileCard extends StatelessWidget {
  const NicuProfileCard({super.key, required this.data, required this.babies});

  final BabyData data;
  final List<Baby> babies;

  @override
  Widget build(BuildContext context) => DekapSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, baby) in babies.indexed) ...[
              if (i > 0) const SizedBox(height: DekapSpace.s5),
              Text(
                  baby.inNicu
                      ? '${capitalize(nicuBabyName(data, baby))} sedang dirawat '
                          'di NICU atau perina.'
                      : 'Kalau ${nicuBabyName(data, baby)} dirawat di NICU atau '
                          'perina, Beranda bisa menyesuaikan dan pengingat '
                          'imunisasi dijeda.',
                  style: DekapType.bodySm
                      .copyWith(color: context.dekapColors.foreground)),
              const SizedBox(height: DekapSpace.s3),
              if (baby.inNicu)
                NicuDischargeButton(data: data, baby: baby)
              else
                NicuButton(
                    key: Key('nicu-start-${baby.number}'),
                    data: data,
                    baby: baby,
                    status: NicuStatus.inCare,
                    label:
                        '${capitalize(nicuBabyName(data, baby))} sedang dirawat'),
            ],
          ],
        ),
      );
}
