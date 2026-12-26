import 'dart:io';

import 'package:dekap/app/app.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/home/presentation/widgets/quick_action_tile.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/in_memory_document_store.dart';
import '../support/in_memory_log_store.dart';
import '../support/in_memory_period_store.dart';

final _today = DateTime(2026, 12, 26);

Future<ProviderContainer> _pump(WidgetTester tester, PhaseData? data,
    {Size size = const Size(360, 2400), double textScale = 1}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(InMemoryDocumentStore({
        if (data != null)
          OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
              OnboardingProfile.withData(
                  consent: Consent(
                      acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
                  data: data))
      })),
      periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
      logStoreProvider.overrideWithValue(InMemoryLogStore()),
      todayProvider.overrideWithValue(_today),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 26, 10)),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(DekapApp)));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Memeriksa setiap bingkai sampai Beranda tampil penuh.
Future<void> _expectNoFlash(
    WidgetTester tester, String button, String flash) async {
  await tester.ensureVisible(find.text(button));
  await tester.pumpAndSettle();
  await tester.tap(find.text(button));
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.text(flash, skipOffstage: false), findsNothing);
  }
  await tester.pumpAndSettle();
  expect(find.text('Halo, apa kabar?'), findsOneWidget);
}

Future<void> _pickPhase(WidgetTester tester, String phase) async {
  await _tap(tester, find.text('Mulai'));
  await _tap(tester, find.byKey(const Key('consent-disclaimer')));
  await _tap(tester, find.byKey(const Key('consent-health')));
  await _tap(tester, find.text('Setuju & lanjut'));
  await _tap(tester, find.text(phase));
  await _tap(tester, find.text('Lanjut'));
  await _tap(tester, find.byKey(const Key('date-field')));
  await _tap(tester, find.text('OKE'));
}

BabyData _baby(DateTime birth) =>
    BabyData(birthDate: birth, gestationalWeeks: 39, weightGram: 3000);

