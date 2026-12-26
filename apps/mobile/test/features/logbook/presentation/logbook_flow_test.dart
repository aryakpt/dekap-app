import 'package:dekap/app/app.dart';
import 'package:dekap/app/router.dart';
import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';
import '../../../support/in_memory_period_store.dart';

final _pregnant = PregnancyData(lmp: DateTime(2026, 5, 20));
final _termPregnancy = PregnancyData(lmp: DateTime(2026, 3, 25));
final _earlyPregnancy = PregnancyData(lmp: DateTime(2026, 10, 1));
final _promil =
    PromilData(lastPeriodStart: DateTime(2026, 12, 8), cycleLength: 28);
BabyData _baby([int count = 1]) => BabyData(
    birthDate: DateTime(2026, 12, 1),
    gestationalWeeks: 32,
    weightGram: 1600,
    babyCount: count);

class _App {
  _App(this.tester, this.logs, this.documents);

  final WidgetTester tester;
  final InMemoryLogStore logs;
  final InMemoryDocumentStore documents;
  final dialed = <String>[];
  bool canDial = true;
  DateTime now = DateTime(2026, 12, 25, 10);

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(DekapApp)));

  List<LogEntry> get entries => container.read(logbookProvider);

  Future<void> open(String route) async {
    container.read(routerProvider).push(route);
    await tester.pumpAndSettle();
  }

  Future<void> advance(Duration d) async {
    now = now.add(d);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> type(String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pumpAndSettle();
  }
}

