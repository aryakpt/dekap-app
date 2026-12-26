import 'package:dekap/app/app.dart';
import 'package:dekap/app/router.dart';
import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/home/presentation/widgets/quick_action_tile.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_notification_gateway.dart';
import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';
import '../../../support/in_memory_period_store.dart';

BabyData _data(List<Baby> babies, {int weeks = 30, DateTime? ended}) =>
    BabyData.of(
        birthDate: DateTime(2026, 12, 1),
        gestationalWeeks: weeks,
        babies: babies,
        nursingEndedAt: ended);

const _inCare = Baby(number: 1, weightGram: 1350, nicu: NicuStatus.inCare);

class _App {
  _App(this.tester, this.store);

  final WidgetTester tester;
  final InMemoryDocumentStore store;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(DekapApp)));

  BabyData get baby => container.read(savedProfileProvider)!.baby!;

  BabyData get stored => OnboardingProfileModel.fromJson(
          store.read(OnboardingLocalDataSource.storageKey)!)
      .baby!;

  List<String> get quick => [
        for (final t in tester.widgetList<QuickActionTile>(
            find.byType(QuickActionTile, skipOffstage: false)))
          t.label
      ];

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> open(String route) async {
    container.read(routerProvider).push(route);
    await tester.pumpAndSettle();
  }
}

Future<_App> _pump(WidgetTester tester, BabyData data,
    {double textScale = 1, Size size = const Size(1080, 6000)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final store = InMemoryDocumentStore({
    OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
        OnboardingProfile.withData(
            consent: Consent(
                acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
            data: data))
  });
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(store),
      periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
      logStoreProvider.overrideWithValue(InMemoryLogStore()),
      notificationGatewayProvider.overrideWithValue(FakeNotificationGateway()),
      todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 10)),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return _App(tester, store);
}

