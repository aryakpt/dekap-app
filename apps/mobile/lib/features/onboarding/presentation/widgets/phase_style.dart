import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';

class PhaseStyle {
  const PhaseStyle(this.icon, this.tint, this.description,
      {required this.formTitle, required this.formDescription});

  final IconData icon;
  final DekapTint tint;
  final String description;
  final String formTitle;
  final String formDescription;

  static PhaseStyle of(BuildContext context, Phase phase) {
    final d = context.dekapDecor;
    return switch (phase) {
      Phase.promil => PhaseStyle(Icons.calendar_month_rounded, d.clay,
          'Mencatat haid, masa subur, dan asam folat',
          formTitle: 'Ceritakan siklusmu',
          formDescription: 'Dipakai untuk memperkirakan masa subur.'),
      Phase.hamil => PhaseStyle(Icons.pregnant_woman_rounded, d.peach,
          'Memantau usia kehamilan dan perkiraan lahir',
          formTitle: 'Kapan haid terakhirmu?',
          formDescription:
              'Dipakai untuk menghitung usia kehamilan dan perkiraan lahir.'),
      Phase.melahirkan => PhaseStyle(Icons.child_care_rounded, d.sage,
          'Termasuk bayi prematur, kembar, atau adopsi',
          formTitle: 'Kenalkan si kecil',
          formDescription: 'Sesuai catatan saat lahir, misalnya di buku KIA.'),
    };
  }
}
