import 'package:flutter/material.dart';

import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/design_system/design_system.dart';

class DateField extends FormField<DateTime> {
  DateField({
    super.key,
    required String label,
    String? helper,
    required DateTime firstDate,
    required DateTime lastDate,
    DateTime? initialPickerDate,
    super.initialValue,
    super.validator,
    required ValueChanged<DateTime> onChanged,
  }) : super(
          builder: (field) {
            Future<void> pick() async {
              final picked = await showDatePicker(
                context: field.context,
                firstDate: firstDate,
                lastDate: lastDate,
                initialDate: field.value ?? initialPickerDate ?? lastDate,
                helpText: label,
              );
              if (picked == null) return;
              field.didChange(picked);
              onChanged(picked);
            }

            return InkWell(
              onTap: pick,
              borderRadius: const BorderRadius.all(
                  Radius.circular(DekapComponentSize.inputRadius)),
              child: InputDecorator(
                isEmpty: field.value == null,
                decoration: InputDecoration(
                  labelText: label,
                  hintText: 'Pilih tanggal',
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  helperText: helper,
                  errorText: field.errorText,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                child: field.value == null
                    ? null
                    : Text(formatTanggal(field.value!)),
              ),
            );
          },
        );
}