void main() {
  setUpAll(() async {
    final font = FontLoader('Roboto');
    for (final name in ['Regular', 'Bold']) {
      font.addFont(Future.value(ByteData.sublistView(
          File('assets/fonts/roboto/Roboto-$name.ttf').readAsBytesSync())));
    }
    await font.load();
  });

  testWidgets('akhir onboarding tidak menampilkan "Pilih fase dulu"',
      (tester) async {
    await _pump(tester, null);
    await _pickPhase(tester, 'Program hamil');
    await _expectNoFlash(tester, 'Simpan & lanjut', 'Pilih fase dulu');
  });

  testWidgets('akhir onboarding prematur tidak menampilkan layar kosong',
      (tester) async {
    await _pump(tester, null);
    await _pickPhase(tester, 'Sudah melahirkan');
    await tester.enterText(find.byKey(const Key('ga-weeks')), '30');
    await tester.enterText(find.byKey(const Key('weight')), '1350');
    await _tap(tester, find.text('Simpan & lanjut'));
    await _expectNoFlash(tester, 'Mengerti, lanjut', 'Data bayi belum ada');
  });

  testWidgets('timer yang berjalan terlihat di Beranda', (tester) async {
    final container =
        await _pump(tester, PregnancyData(lmp: DateTime(2026, 5, 1)));
    expect(find.text('Sedang berjalan'), findsNothing);
    await container
        .read(timersProvider.notifier)
        .put(ContractionTimer(startedAt: DateTime(2026, 12, 26, 9, 59)));
    await tester.pumpAndSettle();
    expect(find.text('Sedang berjalan'), findsOneWidget);
  });

  test('usia di bawah seminggu ditulis dalam hari', () {
    expect(const WeeksDays(0, 0).label, '0 hari');
    expect(const WeeksDays(0, 2).label, '2 hari');
    expect(const WeeksDays(1, 0).label, '1 minggu');
    expect(const WeeksDays(1, 2).label, '1 minggu 2 hari');
  });

  testWidgets('Beranda: bayi 2 hari tidak tertulis "0 minggu"', (tester) async {
    await _pump(tester, _baby(DateTime(2026, 12, 24)));
    expect(find.text('hari'), findsOneWidget);
    expect(find.textContaining('minggu 2 hari'), findsNothing);
  });

  for (final (day, text) in [
    (25, 'Diberikan sebelum usia 24 jam'),
    (
      24,
      'Dijadwalkan saat lahir. Tanyakan ke rumah sakit apakah sudah '
          'diberikan'
    ),
  ]) {
    testWidgets('Hepatitis B untuk bayi lahir tanggal $day', (tester) async {
      await _pump(tester, _baby(DateTime(2026, 12, day)));
      await _tap(tester, find.byTooltip('Jadwal'));
      expect(find.text(text), findsOneWidget);
    });
  }

  for (final (name, weeks, gram, nicu, text) in [
    ('berat lahir 1.999 g', 33, 1999, null, 'Berat lahirnya di bawah 2.000 g'),
    (
      'bayi kecil di NICU',
      30,
      1400,
      NicuStatus.inCare,
      'Berat lahirnya di bawah 2.000 g'
    ),
    (
      'prematur tanpa berat',
      34,
      null,
      null,
      'Kalau berat lahirnya di bawah 2.000 g'
    ),
    ('berat lahir 2.000 g', 34, 2000, null, 'Diberikan sebelum usia 24 jam'),
  ]) {
    testWidgets('Hepatitis B: $name', (tester) async {
      await _pump(
          tester,
          BabyData.of(
              birthDate: _today,
              gestationalWeeks: weeks,
              babies: [Baby(number: 1, weightGram: gram, nicu: nicu)]),
          size: const Size(320, 4000),
          textScale: 2);
      await _tap(tester, find.byTooltip('Jadwal'));
      await _tap(tester, find.text('Lihat dan catat imunisasi'));
      expect(find.textContaining(text), findsOneWidget);
      if (gram != 2000) {
        expect(find.textContaining('24 jam'), findsNothing);
        expect(
            find.textContaining('Segera tanyakan ke dokter'), findsOneWidget);
      }
    });
  }

  testWidgets('tinja hitam pada bayi 10 hari diberi peringatan',
      (tester) async {
    final container = await _pump(tester, _baby(DateTime(2026, 12, 16)),
        size: const Size(320, 4000), textScale: 2);
    await container.read(logbookProvider.notifier).apply(save: [
      Diaper(
          id: 'd',
          at: DateTime(2026, 12, 26, 9),
          baby: 1,
          type: DiaperType.dirty,
          color: StoolColor.black)
    ]);
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip('Catat'));
    await _tap(tester, find.text('Popok').last);
    expect(find.textContaining('setelah usia 3 hari perlu diperiksa'),
        findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('tanda "Perlu perhatian" terlihat di Beranda, huruf ${scale}x',
        (tester) async {
      final container =
          await _pump(tester, _baby(DateTime(2026, 12, 16)), textScale: scale);
      double left(String label) => tester
          .getRect(find.ancestor(
              of: find.text(label), matching: find.byType(QuickActionTile)))
          .left;
      expect(left('Menyusui'), lessThan(left('Popok')));
      await container.read(logbookProvider.notifier).apply(save: [
        Diaper(
            id: 'd',
            at: DateTime(2026, 12, 26, 9),
            baby: 1,
            type: DiaperType.dirty,
            color: StoolColor.red)
      ]);
      await tester.pumpAndSettle();
      expect(left('Popok'), lessThan(left('Menyusui')));
      final warning = tester.getRect(find.text('Perlu perhatian'));
      expect(warning.left, greaterThanOrEqualTo(0));
      expect(warning.right, lessThanOrEqualTo(360));
    });
  }

  Diaper stool(int baby, StoolColor color, {int hour = 9}) => Diaper(
      id: 'd$baby-$hour',
      at: DateTime(2026, 12, 26, hour),
      baby: baby,
      type: DiaperType.dirty,
      color: color);

  BabyData twins({NicuStatus? nicu}) => BabyData.of(
          birthDate: DateTime(2026, 12, 16),
          gestationalWeeks: 38,
          babies: [
            Baby(number: 1, weightGram: 2800, nicu: nicu),
            Baby(number: 2, name: 'Sena', weightGram: 2700, nicu: nicu),
          ]);

  for (final scale in [1.0, 2.0]) {
    testWidgets(
        'kembar: tanda untuk bayi yang tidak dipilih menyebut namanya, '
        'huruf ${scale}x', (tester) async {
      final container = await _pump(tester, twins(),
          size: const Size(320, 4000), textScale: scale);
      await container
          .read(logbookProvider.notifier)
          .apply(save: [stool(1, StoolColor.yellow), stool(2, StoolColor.red)]);
      await tester.pumpAndSettle();
      expect(container.read(selectedBabyProvider), 1);
      final warning = tester.getRect(find.text('Sena perlu perhatian'));
      expect(warning.left, greaterThanOrEqualTo(0));
      expect(warning.right, lessThanOrEqualTo(320));
      await _tap(tester, find.text('Popok'));
      expect(container.read(selectedBabyProvider), 2);
      expect(find.textContaining('Tinja berwarna merah'), findsWidgets);
    });
  }

  testWidgets('kembar: bayi terpilih tidak diganti kalau ia juga perlu dicek',
      (tester) async {
    final container = await _pump(tester, twins());
    await container
        .read(logbookProvider.notifier)
        .apply(save: [stool(1, StoolColor.red), stool(2, StoolColor.red)]);
    container.read(selectedBabyProvider.notifier).select(2);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Bayi 1 dan Sena perlu perhatian'));
    expect(container.read(selectedBabyProvider), 2);
  });

  testWidgets('NICU: Popok tampil pertama hanya saat warna tinja perlu dicek',
      (tester) async {
    final container = await _pump(tester, twins(nicu: NicuStatus.inCare));
    expect(find.text('Popok'), findsNothing);
    await container
        .read(logbookProvider.notifier)
        .apply(save: [stool(2, StoolColor.red)]);
    await tester.pumpAndSettle();
    expect(find.text('Sena perlu perhatian'), findsOneWidget);
    expect(
        tester
            .widget<QuickActionTile>(find.byType(QuickActionTile).first)
            .label,
        'Popok');
    await container
        .read(logbookProvider.notifier)
        .apply(save: [stool(2, StoolColor.yellow, hour: 10)]);
    await tester.pumpAndSettle();
    expect(find.text('Popok'), findsNothing);
  });

  testWidgets('kartu HPL lewat: judul, isi, dan tombol dibaca terpisah',
      (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, PregnancyData(lmp: DateTime(2026, 3, 1)));
    expect(
        tester.getSemantics(find.text('Apakah bayi sudah lahir?')),
        isSemantics(
            label: 'Apakah bayi sudah lahir?',
            isHeader: true,
            isButton: false));
    final body =
        tester.getSemantics(find.textContaining('Perkiraan lahir sudah lewat'));
    expect(body.label, startsWith('Perkiraan lahir sudah lewat'));
    expect(body, isSemantics(isHeader: false));
    expect(tester.getSemantics(find.text('Ubah perkiraan lahir')),
        isSemantics(isButton: true, hasTapAction: true));
    handle.dispose();
  });

  testWidgets('kartu berat lahir dibaca sebagai satu tombol', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
        tester,
        BabyData.of(
            birthDate: _today,
            gestationalWeeks: 39,
            babies: const [Baby(number: 1)]));
    expect(
        tester.getSemantics(find.text('Isi berat lahir')),
        isSemantics(
            label: 'Isi berat lahir\n'
                'Bisa memengaruhi waktu vaksin Hepatitis B pertama.',
            isButton: true,
            hasTapAction: true));
    handle.dispose();
  });

  testWidgets('judul dan tombolnya dibaca terpisah', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, PregnancyData(lmp: DateTime(2026, 5, 1)));
    expect(tester.getSemantics(find.text('Catat cepat')),
        isSemantics(label: 'Catat cepat', isHeader: true, isButton: false));
    expect(
        tester.getSemantics(find.text('Lihat semua')),
        isSemantics(
            label: 'Lihat semua',
            isHeader: false,
            isButton: true,
            hasTapAction: true));
    handle.dispose();
  });

  testWidgets('Profil: kata tidak terpotong di 320dp dengan huruf 2x',
      (tester) async {
    await _pump(tester, _baby(DateTime(2026, 12, 24)),
        size: const Size(320, 4000), textScale: 2);
    await _tap(tester, find.byTooltip('Profil'));
    for (final text in [
      'Sudah melahirkan',
      '24 Desember 2026',
      'Usia kehamilan saat lahir'
    ]) {
      final box = tester.renderObject<RenderParagraph>(find.descendant(
          of: find.text(text), matching: find.byType(RichText)));
      expect(box.getMinIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(box.size.width + 0.5),
          reason: text);
    }
  });

  testWidgets('angka besar di banner tetap satu baris di huruf 2x',
      (tester) async {
    await _pump(tester, PregnancyData(lmp: DateTime(2026, 7, 6)),
        size: const Size(320, 2400), textScale: 2);
    final metric = tester.renderObject<RenderParagraph>(find.text('24').first);
    expect(metric.didExceedMaxLines, isFalse);
    expect(metric.size.width, greaterThan(metric.size.height * 0.8));
  });

  testWidgets('tiap info di Beranda dibaca terpisah', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, PregnancyData(lmp: DateTime(2026, 7, 6)));
    final first = tester.getSemantics(find.text('Kontrol kehamilan')).label;
    final second = tester.getSemantics(find.text('Buku KIA')).label;
    expect(first, startsWith('Kontrol kehamilan'));
    expect(first, contains('Sumber: Kemenkes RI'));
    expect(first, isNot(contains('Buku KIA')));
    expect(second, startsWith('Buku KIA'));
    handle.dispose();
  });

  for (final (mode, icons) in [
    (Brightness.light, Brightness.dark),
    (Brightness.dark, Brightness.light),
  ]) {
    testWidgets('bilah status tanpa lapisan warna, mode ${mode.name}',
        (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = mode;
      await _pump(tester, PregnancyData(lmp: DateTime(2026, 7, 6)));
      final style = SystemChrome.latestStyle!;
      expect(style.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, icons);
      expect(style.statusBarBrightness, mode);
    });
  }
}
