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

Future<void> _tapReset(WidgetTester tester) async {
  final finder = find.text('Atur ulang onboarding');
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await _tap(tester, finder);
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
    expect(find.text('Minggu'), findsOneWidget);
    expect(_saved(store).phase, Phase.hamil);
    expect(_saved(store).history.single.data, _promil);

    await _tap(tester, find.byTooltip('Profil'));
    expect(find.text('Riwayat fase'), findsOneWidget);
    expect(find.text('Haid terakhir 8 Desember 2026\nSampai 25 Desember 2026'),
        findsOneWidget);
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
    expect(find.text('Usia sejak lahir'), findsOneWidget);
  });

  group('perkiraan lahir', () {
    Future<void> openForm(WidgetTester tester) =>
        _tap(tester, find.text('Ubah data'));

    Future<void> pick(WidgetTester tester, String key, String day) async {
      await _tap(tester, find.byKey(Key(key)));
      await _tap(
          tester,
          find.descendant(
              of: find.byType(DatePickerDialog), matching: find.text(day)));
      await _tap(tester, find.text('OKE'));
    }

    testWidgets('hasil USG menggantikan haid terakhir dan riwayat tersimpan',
        (tester) async {
      final store =
          await _pumpProfile(tester, PregnancyData(lmp: DateTime(2026, 10, 1)));
      await openForm(tester);
      expect(find.text('Perkiraan lahir 8 Juli 2027'), findsOneWidget);

      await _tap(tester, find.text('Hasil USG'));
      expect(find.textContaining('Perkiraan lahir 8 Juli'), findsNothing);
      await _tap(tester, find.text('Simpan'));
      expect(find.text('Pilih tanggal.'), findsOneWidget);
      expect(find.text('Isi usia kehamilan di hasil USG.'), findsOneWidget);

      await pick(tester, 'scan-date', '20');
      await tester.enterText(find.byKey(const Key('scan-weeks')), '12');
      await tester.enterText(find.byKey(const Key('scan-days')), '3');
      await tester.pumpAndSettle();
      expect(find.text('Perkiraan lahir 1 Juli 2027'), findsOneWidget);
      expect(find.text('Usia kehamilan sekarang 13 minggu 1 hari'),
          findsOneWidget);

      await _tap(tester, find.text('Simpan'));
      expect(find.text('1 Juli 2027'), findsOneWidget);
      expect(find.text('USG 20 Desember 2026, usia 12 minggu 3 hari'),
          findsOneWidget);
      expect(find.text('Riwayat perkiraan lahir'), findsOneWidget);
      expect(
          find.text('Haid terakhir 1 Oktober 2026\nDiganti 25 Desember 2026'),
          findsOneWidget);

      final saved = _saved(store).data as PregnancyData;
      expect(saved.basis.source, DueDateSource.ultrasound);
      expect(saved.changes.single.previous,
          DueDateBasis.lastPeriod(DateTime(2026, 10, 1)));

      await openForm(tester);
      await _tap(tester, find.text('Haid terakhir'));
      expect(find.text('1 Oktober 2026'), findsOneWidget);
    });

    testWidgets('tanggal dari dokter bisa diisi langsung', (tester) async {
      final store =
          await _pumpProfile(tester, PregnancyData(lmp: DateTime(2026, 10, 1)));
      await openForm(tester);
      await _tap(tester, find.text('Tanggal dokter'));
      await pick(tester, 'due-date', '15');
      await _tap(tester, find.text('Simpan'));
      final saved = _saved(store).data as PregnancyData;
      expect(saved.basis, DueDateBasis.provider(DateTime(2027, 7, 15)));
      expect(find.text('Tanggal dari dokter atau bidan'), findsOneWidget);
    });

    testWidgets('simpan tanpa perubahan tidak menambah riwayat',
        (tester) async {
      final store =
          await _pumpProfile(tester, PregnancyData(lmp: DateTime(2026, 10, 1)));
      await openForm(tester);
      await _tap(tester, find.text('Simpan'));
      expect((_saved(store).data as PregnancyData).changes, isEmpty);
      expect(find.text('Riwayat perkiraan lahir'), findsNothing);
    });

    for (final source in ['Hasil USG', 'Tanggal dokter']) {
      testWidgets('$source muat di 320dp dengan huruf 2x', (tester) async {
        await _pumpProfile(tester, PregnancyData(lmp: DateTime(2026, 10, 1)));
        await openForm(tester);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        tester.view
          ..physicalSize = const Size(320, 1600)
          ..devicePixelRatio = 1;
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(source));
        await _tap(tester, find.text(source));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('usia koreksi setelah 24 bulan', () {
    BabyData toddler(DateTime birthDate) =>
        BabyData(birthDate: birthDate, gestationalWeeks: 32, weightGram: 1600);

    testWidgets('memberi tahu, lalu memakai usia sejak lahir', (tester) async {
      final store = await _pumpProfile(tester, toddler(DateTime(2024, 12, 25)));
      expect(find.text('Si kecil sudah 2 tahun'), findsOneWidget);
      await _tap(tester, find.text('Pakai usia sejak lahir'));
      expect(find.text('Si kecil sudah 2 tahun'), findsNothing);
      expect((_saved(store).data as BabyData).correctedAfterLimit, isFalse);
      await _tap(tester, find.byTooltip('Beranda'));
      expect(find.textContaining('Usia koreksi'), findsNothing);
    });

    testWidgets('bisa tetap ditampilkan dan diubah lagi di formulir',
        (tester) async {
      final store = await _pumpProfile(tester, toddler(DateTime(2024, 12, 25)));
      await _tap(tester, find.text('Tetap tampilkan usia koreksi'));
      await _tap(tester, find.byTooltip('Beranda'));
      expect(find.textContaining('Usia koreksi'), findsWidgets);

      await _tap(tester, find.byTooltip('Profil'));
      await _tap(tester, find.text('Ubah data'));
      await _tap(tester, find.byType(SwitchListTile));
      await _tap(tester, find.text('Simpan'));
      expect((_saved(store).data as BabyData).correctedAfterLimit, isFalse);
    });

    testWidgets('sehari sebelum 24 bulan belum ada pertanyaan', (tester) async {
      await _pumpProfile(tester, toddler(DateTime(2024, 12, 26)));
      expect(find.text('Si kecil sudah 2 tahun'), findsNothing);
    });
  });

  testWidgets('sakelar analytics tidak tampil selama belum ada pengiriman data',
      (tester) async {
    await _pumpProfile(tester, _promil);
    expect(find.text('Izin data kesehatan'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
  });

  testWidgets('atur ulang butuh konfirmasi', (tester) async {
    final store = await _pumpProfile(tester, _promil);
    await _tapReset(tester);
    await _tap(tester, find.text('Batal'));
    expect(_saved(store).data, _promil);
    await _tapReset(tester);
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

    testWidgets('atur ulang: tetap di Profil dan data masih ada',
        (tester) async {
      final store = await _pumpProfile(tester, _promil);
      store.failing = true;
      await _tapReset(tester);
      await _tap(tester, find.text('Hapus & ulang'));
      expect(find.textContaining('Data belum terhapus'), findsOneWidget);
      expect(find.text('Mulai'), findsNothing);
      expect(_saved(store).data, _promil);
    });
  });
}
