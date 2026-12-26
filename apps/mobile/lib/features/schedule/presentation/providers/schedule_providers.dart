import 'package:dekap/core/notifications/notification_gateway.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:dekap/features/schedule/domain/usecases/immunization_plan.dart';
import 'package:dekap/features/schedule/domain/usecases/plan_reminders.dart';
import 'package:dekap/features/schedule/domain/usecases/profile_appointments.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
    (ref) => ScheduleRepositoryImpl(ref.watch(documentStoreProvider)));

final appointmentsProvider =
    NotifierProvider<AppointmentsNotifier, List<Appointment>>(
        AppointmentsNotifier.new);

class AppointmentsNotifier extends Notifier<List<Appointment>> {
  @override
  List<Appointment> build() =>
      ref.watch(scheduleRepositoryProvider).getAppointments();

  Future<void> put(Appointment appointment) => _save([
        for (final a in state)
          if (a.id != appointment.id) a,
        appointment,
      ]);

  Future<void> remove(Set<String> ids) => _save([
        for (final a in state)
          if (!ids.contains(a.id)) a
      ]);

  /// Jadwal yang ikut tertutup di Kenangan dihapus bersama kenangannya.
  Future<void> removeMemory(List<PhaseRecord> records) async {
    final ids = {
      for (final a in state)
        if (records.any((r) => appointmentInMemory(a, r))) a.id
    };
    if (ids.isNotEmpty) await remove(ids);
  }

  Future<void> _save(List<Appointment> next) async {
    await ref.read(scheduleRepositoryProvider).saveAppointments(next);
    state = next;
  }
}

final activeAppointmentsProvider = Provider<List<Appointment>>((ref) =>
    activeAppointments(
        ref.watch(savedProfileProvider), ref.watch(appointmentsProvider)));

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsNotifier, ReminderSettings>(
        ReminderSettingsNotifier.new);

class ReminderSettingsNotifier extends Notifier<ReminderSettings> {
  @override
  ReminderSettings build() =>
      ref.watch(scheduleRepositoryProvider).getSettings();

  Future<void> set(ReminderSettings settings) async {
    await ref.read(scheduleRepositoryProvider).saveSettings(settings);
    state = settings;
  }
}

final immunizationPlanProvider = Provider<List<ImmunizationVisit>>((ref) {
  final birthDate = ref.watch(savedProfileProvider)?.baby?.birthDate;
  if (birthDate == null) return const [];
  return immunizationPlan(birthDate,
      given: ref
          .watch(kindLogsProvider(LogKind.immunization))
          .cast<Immunization>(),
      today: ref.watch(todayProvider));
});

final birthDoseAdviceProvider = Provider<BirthDoseAdvice>((ref) {
  final selected = ref.watch(selectedBabyProvider);
  return birthDoseAdvice(
      weightGram: ref
          .watch(babiesProvider)
          .where((b) => b.number == selected)
          .firstOrNull
          ?.weightGram,
      premature: ref.watch(savedProfileProvider)?.baby?.isPremature ?? false);
});

/// Target minum dalam ml per nomor bayi.
final milkTargetsProvider = Provider<Map<int, int>>((ref) => {
      for (final MapEntry(:key, :value)
          in ref.watch(careTargetsProvider).entries)
        if (value.dailyMilk(weightGram: ref.watch(babyWeightProvider(key)))
            case final ml?)
          key: ml
    });

final notificationPlanProvider = Provider<List<AppNotification>>((ref) {
  ref.watch(todayProvider);
  return planReminders(
    now: ref.watch(clockProvider)(),
    data: ref.watch(savedProfileProvider)?.data,
    settings: ref.watch(reminderSettingsProvider),
    appointments: ref.watch(activeAppointmentsProvider),
    logs: ref.watch(activeLogsProvider),
    milkTargets: ref.watch(milkTargetsProvider),
  );
});

final notificationsAllowedProvider = FutureProvider<bool>(
    (ref) => ref.watch(notificationGatewayProvider).isAllowed());

/// Bernilai true bila pemasangan pengingat terakhir gagal.
final reminderSyncProvider =
    NotifierProvider<ReminderSync, bool>(ReminderSync.new);

class ReminderSync extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(notificationPlanProvider, (_, next) => _apply(next));
    Future.microtask(refresh);
    return false;
  }

  /// Dipanggil juga saat aplikasi dibuka lagi, karena hari atau zona waktu
  /// bisa sudah berganti.
  Future<void> refresh() => _apply(ref.refresh(notificationPlanProvider));

  Future<void> _apply(List<AppNotification> plan) async {
    try {
      await ref.read(notificationGatewayProvider).replaceAll(plan);
      state = false;
    } catch (_) {
      state = true;
    }
  }
}

Future<void> askNotificationPermission(WidgetRef ref) async {
  try {
    await ref.read(notificationGatewayProvider).requestPermission();
  } catch (_) {
    // Kartu di tab Jadwal menampilkan status izin yang sebenarnya.
  }
  ref.invalidate(notificationsAllowedProvider);
}
