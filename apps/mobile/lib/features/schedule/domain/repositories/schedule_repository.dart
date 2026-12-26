import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';

abstract interface class ScheduleRepository {
  List<Appointment> getAppointments();

  Future<void> saveAppointments(List<Appointment> appointments);

  ReminderSettings getSettings();

  Future<void> saveSettings(ReminderSettings settings);
}
