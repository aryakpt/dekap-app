import 'package:dekap/core/notifications/notification_gateway.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/entities/vaccine_dose.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/domain/usecases/immunization_plan.dart';
import 'package:dekap/features/schedule/domain/usecases/plan_reminders.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 6, 1, 9);
final _baby = BabyData(birthDate: DateTime(2026, 5, 1), weightGram: 3000);
final _pregnancy = PregnancyData(lmp: DateTime(2026, 3, 1));

List<AppNotification> _plan(PhaseData data, ReminderSettings settings,
        {List<LogEntry> logs = const [],
        List<Appointment> appointments = const [],
        Map<int, int> targets = const {},
        DateTime? now}) =>
    planReminders(
        now: now ?? _now,
        data: data,
        settings: settings,
        appointments: appointments,
        logs: logs,
        milkTargets: targets);

MilkBag _bag(String id, DateTime at, MilkLocation location, Duration life) =>
    MilkBag(
        id: id, at: at, ml: 100, location: location, expiresAt: at.add(life));

Appointment _appointment(DateTime at, {String id = 'a'}) => Appointment(
    id: id, createdAt: _now, phase: Phase.hamil, at: at, title: 'Kontrol');

void main() {
  test('PRD F-14: ASIP kulkas diingatkan tepat sehari sebelumnya', () {
    final plan = _plan(
        _baby, const ReminderSettings(milkExpiry: true, showDetails: true),
        logs: [
          _bag('m', DateTime(2026, 6, 1, 8), MilkLocation.fridge,
              const Duration(days: 4)),
          _bag('r', DateTime(2026, 6, 1, 8), MilkLocation.room,
              const Duration(hours: 4)),
        ]);
    expect(plan, [
      AppNotification(
          at: DateTime(2026, 6, 1, 11),
          body: 'ASI perah 100 ml kedaluwarsa 1 jam lagi'),
      AppNotification(
          at: DateTime(2026, 6, 4, 8),
          body: 'ASI perah 100 ml kedaluwarsa besok'),
    ]);
  });

  test('PRD F-23: sisa target dikirim jam 21.00, tidak bila tercapai', () {
    const settings = ReminderSettings(milkTarget: 21 * 60, showDetails: true);
    BottleFeed feed(int ml) => BottleFeed(
        id: '$ml',
        at: DateTime(2026, 6, 1, 8),
        baby: 1,
        ml: ml,
        source: MilkSource.formula);
    expect(
        _plan(_baby, settings, logs: [feed(180)], targets: {1: 240}).first,
        AppNotification(
            at: DateTime(2026, 6, 1, 21),
            body: 'Sisa 60 ml dari target minum hari ini'));
    expect(
        _plan(_baby, settings, logs: [feed(240)], targets: {1: 240}).first.at,
        DateTime(2026, 6, 2, 21));
    expect(_plan(_baby, settings), isEmpty);
  });

  test('F-18: H-3 dan H, memakai tanggal lahir, berhenti setelah dicatat', () {
    const settings = ReminderSettings(immunization: true, showDetails: true);
    final plan = _plan(_baby, settings);
    expect(plan.map((n) => n.at).take(2),
        [DateTime(2026, 6, 28, 9), DateTime(2026, 7, 1, 9)]);
    expect(plan.first.body, '3 hari lagi: imunisasi usia 2 bulan');
    final after = _plan(_baby, settings, logs: [
      for (final d in VaccineDose.at(2))
        Immunization(id: d.name, at: _now, baby: 1, dose: d)
    ]);
    expect(after.first.at, DateTime(2026, 7, 29, 9));
    expect(plan.where((n) => n.body.contains('usia 10 bulan')), isEmpty);
  });

  test('imunisasi kembar hanya menyebut bayi yang belum', () {
    final twins = BabyData.of(birthDate: DateTime(2026, 5, 1), babies: const [
      Baby(number: 1, name: 'Arka'),
      Baby(number: 2, name: 'Bima')
    ]);
    final plan = _plan(
        twins, const ReminderSettings(immunization: true, showDetails: true),
        logs: [
          for (final d in VaccineDose.at(2))
            Immunization(id: d.name, at: _now, baby: 1, dose: d)
        ]);
    expect(plan.first.body, '3 hari lagi: imunisasi usia 2 bulan Bima');
    expect(plan[2].body, contains('Arka dan Bima'));
  });

  test('suplemen harian melewati hari ini bila sudah diminum', () {
    const settings =
        ReminderSettings(supplements: {SupplementType.folicAcid: 20 * 60});
    expect(_plan(_pregnancy, settings).first.at, DateTime(2026, 6, 1, 20));
    expect(_plan(_pregnancy, settings), hasLength(supplementDays));
    final taken = _plan(_pregnancy, settings, logs: [
      SupplementIntake(id: 's', at: _now, type: SupplementType.folicAcid)
    ]);
    expect(taken.first.at, DateTime(2026, 6, 2, 20));
  });

  test('pengingat fase lama tidak ikut terkirim', () {
    const all = ReminderSettings(
        supplements: {SupplementType.folicAcid: 480},
        immunization: true,
        milkExpiry: true,
        milkTarget: 1260);
    final recovery = RecoveryData(startedAt: _now, bodyCare: true);
    expect(_plan(recovery, all, targets: {1: 200}), isEmpty);
    expect(
        _plan(
            _baby,
            const ReminderSettings(
                supplements: {SupplementType.folicAcid: 480})),
        isEmpty);
  });

  test('isi umum secara bawaan, satu notifikasi untuk jam yang sama', () {
    final plan = _plan(
        _pregnancy,
        const ReminderSettings(supplements: {
          SupplementType.folicAcid: 1200,
          SupplementType.iron: 1200
        }),
        appointments: [_appointment(DateTime(2026, 6, 10, 9))]);
    expect(plan.map((n) => n.body).toSet(), {genericNotification});
    expect(plan.map((n) => n.at).toSet(), hasLength(plan.length));
  });

  test('janji diingatkan sehari dan 2 jam sebelumnya', () {
    final plan = _plan(_pregnancy, const ReminderSettings(showDetails: true),
        appointments: [_appointment(DateTime(2026, 6, 3, 9))]);
    expect(plan, [
      AppNotification(
          at: DateTime(2026, 6, 2, 9), body: 'Besok pukul 09.00: Kontrol'),
      AppNotification(
          at: DateTime(2026, 6, 3, 7), body: 'Hari ini pukul 09.00: Kontrol'),
    ]);
  });

  test('batas jumlah: janji yang jauh tidak tergeser pengingat harian', () {
    final plan = _plan(
        _pregnancy,
        ReminderSettings(
            showDetails: true,
            supplements: {for (final t in SupplementType.values) t: 1200}),
        appointments: [_appointment(DateTime(2026, 11, 1, 9))]);
    expect(plan, hasLength(maxScheduled));
    expect(plan.last.body, contains('Kontrol'));
  });

  test('status jadwal imunisasi', () {
    final plan = immunizationPlan(DateTime(2026, 4, 1),
        given: [
          Immunization(
              id: 'h', at: _now, baby: 1, dose: VaccineDose.hepatitisB0)
        ],
        today: DateTime(2026, 6, 1));
    expect(plan.take(4).map((v) => v.status), [
      VisitStatus.done,
      VisitStatus.late,
      VisitStatus.due,
      VisitStatus.upcoming
    ]);
    expect(VaccineDose.values, hasLength(21));
  });
}
