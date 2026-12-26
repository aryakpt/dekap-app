import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/domain/repositories/schedule_repository.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  const ScheduleRepositoryImpl(this._documents);

  static const appointmentsKey = 'appointments_v1';
  static const settingsKey = 'reminder_settings_v1';

  final DocumentStore _documents;

  @override
  List<Appointment> getAppointments() => [
        for (final item
            in _documents.read(appointmentsKey)?['items'] as List<Object?>? ??
                const [])
          _appointment(item! as Map<String, Object?>)
      ];

  @override
  Future<void> saveAppointments(List<Appointment> appointments) =>
      _documents.write(appointmentsKey, {
        'items': [
          for (final a in appointments)
            {
              'id': a.id,
              'createdAt': a.createdAt.toUtc().toIso8601String(),
              'phase': a.phase.name,
              'at': a.at.toIso8601String(),
              'title': a.title,
              'place': a.place,
              'baby': a.baby,
              'remind': a.remind,
            }
        ]
      });

  @override
  ReminderSettings getSettings() {
    final j = _documents.read(settingsKey);
    if (j == null) return const ReminderSettings();
    final supplements = j['supplements']! as Map<String, Object?>;
    return ReminderSettings(
      supplements: {
        for (final type in SupplementType.values)
          if (supplements[type.name] case final int time) type: time
      },
      immunization: j['immunization'] == true,
      milkExpiry: j['milkExpiry'] == true,
      milkTarget: j['milkTarget'] as int?,
      showDetails: j['showDetails'] == true,
    );
  }

  @override
  Future<void> saveSettings(ReminderSettings settings) =>
      _documents.write(settingsKey, {
        'supplements': {
          for (final MapEntry(:key, :value) in settings.supplements.entries)
            key.name: value
        },
        'immunization': settings.immunization,
        'milkExpiry': settings.milkExpiry,
        'milkTarget': settings.milkTarget,
        'showDetails': settings.showDetails,
      });

  static Appointment _appointment(Map<String, Object?> j) => Appointment(
        id: j['id']! as String,
        createdAt: DateTime.parse(j['createdAt']! as String).toLocal(),
        phase: Phase.values.byName(j['phase']! as String),
        at: DateTime.parse(j['at']! as String),
        title: j['title']! as String,
        place: j['place']! as String,
        baby: j['baby'] as int?,
        remind: j['remind'] == true,
      );
}
