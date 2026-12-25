import 'package:dekap/app/app.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';
import '../../../support/in_memory_period_store.dart';

final today = DateTime(2026, 12, 23);

Future<InMemoryDocumentStore> _pumpApp(WidgetTester tester,
    [Map<String, Map<String, Object?>> initial = const {}]) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final store = InMemoryDocumentStore(initial);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentStoreProvider.overrideWithValue(store),
        periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
        logStoreProvider.overrideWithValue(InMemoryLogStore()),
        todayProvider.overrideWithValue(today),
      ],
      child: const DekapApp(),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _acceptConsentAndPick(WidgetTester tester, String phase) async {
  await _tap(tester, find.text('Mulai'));
  await _tap(tester, find.byKey(const Key('consent-disclaimer')));
  await _tap(tester, find.byKey(const Key('consent-health')));
  await _tap(tester, find.text('Setuju & lanjut'));
  await _tap(tester, find.text(phase));
  await _tap(tester, find.text('Lanjut'));
}

Future<void> _pickDefaultDate(WidgetTester tester) async {
  await _tap(tester, find.byKey(const Key('date-field')));
  await _tap(tester, find.text('OKE'));
}

FilledButton _button(WidgetTester tester, String label) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

void main() {
  testWidgets(
      'tombol lanjut terkunci sampai disclaimer dan consent data kesehatan dicentang',
      (tester) async {
    await _pumpApp(tester);
    await _tap(tester, find.text('Mulai'));

    expect(_button(tester, 'Setuju & lanjut').onPressed, isNull);
    await _tap(tester, find.byKey(const Key('consent-disclaimer')));
    expect(_button(tester, 'Setuju & lanjut').onPressed, isNull);
    await _tap(tester, find.byKey(const Key('consent-analytics')));
    expect(_button(tester, 'Setuju & lanjut').onPressed, isNull);
    await _tap(tester, find.byKey(const Key('consent-health')));
    expect(_button(tester, 'Setuju & lanjut').onPressed, isNotNull);
  });

  testWidgets(
      'fase hamil: isi HPHT lalu Beranda menampilkan usia kehamilan dan HPL',
      (tester) async {
    final store = await _pumpApp(tester);
    await _acceptConsentAndPick(tester, 'Hamil');

    await _tap(tester, find.text('Simpan & lanjut'));
    expect(find.text('Pilih tanggal.'), findsOneWidget);

    await _pickDefaultDate(tester);
    await _tap(tester, find.text('Simpan & lanjut'));

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('MINGGU'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.textContaining('Perkiraan lahir '), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Perkiraan, bukan diagnosis'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Perkiraan, bukan diagnosis'), findsOneWidget);

    final saved = OnboardingProfileModel.fromJson(
      store.read(OnboardingLocalDataSource.storageKey)!,
    );
    expect(saved.phase, Phase.hamil);
    expect(saved.consent.analytics, isFalse);
  });

  testWidgets(
      'bayi lahir 30 minggu masuk layar mode prematur lalu Beranda menampilkan usia koreksi',
      (tester) async {
    await _pumpApp(tester);
    await _acceptConsentAndPick(tester, 'Sudah melahirkan');

    await _pickDefaultDate(tester);
    await tester.enterText(find.byKey(const Key('ga-weeks')), '30');
    await tester.enterText(find.byKey(const Key('weight')), '1350');
    await _tap(tester, find.text('Simpan & lanjut'));

    expect(find.text('Si kecil tumbuh sesuai waktunya'), findsOneWidget);
    expect(find.text('USIA KOREKSI'), findsOneWidget);

    await _tap(tester, find.text('Mengerti, lanjut'));
    expect(find.text('USIA SEJAK LAHIR'), findsOneWidget);
    expect(find.textContaining('Usia koreksi'), findsOneWidget);
  });

  testWidgets(
      'BB lahir tidak wajar meminta konfirmasi tapi tetap bisa disimpan',
      (tester) async {
    await _pumpApp(tester);
    await _acceptConsentAndPick(tester, 'Sudah melahirkan');

    await _pickDefaultDate(tester);
    await tester.enterText(find.byKey(const Key('ga-weeks')), '39');
    await tester.enterText(find.byKey(const Key('weight')), '7000');
    await _tap(tester, find.text('Simpan & lanjut'));

    expect(find.text('Apakah data ini benar?'), findsOneWidget);
    await _tap(tester, find.text('Sudah benar'));

    expect(find.text('USIA SEJAK LAHIR'), findsOneWidget);
    expect(find.textContaining('Usia koreksi'), findsNothing);
    expect(find.textContaining('7.000 g'), findsOneWidget);
  });

  testWidgets('profil tersimpan membuat aplikasi langsung membuka Beranda',
      (tester) async {
    final profile = OnboardingProfile(
      consent: Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: true),
      phase: Phase.promil,
      promil:
          PromilData(lastPeriodStart: DateTime(2026, 12, 13), cycleLength: 28),
    );
    await _pumpApp(tester, {
      OnboardingLocalDataSource.storageKey:
          OnboardingProfileModel.toJson(profile),
    });

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('HARI KE'), findsOneWidget);
    expect(find.text('11'), findsWidgets);
  });

  testWidgets('gagal menyimpan onboarding memberi pesan dan bisa dicoba lagi',
      (tester) async {
    final store = await _pumpApp(tester);
    await _acceptConsentAndPick(tester, 'Hamil');
    await _pickDefaultDate(tester);

    store.failing = true;
    await _tap(tester, find.text('Simpan & lanjut'));
    expect(find.textContaining('belum tersimpan'), findsOneWidget);
    expect(_button(tester, 'Simpan & lanjut').onPressed, isNotNull);
    expect(store.read(OnboardingLocalDataSource.storageKey), isNull);

    store.failing = false;
    await _tap(tester, find.text('Simpan & lanjut'));
    expect(find.text('MINGGU'), findsOneWidget);
    expect(store.read(OnboardingLocalDataSource.storageKey), isNotNull);
  });

  testWidgets('gagal menyimpan di layar prematur bisa dicoba lagi',
      (tester) async {
    final store = await _pumpApp(tester);
    await _acceptConsentAndPick(tester, 'Sudah melahirkan');
    await _pickDefaultDate(tester);
    await tester.enterText(find.byKey(const Key('ga-weeks')), '30');
    await tester.enterText(find.byKey(const Key('weight')), '1350');
    await _tap(tester, find.text('Simpan & lanjut'));

    store.failing = true;
    await _tap(tester, find.text('Mengerti, lanjut'));
    expect(find.textContaining('belum tersimpan'), findsOneWidget);
    expect(_button(tester, 'Mengerti, lanjut').onPressed, isNotNull);

    store.failing = false;
    await _tap(tester, find.text('Mengerti, lanjut'));
    expect(find.text('USIA SEJAK LAHIR'), findsOneWidget);
  });
}
