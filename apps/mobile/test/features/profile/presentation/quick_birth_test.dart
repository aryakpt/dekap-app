import 'package:dekap/app/app.dart';
import 'package:dekap/app/router.dart';
import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/home/presentation/widgets/home_prompts.dart';
import 'package:dekap/features/home/presentation/widgets/tinted_card.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/home_prompts.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_notification_gateway.dart';
import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';
import '../../../support/in_memory_period_store.dart';

final _today = DateTime(2026, 12, 25);

PregnancyData _weeks(int weeks, [int days = 0]) => PregnancyData(
    lmp: DateTime(_today.year, _today.month, _today.day - weeks * 7 - days));

class _App {
  _App(this.tester, this.store);

  final WidgetTester tester;
  final InMemoryDocumentStore store;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(DekapApp)));

  OnboardingProfile get saved => OnboardingProfileModel.fromJson(
      store.read(OnboardingLocalDataSource.storageKey)!);

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> pickDay(String day) async {
    await tap(find.byKey(const Key('date-field')));
    await tap(find.descendant(
        of: find.byType(DatePickerDialog), matching: find.text(day)));
    await tapText('OKE');
  }
}

Future<_App> _pump(WidgetTester tester, PhaseData data,
    {Size size = const Size(1080, 6000), double textScale = 1}) async {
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
      todayProvider.overrideWithValue(_today),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 10)),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return _App(tester, store);
}

