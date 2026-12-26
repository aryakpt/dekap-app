import 'package:material_ui/material_ui.dart';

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
              var initial = field.value ?? initialPickerDate ?? lastDate;
              if (initial.isBefore(firstDate)) initial = firstDate;
              if (initial.isAfter(lastDate)) initial = lastDate;
              final picked = await showDatePicker(
                context: field.context,
                firstDate: firstDate,
                lastDate: lastDate,
                initialDate: initial,
                helpText: label,
              );
              if (picked == null) return;
              field.didChange(picked);
              onChanged(picked);
            }

            return FocusRing(
                radius: DekapComponentSize.inputRadius,
                child: InkWell(
                  onTap: pick,
                  borderRadius: const BorderRadius.all(
                      Radius.circular(DekapComponentSize.inputRadius)),
                  child: InputDecorator(
                    isEmpty: field.value == null,
                    decoration: InputDecoration(
                      label: FieldLabel(label),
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
                ));
          },
        );
}