Future<_App> _pump(WidgetTester tester, PhaseData data,
    {double textScale = 1,
    Size size = const Size(1080, 6000),
    double pixelRatio = 3}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = pixelRatio;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final documents = InMemoryDocumentStore({
    OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
        OnboardingProfile.withData(
            consent: Consent(
                acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
            data: data)),
  });
  final app = _App(tester, InMemoryLogStore(), documents);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(documents),
      periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
      logStoreProvider.overrideWithValue(app.logs),
      todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
      clockProvider.overrideWithValue(() => app.now),
      openDialerProvider.overrideWithValue((number) async {
        app.dialed.add(number);
        return app.canDial;
      }),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('10 ketukan menyelesaikan sesi gerakan janin otomatis',
      (tester) async {
    final app = await _pump(tester, _pregnant);
    await app.tapText('Gerakan janin');
    await app.tapText('Mulai hitung');
    for (var i = 0; i < 9; i++) {
      await app.tap(find.byKey(const Key('kick-tap')));
    }
    await app.advance(const Duration(minutes: 45));
    await app.tap(find.byKey(const Key('kick-tap')));

    expect(find.text('10 gerakan dalam 45 menit'), findsWidgets);
    expect(find.textContaining('Segera hubungi'), findsNothing);
    expect(app.entries.single, isA<KickSession>());
  });

  testWidgets('batas 2 jam tanpa target menampilkan anjuran', (tester) async {
    final app = await _pump(tester, _pregnant);
    await app.open(Routes.logKind('kick'));
    await app.tapText('Mulai hitung');
    for (var i = 0; i < 6; i++) {
      await app.tap(find.byKey(const Key('kick-tap')));
    }
    await app.advance(const Duration(hours: 3));
    expect(find.textContaining('Segera hubungi bidan, dokter'), findsOneWidget);
    expect(find.text('6 gerakan dalam 2 jam'), findsWidgets);
  });

  testWidgets('hitungan gerakan belum dibuka sebelum minggu 28',
      (tester) async {
    final app = await _pump(tester, _earlyPregnancy);
    await app.open(Routes.logKind('kick'));
    expect(find.text('Mulai minggu ke-28'), findsOneWidget);
    expect(find.text('Mulai hitung'), findsNothing);
  });

  testWidgets('kontraksi teratur 1 jam menyarankan ke faskes', (tester) async {
    final app = await _pump(tester, _termPregnancy);
    await app.open(Routes.logKind('contraction'));
    expect(find.text('Telepon 119'), findsNothing);
    for (var i = 0; i < 12; i++) {
      await app.tapText('Kontraksi mulai');
      await app.advance(const Duration(minutes: 1));
      await app.tapText('Kontraksi selesai');
      await app.advance(const Duration(minutes: 4));
    }
    expect(find.textContaining('Saatnya ke rumah sakit'), findsOneWidget);
    expect(find.textContaining('jarak 5 menit dari sebelumnya'),
        findsNWidgets(11));
    await app.tapText('Telepon 119');
    expect(app.dialed, ['119']);
  });

  testWidgets('timer menyusui berganti sisi lalu tersimpan', (tester) async {
    final app = await _pump(tester, _baby());
    await app.tapText('Menyusui');
    await app.tap(find.byKey(const Key('side-left')));
    await app.advance(const Duration(minutes: 10));
    await app.tap(find.byKey(const Key('side-right')));
    await app.advance(const Duration(minutes: 5));
    await app.tapText('Selesai');

    final saved = app.entries.single as Nursing;
    expect((saved.left.inMinutes, saved.right.inMinutes), (10, 5));
    await app.advance(const Duration(hours: 2));
    expect(find.textContaining('sisi kanan. Coba mulai dari kiri'),
        findsOneWidget);
  });

  testWidgets('gagal simpan mempertahankan timer dan tidak membuat ganda',
      (tester) async {
    final app = await _pump(tester, _baby());
    await app.open(Routes.logKind('nursing'));
    await app.tap(find.byKey(const Key('side-left')));
    await app.advance(const Duration(minutes: 10));
    app.logs.failing = true;
    await app.tapText('Selesai');
    expect(find.textContaining('Data belum tersimpan'), findsOneWidget);
    expect(find.text('Jeda'), findsOneWidget);
    expect(app.entries, isEmpty);

    app.logs.failing = false;
    app.documents.failing = true;
    await app.tapText('Selesai');
    app.documents.failing = false;
    await app.tapText('Selesai');
    expect(app.entries, hasLength(1));
    expect(find.text('Jeda'), findsNothing);
  });

  testWidgets('target susu 240 ml dengan 180 ml tercatat menyisakan 60 ml',
      (tester) async {
    final app = await _pump(tester, _baby());
    await app.open(Routes.logKind('nursing'));
    await app.tapText('Atur target');
    await app.tapText('ml per kg');
    await app.type('target-milk', '150');
    await app.tapText('Simpan');
    await app.tapText('Catat botol');
    await app.type('log-ml', '180');
    await app.tapText('Simpan');
    expect(find.text('180 dari 240 ml'), findsOneWidget);
    expect(find.text('Sisa 60 ml dari target hari ini.'), findsOneWidget);
  });

  testWidgets('KMC manual 5 jam 30 menit dari target 8 jam = 69%',
      (tester) async {
    final app = await _pump(tester, _baby());
    app.now = DateTime(2026, 12, 25, 20);
    await app.open(Routes.logKind('kmc'));
    await app.tapText('Atur target');
    await app.type('target-kmc', '8');
    await app.tapText('Simpan');
    await app.tapText('Isi manual');
    await app.type('log-hours', '5');
    await app.type('log-minutes', '30');
    await app.tapText('Simpan');
    expect(find.textContaining('melewati waktu sekarang'), findsOneWidget);

    await app.tap(find.byKey(const Key('log-time')));
    await app.tap(find.byIcon(Icons.keyboard_outlined));
    final inputs = find.descendant(
        of: find.byType(TimePickerDialog), matching: find.byType(EditableText));
    await tester.enterText(inputs.at(0), '10');
    await tester.enterText(inputs.at(1), '00');
    await app.tapText('OKE');
    await app.tapText('Simpan');
    expect(find.text('69% dari 8 jam, sisa 2 jam 30 menit.'), findsOneWidget);
  });

  testWidgets('pumping disimpan ke stok, dipakai, dan tercatat diminum',
      (tester) async {
    final app = await _pump(tester, _baby());
    await app.open(Routes.logKind('pumping'));
    await app.tapText('Catat perah ASI');
    await app.type('log-left', '40');
    await app.type('log-right', '60');
    await app.tapText('Simpan sebagai stok ASI perah');
    await app.tapText('Simpan');
    await app.tapText('Lihat stok ASI perah');
    expect(find.text('Baik sampai 29 Des pukul 10.00'), findsOneWidget);
    expect(find.text('Pakai ini dulu'), findsOneWidget);

    await app.tapText('Pakai');
    await app.tapText('Pakai dan catat minum');
    expect(find.text('Belum ada ASI perah yang disimpan.'), findsOneWidget);
    expect(app.entries.whereType<BottleFeed>().single.ml, 100);
  });

  testWidgets('ASIP kedaluwarsa hanya bisa dibuang', (tester) async {
    final app = await _pump(tester, _baby());
    await app.open(Routes.logForm('milkBag'));
    await app.type('log-ml', '100');
    await app.tapText('Suhu ruang');
    await app.tapText('Simpan');
    await app.open(Routes.logKind('milkBag'));
    await app.advance(const Duration(hours: 4));
    expect(find.text('Kedaluwarsa, jangan diberikan'), findsOneWidget);
    expect(find.text('Pakai'), findsNothing);
    expect(find.text('Pindah'), findsNothing);
    expect(find.text('Buang'), findsOneWidget);
  });

  testWidgets('bayi kembar: catat keduanya, tampil per bayi', (tester) async {
    final app = await _pump(tester, _baby(2));
    await app.open(Routes.logKind('diaper'));
    await app.tapText('Catat popok');
    await app.tapText('Keduanya');
    await app.tapText('Campur');
    await app.tapText('Simpan');
    expect(app.entries.map((e) => e.baby).toSet(), {1, 2});
    await app.tapText('Catat popok');
    await app.tapText('Simpan');
    expect(find.text('2 basah · 1 kotor'), findsOneWidget);
    await app.tapText('Bayi 2');
    expect(find.text('1 basah · 1 kotor'), findsOneWidget);
  });

  testWidgets(
      'berat tidak wajar minta konfirmasi, lalu bisa diubah dan dihapus',
      (tester) async {
    final app = await _pump(tester, _baby());
    await app.open(Routes.logKind('growth'));
    await app.tapText('Catat pertumbuhan');
    await app.tapText('Simpan');
    expect(find.text('Isi minimal satu ukuran.'), findsOneWidget);
    await app.type('log-weight', '300');
    await app.tapText('Simpan');
    expect(find.text('Apakah data ini benar?'), findsOneWidget);
    await app.tapText('Periksa lagi');
    expect(app.entries, isEmpty);
    await app.type('log-weight', '1750');
    await app.tapText('Simpan');

    await app.tap(find.text('1.750 g').last);
    await app.type('log-weight', '1800');
    await app.tapText('Simpan');
    expect((app.entries.single as GrowthMeasurement).weightGram, 1800);
    await app.tap(find.text('1.800 g').last);
    await app.tapText('Hapus catatan');
    await app.tapText('Hapus');
    expect(app.entries, isEmpty);
    expect(find.text('Belum ada catatan.'), findsOneWidget);
  });

  testWidgets('asam folat dan daftar persiapan di fase promil', (tester) async {
    final app = await _pump(tester, _promil);
    await app.tap(find.bySemanticsLabel(RegExp('^Catat Asam folat')));
    await app.tap(find.byKey(const Key('take-folicAcid')));
    expect(app.entries.single, isA<SupplementIntake>());
    await app.tap(find.byKey(const Key('undo-folicAcid')));
    expect(app.entries, isEmpty);

    await app.open(Routes.checklist);
    await app.tapText('Cek status vaksin');
    expect(app.container.read(checklistProvider), {'vaccine'});
  });

  testWidgets('catatan fase lain tidak bisa dibuka', (tester) async {
    final app = await _pump(tester, _promil);
    for (final route in [
      Routes.logKind('kick'),
      Routes.logForm('ngawur'),
      Routes.careTargets
    ]) {
      app.container.read(routerProvider).go(route);
      await tester.pumpAndSettle();
      expect(find.text('Halo, apa kabar?'), findsOneWidget, reason: route);
    }
  });

  testWidgets('sebelum 37 minggu anjuran darurat tampil tanpa menunggu pola',
      (tester) async {
    final app = await _pump(tester, _pregnant);
    await app.open(Routes.logKind('contraction'));
    expect(find.textContaining('belum 37 minggu'), findsOneWidget);
    app.canDial = false;
    await app.tapText('Telepon 119');
    expect(find.textContaining('Telepon tidak bisa dibuka'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await app.tapText('Kontraksi mulai');
      await app.advance(const Duration(minutes: 1));
      await app.tapText('Kontraksi selesai');
      await app.advance(const Duration(minutes: 20));
    }
    app.container.read(routerProvider).go(Routes.log);
    await tester.pumpAndSettle();
    expect(find.textContaining('Perlu perhatian'), findsOneWidget);
  });

  testWidgets('gerakan janin: salah ketuk bisa dikurangi, juga di ketukan 10',
      (tester) async {
    final app = await _pump(tester, _pregnant);
    await app.open(Routes.logKind('kick'));
    await app.tapText('Mulai hitung');
    for (var i = 0; i < 9; i++) {
      await app.tap(find.byKey(const Key('kick-tap')));
    }
    await app.tapText('Salah ketuk, kurangi 1');
    expect(find.text('8'), findsOneWidget);
    await app.tap(find.byKey(const Key('kick-tap')));
    await app.tap(find.byKey(const Key('kick-tap')));
    expect(app.entries, hasLength(1));
    await app.tapText('Salah ketuk');
    expect(app.entries, isEmpty);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('sesi gerakan yang kurang ditandai di tab Catat dan Beranda',
      (tester) async {
    final app = await _pump(tester, _pregnant);
    await app.open(Routes.logKind('kick'));
    await app.tapText('Mulai hitung');
    await app.advance(const Duration(hours: 3));
    for (final route in [Routes.log, Routes.home]) {
      app.container.read(routerProvider).go(route);
      await tester.pumpAndSettle();
      expect(find.textContaining('Perlu perhatian'), findsOneWidget,
          reason: route);
    }
  });

  testWidgets('tab Catat tidak menghitung ASI kedaluwarsa', (tester) async {
    final app = await _pump(tester, _baby());
    for (final (ml, place) in [('100', 'Suhu ruang'), ('80', 'Kulkas')]) {
      await app.open(Routes.logForm('milkBag'));
      await app.type('log-ml', ml);
      await app.tapText(place);
      await app.tapText('Simpan');
    }
    app.container.read(routerProvider).go(Routes.log);
    await app.advance(const Duration(hours: 5));
    expect(find.text('1 kantong siap pakai, 80 ml · 1 kedaluwarsa'),
        findsOneWidget);
  });

  testWidgets('isian yang belum disimpan tidak hilang diam-diam',
      (tester) async {
    final app = await _pump(tester, _baby());
    await app.open(Routes.logKind('growth'));
    await app.tapText('Catat pertumbuhan');
    await app.tap(find.byTooltip('Kembali'));
    expect(find.text('Catat pertumbuhan'), findsOneWidget);

    await app.tapText('Catat pertumbuhan');
    await app.type('log-weight', '1750');
    await app.tap(find.byTooltip('Kembali'));
    await app.tapText('Lanjut mengisi');
    expect(find.text('1750'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await app.tapText('Keluar');
    expect(find.text('Catat pertumbuhan'), findsOneWidget);
    expect(app.entries, isEmpty);
  });

  testWidgets('test pack positif menawarkan ganti fase', (tester) async {
    final app = await _pump(tester, _promil);
    await app.open(Routes.logForm('testResult'));
    await app.tapText('Positif');
    await app.tapText('Simpan');
    await app.open(Routes.logKind('testResult'));
    await app.tapText('Ganti ke fase Hamil');
    expect(find.text('Kapan perkiraan lahirnya?'), findsOneWidget);
  });

  for (final (name, data) in [
    ('promil', _promil),
    ('hamil', _pregnant),
    ('melahirkan', _baby(2)),
  ]) {
    testWidgets('semua layar $name muat di 320dp dengan teks besar',
        (tester) async {
      final app = await _pump(tester, data,
          textScale: 2, size: const Size(320, 700), pixelRatio: 1);
      expect(tester.takeException(), isNull);
      for (final kind in LogKind.values) {
        if (!kind.phases.contains(data.phase)) continue;
        await app.open(Routes.logKind(kind.name));
        expect(tester.takeException(), isNull, reason: 'halaman $kind');
        app.container.read(routerProvider).pop();
        await tester.pumpAndSettle();
        await app.open(Routes.logForm(kind.name));
        expect(tester.takeException(), isNull, reason: 'form $kind');
        app.container.read(routerProvider).pop();
        await tester.pumpAndSettle();
      }
    });
  }
}