void main() {
  testWidgets('tombol tampil sejak minggu ke-20', (tester) async {
    await _pump(tester, _weeks(19, 6));
    expect(find.text('Bayi sudah lahir'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, _weeks(20));
    expect(find.text('Bayi sudah lahir'), findsOneWidget);
  });

  testWidgets('prematur: cukup tanggal, lalu Beranda menanyakan NICU',
      (tester) async {
    final pregnancy = _weeks(30, 2);
    final app = await _pump(tester, pregnancy);
    await app.container
        .read(reminderSettingsProvider.notifier)
        .set(const ReminderSettings(supplements: {SupplementType.iron: 1200}));
    await app.container
        .read(timersProvider.notifier)
        .put(ContractionTimer(startedAt: DateTime(2026, 12, 25, 9)));
    await tester.pumpAndSettle();
    expect(app.container.read(notificationPlanProvider), isNotEmpty);

    await app.tapText('Bayi sudah lahir');
    expect(find.text('30 minggu 2 hari'), findsOneWidget);
    await app.pickDay('23');
    expect(find.text('30 minggu'), findsOneWidget);
    await app.tapText('Simpan');
    expect(find.textContaining('mode prematur'), findsOneWidget);
    await app.tapText('Batal');
    expect(app.saved.phase, Phase.hamil);

    await app.tapText('Simpan');
    await app.tapText('Ya, simpan');
    final baby = app.saved.baby!;
    expect(baby.birthDate, DateTime(2026, 12, 23));
    expect((baby.gestationalWeeks, baby.gestationalDays), (30, 0));
    expect(baby.babies, const [Baby(number: 1)]);
    expect(app.saved.history.single.data, pregnancy);
    expect(find.textContaining('masih dirawat di NICU'), findsOneWidget);
    expect(app.container.read(timersProvider), isEmpty);
    expect(app.container.read(notificationPlanProvider), isEmpty);
  });

  testWidgets('kembar, usia kehamilan diubah, lalu dibatalkan di Profil',
      (tester) async {
    final app = await _pump(tester, _weeks(38));
    await app.tapText('Bayi sudah lahir');
    await app.tapText('Kembar 2');
    await app.tapText('Ubah usia kehamilan');
    await tester.enterText(find.byKey(const Key('ga-weeks')), '19');
    await app.tapText('Simpan');
    expect(find.text('Isi antara 20–44 minggu.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('ga-weeks')), '37');
    await tester.enterText(find.byKey(const Key('ga-days')), '3');
    await app.tapText('Simpan');
    expect(find.textContaining('37 minggu 3 hari, kembar 2.'), findsOneWidget);
    expect(find.textContaining('mode prematur'), findsNothing);
    await app.tapText('Ya, simpan');
    expect(app.saved.baby!.babyCount, 2);
    expect(app.saved.baby!.gestationalWeeks, 37);

    await app.tap(find.byTooltip('Profil'));
    await app.tapText('Kembali ke Hamil');
    await app.tapText('Ya, kembali');
    expect(app.saved.phase, Phase.hamil);
  });

  testWidgets('HPL lewat 7 hari: Beranda bertanya', (tester) async {
    final app = await _pump(tester, _weeks(40, 6));
    expect(find.text('Apakah bayi sudah lahir?'), findsNothing);
    expect(find.text('Bayi sudah lahir'), findsOneWidget);
    await app.container.read(profileActionsProvider).updateData(_weeks(41));
    await tester.pumpAndSettle();
    expect(find.text('Apakah bayi sudah lahir?'), findsOneWidget);
    expect(find.textContaining('sudah lewat 7 hari'), findsOneWidget);
    await app.tapText('Ubah perkiraan lahir');
    expect(find.text('Ubah data'), findsOneWidget);
    await app.tap(find.byTooltip('Kembali'));
    await app.tapText('Bayi sudah lahir');
    await app.tapText('Simpan');
    await app.tapText('Ya, simpan');
    expect(app.saved.phase, Phase.melahirkan);
    expect(find.text('Apakah bayi sudah lahir?'), findsNothing);
  });

  testWidgets('Beranda mengajak mengisi berat lahir sampai terisi',
      (tester) async {
    final app = await _pump(tester, _weeks(39));
    await app.tapText('Bayi sudah lahir');
    await app.tapText('Simpan');
    await app.tapText('Ya, simpan');
    await app.tapText('Isi berat lahir');
    await tester.enterText(find.byKey(const Key('weight')), '3100');
    await app.tapText('Simpan');
    expect(find.text('Halo, apa kabar?'), findsOneWidget);
    expect(find.text('Isi berat lahir'), findsNothing);
  });

  test('ajakan berat lahir: hanya yang kosong, sampai 28 hari', () {
    final data = BabyData.of(
        birthDate: DateTime(2026, 12, 1),
        babies: const [Baby(number: 1, weightGram: 2400), Baby(number: 2)]);
    expect(babiesMissingWeight(data, DateTime(2026, 12, 29)),
        [const Baby(number: 2)]);
    expect(babiesMissingWeight(data, DateTime(2026, 12, 30)), isEmpty);
  });

  for (final (name, data) in [
    ('HPL lewat', _weeks(42)),
    (
      'berat lahir kembar',
      BabyData.of(birthDate: _today, gestationalWeeks: 38, babies: const [
        Baby(number: 1, name: 'Bintang Kecil Pertama'),
        Baby(number: 2, name: 'Mentari Kecil Kedua')
      ])
    ),
  ]) {
    testWidgets('kartu $name muat di 320dp dengan huruf 2x', (tester) async {
      await _pump(tester, data, size: const Size(960, 9000), textScale: 2);
      expect(
          find.byWidgetPredicate(
              (w) => w is TintedCard || w is BirthWeightCard),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('berat lahir bisa dilengkapi nanti di Profil', (tester) async {
    final app = await _pump(tester, _weeks(39));
    await app.tapText('Bayi sudah lahir');
    await app.tapText('Simpan');
    await app.tapText('Ya, simpan');
    await app.tap(find.byTooltip('Profil'));
    expect(find.text('Belum diisi'), findsOneWidget);
    await app.tapText('Ubah data');
    await app.tapText('Simpan');
    expect(app.saved.baby!.babies.single.weightGram, isNull);
    await app.tapText('Ubah data');
    await tester.enterText(find.byKey(const Key('weight')), '3100');
    await app.tapText('Simpan');
    expect(app.saved.baby!.babies.single.weightGram, 3100);
  });

  testWidgets('tanggal terlalu awal meminta usia kehamilan', (tester) async {
    final app = await _pump(tester, _weeks(20, 3));
    await app.tapText('Bayi sudah lahir');
    await app.pickDay('20');
    expect(find.textContaining('tidak bisa dihitung'), findsOneWidget);
    await app.tapText('Simpan');
    expect(find.text('Isi usia kehamilan saat lahir.'), findsOneWidget);
    expect(app.saved.phase, Phase.hamil);
  });

  testWidgets('ada jalan ke Kehamilan berakhir', (tester) async {
    final app = await _pump(tester, _weeks(21));
    await app.tapText('Bayi sudah lahir');
    await app.tapText('Kehamilan berakhir');
    expect(app.container.read(routerProvider).state.matchedLocation,
        Routes.endPhase);
  });

  testWidgets('gagal menyimpan: fase tetap dan bisa dicoba lagi',
      (tester) async {
    final app = await _pump(tester, _weeks(39));
    await app.tapText('Bayi sudah lahir');
    app.store.failing = true;
    await app.tapText('Simpan');
    await app.tapText('Ya, simpan');
    expect(find.textContaining('belum tersimpan'), findsOneWidget);
    expect(app.saved.phase, Phase.hamil);
    app.store.failing = false;
    await app.tapText('Simpan');
    await app.tapText('Ya, simpan');
    expect(app.saved.phase, Phase.melahirkan);
  });

  testWidgets('fase lain tidak bisa membuka form', (tester) async {
    final app = await _pump(
        tester, BabyData(birthDate: DateTime(2026, 12, 1), weightGram: 3000));
    app.container.read(routerProvider).push(Routes.birth);
    await tester.pumpAndSettle();
    expect(find.text('Jumlah bayi'), findsNothing);
  });

  testWidgets('muat di 320dp dengan huruf 2x', (tester) async {
    final app = await _pump(tester, _weeks(30),
        size: const Size(960, 6000), textScale: 2);
    await app.tapText('Bayi sudah lahir');
    await app.tapText('Ubah usia kehamilan');
    expect(tester.takeException(), isNull);
  });
}
