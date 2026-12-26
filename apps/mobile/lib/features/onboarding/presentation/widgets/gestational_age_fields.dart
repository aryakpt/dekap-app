import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:dekap/features/onboarding/presentation/widgets/field_pair.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class GestationalAgeFields extends StatelessWidget {
  const GestationalAgeFields(
      {super.key,
      required this.weeks,
      required this.days,
      required this.onChanged,
      this.enabled = true});

  final TextEditingController weeks;
  final TextEditingController days;
  final VoidCallback onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => FieldPair(
        secondWidth: DekapSpace.s20 + DekapSpace.s8,
        first: TextFormField(
          key: const Key('ga-weeks'),
          controller: weeks,
          enabled: enabled,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
              label: FieldLabel('Usia kehamilan saat lahir'),
              suffixText: 'minggu'),
          onChanged: (_) => onChanged(),
          validator: enabled ? validateGestationalWeeks : null,
        ),
        second: TextFormField(
          key: const Key('ga-days'),
          controller: days,
          enabled: enabled,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
              labelText: 'Lebih', hintText: '0', suffixText: 'hari'),
          onChanged: (_) => onChanged(),
          validator: enabled ? validateGestationalDays : null,
        ),
      );
}
