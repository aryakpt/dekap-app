import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

Future<TimeOfDay?> pickTime(BuildContext context, TimeOfDay initial) =>
    showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!),
    );

class DateTimeField extends FormField<DateTime> {
  DateTimeField({
    super.key,
    required DateTime super.initialValue,
    required DateTime firstDate,
    required DateTime now,
    DateTime? lastDate,
    String? Function(DateTime value)? validator,
    String timeLabel = 'Jam',
    required ValueChanged<DateTime> onChanged,
  }) : super(
          validator: (value) => validator != null
              ? validator(value!)
              : value!.isAfter(now)
                  ? 'Waktu tidak boleh setelah sekarang.'
                  : value.isBefore(firstDate)
                      ? 'Waktu terlalu lama.'
                      : null,
          builder: (field) {
            final value = field.value!;
            void change(DateTime next) {
              field.didChange(next);
              onChanged(next);
            }

            final last = lastDate ?? now;
            Future<void> pickDate() async {
              final day = await showDatePicker(
                  context: field.context,
                  firstDate: DateUtils.dateOnly(firstDate),
                  lastDate: last,
                  currentDate: now,
                  initialDate: value.isAfter(last)
                      ? last
                      : value.isBefore(firstDate)
                          ? firstDate
                          : value);
              if (day == null) return;
              change(DateTime(
                  day.year, day.month, day.day, value.hour, value.minute));
            }

            Future<void> changeTime() async {
              final time =
                  await pickTime(field.context, TimeOfDay.fromDateTime(value));
              if (time == null) return;
              change(DateTime(
                  value.year, value.month, value.day, time.hour, time.minute));
            }

            Widget box(String key, String label, String text, IconData icon,
                    VoidCallback onTap,
                    {String? error}) =>
                FocusRing(
                    radius: DekapComponentSize.inputRadius,
                    child: InkWell(
                      key: Key(key),
                      onTap: onTap,
                      borderRadius: const BorderRadius.all(
                          Radius.circular(DekapComponentSize.inputRadius)),
                      child: InputDecorator(
                        decoration: InputDecoration(
                            labelText: label,
                            errorText: error,
                            errorMaxLines: 3,
                            suffixIcon: Icon(icon)),
                        child: Text(text),
                      ),
                    ));

            return Column(
              children: [
                box('log-date', 'Tanggal', formatTanggal(value),
                    Icons.calendar_today_outlined, pickDate),
                const SizedBox(height: DekapSpace.s4),
                box('log-time', timeLabel, formatJam(value),
                    Icons.schedule_rounded, changeTime,
                    error: field.errorText),
              ],
            );
          },
        );
}