void main() {
  testWidgets('jawab "Ya": Beranda mendahulukan ASI perah dan KMC',
      (tester) async {
    final app =
        await _pump(tester, _data(const [Baby(number: 1, weightGram: 1350)]));
    expect(app.quick, ['Menyusui', 'Metode kanguru', 'Popok', 'Berat']);
    await app.tap(find.text('Ya, masih dirawat'));

    expect(app.stored.allInNicu, isTrue);
    expect(find.text('Si kecil sedang dirawat'), findsOneWidget);
    expect(
        app.quick, ['Perah ASI', 'Stok ASI perah', 'Metode kanguru', 'Berat']);
    expect(find.text('Imunisasi'), findsNothing);
    expect(find.text('Mengantar ASI perah'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Catat cepat')).dy,
        lessThan(tester.getTopLeft(find.text('Desember 2026')).dy));
  });

  testWidgets('jawab "Tidak": Beranda biasa dan tidak ditanya lagi',
      (tester) async {
    final app =
        await _pump(tester, _data(const [Baby(number: 1, weightGram: 1350)]));
    await app.tap(find.text('Tidak'));
    expect(app.stored.babies.single.nicu, NicuStatus.home);
    expect(find.textContaining('masih dirawat'), findsNothing);
    expect(app.quick.first, 'Menyusui');
  });

  testWidgets('kartu merangkum perah hari ini dan stok yang masih baik',
      (tester) async {
    final app = await _pump(tester, _data(const [_inCare]));
    expect(
        find.text('Perah ASI hari ini belum dicatat\nBelum ada stok ASI perah'),
        findsOneWidget);
    MilkBag bag(String id, DateTime until) => MilkBag(
        id: id,
        at: DateTime(2026, 12, 24),
        ml: 60,
        location: MilkLocation.fridge,
        expiresAt: until);
    await app.container.read(logbookProvider.notifier).apply(save: [
      Pumping(id: 'a', at: DateTime(2026, 12, 25, 6), leftMl: 40, rightMl: 30),
      Pumping(id: 'b', at: DateTime(2026, 12, 25, 9), leftMl: 20, rightMl: 30),
      Pumping(id: 'c', at: DateTime(2026, 12, 24, 9), leftMl: 90, rightMl: 90),
      bag('d', DateTime(2026, 12, 28)),
      bag('e', DateTime(2026, 12, 25, 9)),
    ]);
    await tester.pumpAndSettle();
    expect(
        find.text('Perah ASI hari ini 2 kali, 120 ml\nStok 1 kantong, 60 ml'),
        findsOneWidget);
  });

  testWidgets('pulang: perlu konfirmasi, lalu pengingat imunisasi aktif lagi',
      (tester) async {
    final app = await _pump(tester, _data(const [_inCare]));
    await app.container
        .read(reminderSettingsProvider.notifier)
        .set(const ReminderSettings(immunization: true));
    expect(app.container.read(notificationPlanProvider), isEmpty);

    await app.tap(find.text('Bayi sudah pulang'));
    expect(find.text('Si kecil sudah pulang?'), findsOneWidget);
    await app.tap(find.text('Batal'));
    expect(app.baby.allInNicu, isTrue);

    await app.tap(find.text('Bayi sudah pulang'));
    await app.tap(find.text('Ya, sudah pulang'));
    expect(app.stored.babies.single.nicu, NicuStatus.home);
    expect(app.quick.first, 'Menyusui');
    expect(app.container.read(notificationPlanProvider), isNotEmpty);
  });

  testWidgets('kembar: satu pulang lebih dulu, saudaranya tetap dirawat',
      (tester) async {
    final app = await _pump(
        tester,
        _data(const [
          Baby(number: 1, name: 'Arka', nicu: NicuStatus.inCare),
          Baby(number: 2, name: 'Bima', nicu: NicuStatus.inCare),
        ]));
    expect(find.text('Arka dan Bima sedang dirawat'), findsOneWidget);
    await app.container
        .read(reminderSettingsProvider.notifier)
        .set(const ReminderSettings(immunization: true, showDetails: true));

    await app.tap(find.text('Arka sudah pulang'));
    expect(find.textContaining('Beranda kembali'), findsNothing);
    await app.tap(find.text('Ya, sudah pulang'));

    expect(find.text('Bima sedang dirawat'), findsOneWidget);
    expect(app.quick.first, 'Menyusui');
    final bodies =
        app.container.read(notificationPlanProvider).map((n) => n.body);
    expect(bodies, isNotEmpty);
    expect(
        bodies.every((b) => b.contains('Arka') && !b.contains('Bima')), isTrue);
  });

  testWidgets('selesai menyusui: kartu tidak mengajak perah ASI',
      (tester) async {
    final app = await _pump(
        tester, _data(const [_inCare], ended: DateTime(2026, 12, 20)));
    expect(find.text('Catat perah ASI'), findsNothing);
    expect(find.text('Mengantar ASI perah'), findsNothing);
    expect(app.quick, ['Metode kanguru', 'Berat']);
  });

  testWidgets('Profil: bayi cukup bulan juga bisa ditandai dirawat',
      (tester) async {
    final app = await _pump(
        tester, _data(const [Baby(number: 1, weightGram: 3000)], weeks: 39));
    expect(find.textContaining('masih dirawat'), findsNothing);
    await app.tap(find.byTooltip('Profil'));
    await app.tap(find.text('Si kecil sedang dirawat'));
    expect(app.stored.allInNicu, isTrue);
    expect(find.text('Bayi sudah pulang'), findsOneWidget);
  });

  testWidgets('ubah data bayi tidak menghapus status perawatan',
      (tester) async {
    final app = await _pump(tester, _data(const [_inCare]));
    await app.open(Routes.editPhase);
    await tester.enterText(find.byKey(const Key('weight')), '1400');
    await app.tap(find.text('Simpan'));
    if (find.text('Sudah benar').evaluate().isNotEmpty) {
      await app.tap(find.text('Sudah benar'));
    }
    expect(app.stored.babies.single.weightGram, 1400);
    expect(app.stored.allInNicu, isTrue);
  });

  testWidgets('Jadwal, Imunisasi, dan Stok ASI menjelaskan jedanya',
      (tester) async {
    final app = await _pump(tester, _data(const [_inCare]));
    await app.tap(find.byTooltip('Jadwal'));
    expect(find.textContaining('dijeda selama dirawat'), findsOneWidget);
    await app.open(Routes.logKind(LogKind.immunization.name));
    expect(find.textContaining('dijeda selama dirawat'), findsOneWidget);
    expect(find.textContaining('imunisasi kejar'), findsNothing);
    await app.open(Routes.logKind(LogKind.milkBag.name));
    expect(find.textContaining('ikuti aturan simpan'), findsOneWidget);
    await app.open(Routes.reminders);
    expect(find.textContaining('Dijeda untuk bayi'), findsOneWidget);
  });

  testWidgets('layar kecil dengan teks besar tidak terpotong', (tester) async {
    for (final nicu in [null, NicuStatus.inCare]) {
      await _pump(
          tester,
          _data([
            Baby(number: 1, name: 'Muhammad Arkananta Pradipta', nicu: nicu),
            Baby(number: 2, nicu: nicu),
          ]),
          textScale: 2,
          size: const Size(960, 9000));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
