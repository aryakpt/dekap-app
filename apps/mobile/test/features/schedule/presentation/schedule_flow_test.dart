import 'package:dekap/app/app.dart';
import 'package:dekap/app/router.dart';
import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:dekap/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/domain/usecases/plan_reminders.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_notification_gateway.dart';
import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';
import '../../../support/in_memory_period_store.dart';

final _now = DateTime(2026, 12, 25, 10);
final _pregnancy = PregnancyData(lmp: DateTime(2026, 9, 1));
final _twins = BabyData.of(birthDate: DateTime(2026, 11, 1), babies: const [
  Baby(number: 1, name: 'Arka', weightGram: 2400),
  Baby(number: 2, name: 'Bima', weightGram: 2300),
]);

class _App {
  _App(this.tester, this.documents, this.gateway);

  final WidgetTester tester;
  final InMemoryDocumentStore documents;
  final FakeNotificationGateway gateway;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(DekapApp)));

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> open(String route) async {
    container.read(routerProvider).push(route);
    await tester.pumpAndSettle();
  }

  Future<void> addAppointment(Appointment a) async {
    await container.read(appointmentsProvider.notifier).put(a);
    await tester.pumpAndSettle();
  }
}

Future<_App> _pump(WidgetTester tester, PhaseData data,
    {Size size = const Size(360, 2600), double textScale = 1}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final app = _App(
      tester,
      InMemoryDocumentStore({
        OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
            OnboardingProfile.withData(
                consent: Consent(
                    acceptedAt: DateTime.utc(2026, 8, 1), analytics: false),
                data: data)),
      }),
      FakeNotificationGateway());
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(app.documents),
      periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
      logStoreProvider.overrideWithValue(InMemoryLogStore()),
      notificationGatewayProvider.overrideWithValue(app.gateway),
      todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
      clockProvider.overrideWithValue(() => _now),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return app;
}

Appointment _appointment(Phase phase, {String id = 'a', int? baby}) =>
    Appointment(
        id: id,
        createdAt: _now.subtract(const Duration(hours: 1)),
        phase: phase,
        at: DateTime(2026, 12, 30, 9),
        title: 'Kontrol $id',
        baby: baby);

