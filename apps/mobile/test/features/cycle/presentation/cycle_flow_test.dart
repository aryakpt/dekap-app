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

final _promil =
    PromilData(lastPeriodStart: DateTime(2026, 12, 8), cycleLength: 28);

Future<(InMemoryDocumentStore, InMemoryPeriodStore)> _pump(WidgetTester tester,
    {PhaseData? data,
    Map<String, String?> periods = const {},
    double textScale = 1,
    Size size = const Size(1080, 7200)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final documents = InMemoryDocumentStore({
    OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
        OnboardingProfile.withData(
            consent: Consent(
                acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
            data: data ?? _promil)),
  });
  final store = InMemoryPeriodStore(periods);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(documents),
      periodStoreProvider.overrideWithValue(store),
      logStoreProvider.overrideWithValue(InMemoryLogStore()),
      todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return (documents, store);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pickDate(WidgetTester tester, String key, String day) async {
  await _tap(tester, find.byKey(Key(key)));
  await _tap(
      tester,
      find.descendant(
          of: find.byType(DatePickerDialog), matching: find.text(day)));
  await _tap(tester, find.text('OKE'));
}

Finder _day(String label) => find.bySemanticsLabel(label);

PromilData _saved(InMemoryDocumentStore store) =>
    OnboardingProfileModel.fromJson(
            store.read(OnboardingLocalDataSource.storageKey)!)
        .promil!;

void main() {
  testWidgets('kalender menandai haid, masa subur, dan ovulasi',
      (tester) async {
    await _pump(tester);
    await _tap(tester, find.byTooltip('Catat'));
    expect(find.text('Hari ke-18'), findsOneWidget);
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(_day('8 Desember 2026, Haid'), findsOneWidget);
    expect(_day('16 Desember 2026, Masa subur'), findsOneWidget);
    expect(_day('21 Desember 2026, Ovulasi'), findsOneWidget);
    expect(_day('25 Desember 2026, hari ini'), findsOneWidget);
    expect(find.textContaining('bukan alat kontrasepsi'), findsOneWidget);
    expect(find.textContaining('Perkiraan mengikuti siklusmu'), findsOneWidget);

    await _tap(tester, find.byTooltip('Bulan berikutnya'));
    expect(_day('5 Januari 2027, Perkiraan haid'), findsOneWidget);
    expect(_day('18 Januari 2027, Ovulasi'), findsOneWidget);
  });

  testWidgets('catat haid dari Beranda memperbarui perkiraan dan profil',
      (tester) async {
    final (documents, periods) = await _pump(tester,
        data: PromilData(
            lastPeriodStart: DateTime(2026, 11, 22), cycleLength: 28));
    expect(find.text('Haid terlambat 5 hari dari perkiraan'), findsOneWidget);

    await _tap(tester, find.text('Haid'));
    await _pickDate(tester, 'period-start', '20');
    await _tap(tester, find.byKey(const Key('period-finished')));
    await _tap(tester, find.text('Simpan'));
    expect(find.text('Pilih tanggal selesai.'), findsOneWidget);
    await _pickDate(tester, 'period-end', '24');
    await _tap(tester, find.text('Simpan'));

    expect(periods.dates, {'2026-11-22': null, '2026-12-20': '2026-12-24'});
    expect(_saved(documents).lastPeriodStart, DateTime(2026, 12, 20));
    expect(find.text('6'), findsOneWidget);
    expect(find.textContaining('terlambat'), findsNothing);
  });

  testWidgets('tanggal yang terlalu dekat ditolak', (tester) async {
    final (_, periods) = await _pump(tester);
    await _tap(tester, find.byTooltip('Catat'));
    await _tap(tester, _day('14 Desember 2026'));
    await _tap(tester, find.text('Simpan'));
    expect(find.textContaining('Terlalu dekat dengan haid 8 Desember 2026'),
        findsOneWidget);
    expect(periods.dates, isEmpty);
  });

  testWidgets('ubah dan hapus catatan', (tester) async {
    final (documents, periods) = await _pump(tester,
        periods: {'2026-11-10': '2026-11-14', '2026-12-08': null});
    await _tap(tester, find.byTooltip('Catat'));
    expect(find.text('Haid 5 hari · siklus 28 hari'), findsOneWidget);

    await _tap(tester, find.text('8 Desember 2026'));
    await _pickDate(tester, 'period-start', '9');
    await _tap(tester, find.text('Simpan'));
    expect(periods.dates.keys, ['2026-11-10', '2026-12-09']);

    await _tap(tester, find.text('9 Desember 2026'));
    await _tap(tester, find.text('Hapus catatan'));
    await _tap(tester, find.text('Batal'));
    expect(periods.dates, hasLength(2));
    await _tap(tester, find.text('Hapus catatan'));
    await _tap(tester, find.text('Hapus'));
    expect(periods.dates.keys, ['2026-11-10']);
    expect(_saved(documents).lastPeriodStart, DateTime(2026, 11, 10));

    await _tap(tester, find.text('10 November 2026'));
    expect(find.text('Hapus catatan'), findsNothing);
  });

  testWidgets('gagal menyimpan memberi pesan dan bisa dicoba lagi',
      (tester) async {
    final (_, periods) = await _pump(tester);
    await _tap(tester, find.byTooltip('Catat'));
    await _tap(tester, find.text('Catat haid'));
    periods.failing = true;
    await _tap(tester, find.text('Simpan'));
    expect(find.textContaining('belum tersimpan'), findsOneWidget);
    expect(periods.dates, isEmpty);
    periods.failing = false;
    await _tap(tester, find.text('Simpan'));
    expect(periods.dates.keys, ['2026-12-08', '2026-12-25']);
  });

  testWidgets('siklus tidak teratur menampilkan rentang dan anjuran',
      (tester) async {
    await _pump(tester, periods: {
      '2026-09-04': '2026-09-08',
      '2026-09-28': '2026-10-02',
      '2026-11-02': '2026-11-06',
      '2026-12-08': '2026-12-12',
    });
    await _tap(tester, find.byTooltip('Catat'));
    expect(find.text('1 Jan – 13 Jan'), findsOneWidget);
    expect(find.text('Ovulasi'), findsOneWidget);
    expect(find.textContaining('konsultasikan'), findsOneWidget);
  });

  testWidgets('Profil mengunci tanggal haid bila sudah ada catatan',
      (tester) async {
    await _pump(tester, periods: {'2026-12-08': null});
    await _tap(tester, find.byTooltip('Profil'));
    await _tap(tester, find.text('Ubah data'));
    expect(find.textContaining('Ubah lewat tab Catat'), findsOneWidget);
    expect(find.byKey(const Key('date-field')), findsNothing);
  });

  testWidgets('atur ulang ikut menghapus catatan haid', (tester) async {
    final (_, periods) = await _pump(tester, periods: {'2026-12-08': null});
    await _tap(tester, find.byTooltip('Profil'));
    await _tap(tester, find.text('Atur ulang onboarding'));
    await _tap(tester, find.text('Hapus & ulang'));
    expect(periods.dates, isEmpty);
  });

  testWidgets('fase hamil tidak menampilkan kalender haid', (tester) async {
    await _pump(tester, data: PregnancyData(lmp: DateTime(2026, 10, 1)));
    await _tap(tester, find.byTooltip('Catat'));
    expect(find.text('Catat haid'), findsNothing);
    expect(find.text('Kontraksi'), findsOneWidget);
  });

  testWidgets('layar kecil dan huruf besar tidak overflow', (tester) async {
    await _pump(tester,
        size: const Size(960, 1920),
        textScale: 1.6,
        periods: {'2026-11-10': '2026-11-14', '2026-12-08': null});
    await _tap(tester, find.byTooltip('Catat'));
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('kalender di Beranda', () {
    testWidgets('mengetuk tanggal menampilkan detail siklusnya',
        (tester) async {
      await _pump(tester);
      await _tap(tester, find.byTooltip('Kalender siklus'));
      expect(find.text('Hari ke-18 siklus'), findsOneWidget);

      await _tap(tester, _day('10 Desember 2026, Haid'));
      expect(find.text('Hari ke-3 siklus · Haid'), findsOneWidget);
      expect(find.text('Haid mulai'), findsOneWidget);
      expect(find.text('Perkiraan haid selesai'), findsOneWidget);
      expect(find.text('Ubah catatan haid'), findsOneWidget);
      expect(find.text('12 Des'), findsOneWidget);
      expect(find.text('16 Des – 21 Des'), findsOneWidget);
      expect(find.text('5 Jan'), findsOneWidget);

      await _tap(tester, find.byTooltip('Bulan berikutnya'));
      await _tap(tester, _day('18 Januari 2027, Ovulasi'));
      expect(find.text('Hari ke-14 siklus · Ovulasi'), findsOneWidget);
      expect(find.text('5 Jan – 9 Jan'), findsOneWidget);
      expect(find.textContaining('Catat haid di tanggal'), findsNothing);
    });

    testWidgets('tanggal pilihan bisa ditampilkan di Beranda', (tester) async {
      await _pump(tester);
      await _tap(tester, find.byTooltip('Kalender siklus'));
      await _tap(tester, _day('16 Desember 2026, Masa subur'));
      await _tap(tester, find.text('Tampilkan di Beranda'));
      expect(find.text('Rabu, 16 Des 2026'), findsOneWidget);
      expect(find.textContaining('peluang hamil lebih tinggi'), findsOneWidget);
    });

    testWidgets('haid bisa dicatat atau diubah dari kalender', (tester) async {
      final (_, periods) =
          await _pump(tester, periods: {'2026-11-10': '2026-11-14'});
      await _tap(tester, find.byTooltip('Kalender siklus'));
      await _tap(tester, _day('25 Desember 2026, hari ini'));
      await _tap(tester, find.text('Catat haid di tanggal ini'));
      await _tap(tester, find.text('Simpan'));
      expect(periods.dates.keys, ['2026-11-10', '2026-12-08', '2026-12-25']);

      await _tap(tester, find.byTooltip('Kalender siklus'));
      await _tap(tester, _day('8 Desember 2026, Haid'));
      await _tap(tester, find.text('Ubah catatan haid'));
      expect(find.text('Hapus catatan'), findsOneWidget);
    });

    testWidgets('selesai haid yang sudah dicatat tidak disebut perkiraan',
        (tester) async {
      await _pump(tester, periods: {'2026-12-08': '2026-12-14'});
      await _tap(tester, find.byTooltip('Kalender siklus'));
      await _tap(tester, _day('14 Desember 2026, Haid'));
      expect(find.text('8 Des – 14 Des'), findsOneWidget);
      expect(find.text('Perkiraan haid selesai'), findsNothing);
    });

    testWidgets('layar kecil dan huruf besar tidak overflow', (tester) async {
      await _pump(tester, size: const Size(960, 1920), textScale: 1.6);
      await tester.scrollUntilVisible(find.byTooltip('Kalender siklus'), 200,
          scrollable: find.byType(Scrollable).first);
      await _tap(tester, find.byTooltip('Kalender siklus'));
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('Tampilkan di Beranda'));
      expect(tester.takeException(), isNull);
    });
  });
}
