import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter/material.dart';

class PhaseStyle {
  const PhaseStyle(this.icon, this.tint, this.description);

  final IconData icon;
  final DekapTint tint;
  final String description;

  static PhaseStyle of(BuildContext context, Phase phase) {
    final d = context.dekapDecor;
    return switch (phase) {
      Phase.promil => PhaseStyle(Icons.favorite_rounded, d.clay,
          'Mencatat haid, masa subur, dan asam folat'),
      Phase.hamil => PhaseStyle(Icons.pregnant_woman_rounded, d.peach,
          'Memantau usia kehamilan dan HPL'),
      Phase.melahirkan => PhaseStyle(Icons.child_care_rounded, d.sage,
          'Termasuk bayi prematur, kembar, atau adopsi'),
    };
  }
}