void main() {
  testWidgets('izin baru diminta saat jadwal pertama disimpan', (tester) async {
    final app = await _pump(tester, _pregnancy);
    await app.tap(find.byTooltip('Jadwal'));
    expect(app.gateway.requests, 0);
    await app.tapText('Tambah jadwal');
    await app.tapText('Simpan');
    expect(app.gateway.requests, 1);
    expect(find.text('Kontrol kehamilan'), findsOneWidget);
    expect(app.gateway.scheduled.map((n) => n.at), [DateTime(2026, 12, 26, 7)]);
    expect(app.gateway.scheduled.single.body, genericNotification);

    await app.tapText('Kontrol kehamilan');
    await app.tapText('Hapus jadwal');
    await app.tapText('Hapus');
    expect(app.gateway.scheduled, isEmpty);
    expect(find.textContaining('Belum ada jadwal'), findsOneWidget);
  });

  testWidgets('izin ditolak dan gagal memasang diberitahukan', (tester) async {
    final app = await _pump(tester, _pregnancy);
    app.gateway.grantOnRequest = false;
    await app.open(Routes.reminders);
    await app.tapText('Asam folat');
    expect(find.text('Buka pengaturan'), findsOneWidget);
    app.gateway
      ..allowed = true
      ..grantOnRequest = true
      ..failing = true;
    app.container.invalidate(notificationsAllowedProvider);
    await app.tapText('Tablet tambah darah');
    expect(find.text('Pengingat belum terpasang di HP ini.'), findsOneWidget);
    app.gateway.failing = false;
    await app.tapText('Coba lagi');
    expect(find.text('Coba lagi'), findsNothing);
    expect(app.gateway.scheduled, isNotEmpty);
  });

  testWidgets('pengingat asam folat berhenti hari ini setelah diminum',
      (tester) async {
    final app = await _pump(tester, _pregnancy);
    await app.container.read(reminderSettingsProvider.notifier).set(
        const ReminderSettings(supplements: {SupplementType.folicAcid: 1200}));
    await app.tap(find.byTooltip('Jadwal'));
    expect(app.gateway.scheduled.first.at, DateTime(2026, 12, 25, 20));
    await app.tapText('Asam folat');
    await app.tap(find.byKey(const Key('take-folicAcid')));
    expect(app.gateway.scheduled.first.at, DateTime(2026, 12, 26, 20));
  });

  testWidgets('kehamilan berakhir menghentikan semua pengingat, bisa batal',
      (tester) async {
    final app = await _pump(tester, _pregnancy);
    await app.container.read(reminderSettingsProvider.notifier).set(
        const ReminderSettings(supplements: {SupplementType.folicAcid: 1200}));
    await app.addAppointment(_appointment(Phase.hamil));
    expect(app.gateway.scheduled, isNotEmpty);
    final actions = app.container.read(profileActionsProvider);
    await actions.endWithLoss();
    await tester.pumpAndSettle();
    expect(app.gateway.scheduled, isEmpty);
    await app.tap(find.byTooltip('Jadwal'));
    expect(find.text('Kontrol a'), findsNothing);
    expect(find.text('Atur pengingat'), findsNothing);

    await actions.undoSwitch();
    await tester.pumpAndSettle();
    expect(app.gateway.scheduled, isNotEmpty);

    await actions.endWithLoss();
    await actions.deleteMemory(
        app.container.read(savedProfileProvider)!.memories.single.loss!);
    expect(app.container.read(appointmentsProvider), isEmpty);
  });

  testWidgets('kehilangan satu bayi hanya menghentikan jadwal bayi itu',
      (tester) async {
    final app = await _pump(tester, _twins);
    await app.addAppointment(_appointment(Phase.melahirkan, id: 'x', baby: 1));
    await app.addAppointment(_appointment(Phase.melahirkan, id: 'y', baby: 2));
    await app.addAppointment(_appointment(Phase.melahirkan, id: 'z'));
    await app.container.read(profileActionsProvider).endWithLoss(babies: {1});
    expect(app.container.read(activeAppointmentsProvider).map((a) => a.id),
        unorderedEquals(['y', 'z']));
    await app.container.read(profileActionsProvider).deleteMemory(
        app.container.read(savedProfileProvider)!.memories.single.loss!);
    expect(app.container.read(appointmentsProvider).map((a) => a.id),
        unorderedEquals(['y', 'z']));
  });

  testWidgets('catat imunisasi untuk bayi yang dipilih', (tester) async {
    final app = await _pump(tester, _twins);
    await app.open(Routes.logKind(LogKind.immunization.name));
    await app.tapText('Bima');
    await app.tap(find.byKey(const Key('record-1')));
    await app.tapText('BCG');
    await tester.enterText(
        find.byKey(const Key('given-place')), 'Posyandu Melati');
    await app.tapText('Simpan');
    final saved = app.container.read(logbookProvider).single as Immunization;
    expect(saved.baby, 2);
    expect(saved.dose.name, 'opv1');
    expect(find.textContaining('Posyandu Melati'), findsOneWidget);
    await app.tap(find.byTooltip('Hapus catatan Polio tetes (OPV) 1'));
    await app.tapText('Hapus');
    expect(app.container.read(logbookProvider), isEmpty);
  });

  testWidgets('ketukan notifikasi membuka Jadwal tanpa membuang isian',
      (tester) async {
    final app = await _pump(tester, _pregnancy);
    await app.open(Routes.appointment);
    app.gateway.tapped.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Nama jadwal'), findsOneWidget);
    app.container.read(routerProvider).pop();
    await tester.pumpAndSettle();
    app.gateway.tapped.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Kontrol dan janji'), findsOneWidget);
  });

  test('jadwal dan pengaturan tersimpan utuh', () async {
    final repo = ScheduleRepositoryImpl(InMemoryDocumentStore());
    expect(repo.getSettings().showDetails, isFalse);
    await repo.saveSettings(const ReminderSettings(
        supplements: {SupplementType.iron: 485},
        immunization: true,
        milkTarget: 1260));
    final settings = repo.getSettings();
    expect(settings.supplements, {SupplementType.iron: 485});
    expect(settings.immunization, isTrue);
    expect(settings.milkExpiry, isFalse);
    expect(settings.milkTarget, 1260);
    await repo.saveAppointments([_appointment(Phase.melahirkan, baby: 2)]);
    final a = repo.getAppointments().single;
    expect((a.at, a.baby, a.phase, a.remind),
        (DateTime(2026, 12, 30, 9), 2, Phase.melahirkan, true));
  });

  testWidgets('semua layar muat di 320dp dengan huruf 2x', (tester) async {
    final app =
        await _pump(tester, _twins, size: const Size(320, 568), textScale: 2);
    app.gateway.allowed = false;
    await app.container
        .read(careTargetsProvider.notifier)
        .set(1, const CareTargets(milkMlPerDay: 240));
    await app.container.read(reminderSettingsProvider.notifier).set(
        const ReminderSettings(
            immunization: true, milkExpiry: true, milkTarget: 1260));
    await app.addAppointment(_appointment(Phase.melahirkan, baby: 1));
    await app.tap(find.byTooltip('Jadwal'));
    for (final route in [
      null,
      Routes.appointment,
      Routes.reminders,
      Routes.logKind(LogKind.immunization.name),
      Routes.immunizationForm(4),
    ]) {
      if (route != null) await app.open(route);
      expect(tester.takeException(), isNull, reason: route);
      await tester.drag(find.byType(ListView).last, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
    }
  });
}
