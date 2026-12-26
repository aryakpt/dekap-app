import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';

class PhaseStyle {
  const PhaseStyle(this.art, this.tint, this.description,
      {required this.formTitle, required this.formDescription});

  final DekapArt art;
  final DekapTint tint;
  final String description;
  final String formTitle;
  final String formDescription;

  static PhaseStyle of(BuildContext context, Phase phase) {
    final d = context.dekapDecor;
    return switch (phase) {
      Phase.promil => PhaseStyle(
          DekapArt.cycle, d.lilac, 'Mencatat haid, masa subur, dan asam folat',
          formTitle: 'Ceritakan siklusmu',
          formDescription: 'Dipakai untuk memperkirakan masa subur.'),
      Phase.hamil => PhaseStyle(DekapArt.mother, d.butter,
          'Memantau usia kehamilan dan perkiraan lahir',
          formTitle: 'Kapan perkiraan lahirnya?',
          formDescription:
              'Pilih yang kamu punya. Nanti bisa diganti kalau ada hasil USG baru.'),
      Phase.melahirkan => PhaseStyle(
          DekapArt.baby, d.sky, 'Termasuk bayi prematur, kembar, atau adopsi',
          formTitle: 'Kenalkan si kecil',
          formDescription: 'Sesuai catatan saat lahir, misalnya di buku KIA.'),
      Phase.pemulihan => PhaseStyle(DekapArt.neutralFace, d.sky, '',
          formTitle: '', formDescription: ''),
    };
  }
}
