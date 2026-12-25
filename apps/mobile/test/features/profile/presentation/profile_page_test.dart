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

Future<InMemoryDocumentStore> _pumpProfile(
    WidgetTester tester, PhaseData data) async {
  tester.view.physicalSize = const Size(1080, 4200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final profile = OnboardingProfile.withData(
    consent: Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
    data: data,
  );
  final store = InMemoryDocumentStore({
    OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(profile)
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentStoreProvider.overrideWithValue(store),
        periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
        logStoreProvider.overrideWithValue(InMemoryLogStore()),
        todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
      ],
      child: const DekapApp(),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, find.byTooltip('Profil'));
  return store;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

OnboardingProfile _saved(InMemoryDocumentStore store) =>
    OnboardingProfileModel.fromJson(
        store.read(OnboardingLocalDataSource.storageKey)!);

final _promil =
    PromilData(lastPeriodStart: DateTime(2026, 12, 8), cycleLength: 28);

void main() {
  testWidgets('ubah data fase aktif lalu tampil di Profil', (tester) async {
    final store = await _pumpProfile(tester, _promil);
    expect(find.text('28 hari'), findsOneWidget);

    await _tap(tester, find.text('Ubah data'));
    await tester.enterText(find.widgetWithText(TextFormField, '28'), '99');
    await _tap(tester, find.text('Simpan'));
    expect(find.text('Isi antara 20–45 hari.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '99'), '31');
    await _tap(tester, find.text('Simpan'));
    expect(find.text('31 hari'), findsOneWidget);
    expect((_saved(store).data as PromilData).cycleLength, 31);
    expect(_saved(store).history, isEmpty);
  });

  testWidgets(
      'promil ke hamil: HPHT terisi, perlu konfirmasi, riwayat tersimpan',
      (tester) async {
    final store = await _pumpProfile(tester, _promil);
    await _tap(tester, find.text('Ganti fase'));
    expect(find.text('Program hamil'), findsNothing);
    await _tap(tester, find.text('Hamil'));
    await _tap(tester, find.text('Lanjut'));
    expect(find.text('8 Desember 2026'), findsOneWidget);

    await _tap(tester, find.widgetWithText(FilledButton, 'Ganti fase'));
    await _tap(tester, find.text('Batal'));
    expect(_saved(store).phase, Phase.promil);

    await _tap(tester, find.widgetWithText(FilledButton, 'Ganti fase'));
    await _tap(tester, find.text('Ya, pindah'));
    expect(find.text('MINGGU'), findsOneWidget);
    expect(_saved(store).phase, Phase.hamil);
    expect(_saved(store).history.single.data, _promil);

    await _tap(tester, find.byTooltip('Profil'));
    expect(find.text('Riwayat fase'), findsOneWidget);
    expect(
        find.textContaining('Haid terakhir 8 Desember 2026'), findsOneWidget);
  });

  testWidgets('hamil ke melahirkan: usia kehamilan dihitung dari HPHT',
      (tester) async {
    final store =
        await _pumpProfile(tester, PregnancyData(lmp: DateTime(2026, 5, 1)));
    await _tap(tester, find.text('Ganti fase'));
    await _tap(tester, find.text('Sudah melahirkan'));
    await _tap(tester, find.text('Lanjut'));
    await _tap(tester, find.byKey(const Key('date-field')));
    await _tap(
        tester,
        find.descendant(
            of: find.byType(DatePickerDialog), matching: find.text('20')));
    await _tap(tester, find.text('OKE'));
    expect(find.widgetWithText(TextFormField, '33'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('weight')), '2000');
    await _tap(tester, find.widgetWithText(FilledButton, 'Ganti fase'));
    expect(find.textContaining('mode prematur'), findsOneWidget);
    await _tap(tester, find.text('Ya, pindah'));
    final baby = _saved(store).data as BabyData;
    expect((baby.gestationalWeeks, baby.gestationalDays), (33, 2));
    expect(find.text('USIA SEJAK LAHIR'), findsOneWidget);
  });

  testWidgets('izin analytics bisa diberikan dan dicabut', (tester) async {
    final store = await _pumpProfile(tester, _promil);
    await _tap(tester, find.byKey(const Key('profile-analytics')));
    expect(_saved(store).consent.analytics, isTrue);
    await _tap(tester, find.byKey(const Key('profile-analytics')));
    expect(_saved(store).consent.analytics, isFalse);
    expect(_saved(store).consent.analyticsChangedAt, isNotNull);
  });

  testWidgets('atur ulang butuh konfirmasi', (tester) async {
    final store = await _pumpProfile(tester, _promil);
    await _tap(tester, find.text('Atur ulang onboarding'));
    await _tap(tester, find.text('Batal'));
    expect(_saved(store).data, _promil);
    await _tap(tester, find.text('Atur ulang onboarding'));
    await _tap(tester, find.text('Hapus & ulang'));
    expect(store.read(OnboardingLocalDataSource.storageKey), isNull);
    expect(find.text('Mulai'), findsOneWidget);
  });

  group('gagal menyimpan', () {
    testWidgets('ubah data: ada pesan, isian tetap, bisa dicoba lagi',
        (tester) async {
      final store = await _pumpProfile(tester, _promil);
      await _tap(tester, find.text('Ubah data'));
      await tester.enterText(find.widgetWithText(TextFormField, '28'), '31');

      store.failing = true;
      await _tap(tester, find.text('Simpan'));
      expect(find.textContaining('belum tersimpan'), findsOneWidget);
      expect(find.text('Perubahan disimpan'), findsNothing);
      expect(find.widgetWithText(TextFormField, '31'), findsOneWidget);
      expect(_saved(store).data, _promil);

      store.failing = false;
      await _tap(tester, find.text('Simpan'));
      expect(find.textContaining('belum tersimpan'), findsNothing);
      expect(find.text('31 hari'), findsOneWidget);
      expect((_saved(store).data as PromilData).cycleLength, 31);
    });

    testWidgets('ganti fase: fase lama tetap dan bisa dicoba lagi',
        (tester) async {
      final store = await _pumpProfile(tester, _promil);
      await _tap(tester, find.text('Ganti fase'));
      await _tap(tester, find.text('Hamil'));
      await _tap(tester, find.text('Lanjut'));

      store.failing = true;
      await _tap(tester, find.widgetWithText(FilledButton, 'Ganti fase'));
      await _tap(tester, find.text('Ya, pindah'));
      expect(find.textContaining('belum tersimpan'), findsOneWidget);
      expect(_saved(store).phase, Phase.promil);

      store.failing = false;
      await _tap(tester, find.widgetWithText(FilledButton, 'Ganti fase'));
      await _tap(tester, find.text('Ya, pindah'));
      expect(_saved(store).phase, Phase.hamil);
      expect(_saved(store).history, hasLength(1));
    });

    testWidgets('izin analytics: sakelar tidak berubah', (tester) async {
      final store = await _pumpProfile(tester, _promil);
      store.failing = true;
      final toggle = find.byKey(const Key('profile-analytics'));
      await _tap(tester, toggle);
      expect(find.textContaining('Izin belum berubah'), findsOneWidget);
      expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
      expect(_saved(store).consent.analytics, isFalse);
    });

    testWidgets('atur ulang: tetap di Profil dan data masih ada',
        (tester) async {
      final store = await _pumpProfile(tester, _promil);
      store.failing = true;
      await _tap(tester, find.text('Atur ulang onboarding'));
      await _tap(tester, find.text('Hapus & ulang'));
      expect(find.textContaining('Data belum terhapus'), findsOneWidget);
      expect(find.text('Mulai'), findsNothing);
      expect(_saved(store).data, _promil);
    });
  });
}
