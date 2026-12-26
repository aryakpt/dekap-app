import 'package:dekap/app/app.dart';
import 'package:dekap/app/router.dart';
import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';
import '../../../support/in_memory_period_store.dart';

final _pregnancy = PregnancyData(lmp: DateTime(2026, 9, 1));
final _baby = BabyData(birthDate: DateTime(2026, 12, 1), weightGram: 3000);

class _App {
  _App(this.tester, this.documents, this.logs);

  final WidgetTester tester;
  final InMemoryDocumentStore documents;
  final InMemoryLogStore logs;
  final dialed = <String>[];

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(DekapApp)));

  OnboardingProfile get profile => container.read(savedProfileProvider)!;

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));
  Future<void> tab(String name) => tap(find.byTooltip(name));

  Future<void> open(String route) async {
    container.read(routerProvider).push(route);
    await tester.pumpAndSettle();
  }

  Future<void> log(LogEntry entry) =>
      container.read(logbookProvider.notifier).apply(save: [entry]);
}

Future<_App> _pump(WidgetTester tester, PhaseData data,
    {Size size = const Size(360, 2400), double textScale = 1}) async {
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
      InMemoryLogStore());
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(app.documents),
      periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
      logStoreProvider.overrideWithValue(app.logs),
      todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 10)),
      openDialerProvider.overrideWithValue((number) async {
        app.dialed.add(number);
        return true;
      }),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return app;
}

Future<void> _endPregnancy(_App app) async {
  await app.tab('Profil');
  await app.tapText('Ganti fase');
  await app.tapText('Kehamilan berakhir');
  await app.tester
      .enterText(find.byKey(const Key('loss-note')), 'Selalu di hati');
  await app.tapText('Simpan ke Kenangan');
}

final _vitamin = SupplementIntake(
    id: 'v', at: DateTime(2026, 10, 1, 8), type: SupplementType.folicAcid);

void main() {
  testWidgets('kehamilan berakhir: Beranda tenang, catatan masuk Kenangan',
      (tester) async {
    final app = await _pump(tester, _pregnancy);
    await app.log(_vitamin);
    await app.container
        .read(timersProvider.notifier)
        .put(KickTimer(startedAt: DateTime(2026, 12, 25, 9)));
    await _endPregnancy(app);

    expect(find.text('Kami turut berduka'), findsOneWidget);
    for (final hidden in ['trimester', 'Trimester', 'janin', 'Kehamilan']) {
      expect(find.textContaining(hidden), findsNothing);
    }
    expect(app.container.read(timersProvider), isEmpty);
    await app.tapText('Telepon 119, lalu pilih 8');
    expect(app.dialed, ['119']);

    await app.tab('Catat');
    expect(find.text('Gejala'), findsOneWidget);
    expect(find.text('Gerakan janin'), findsNothing);

    await app.tab('Profil');
    expect(find.text('Ubah data'), findsNothing);
    expect(find.text('Riwayat fase'), findsNothing);
    await app.tapText('Kenangan');
    expect(find.text('Selalu di hati'), findsOneWidget);
    await app.tapText('Buka 1 catatan harian');
    expect(find.textContaining('Asam folat'), findsOneWidget);
  });

  testWidgets('batal dalam 7 hari mengembalikan kehamilan', (tester) async {
    final app = await _pump(tester, _pregnancy);
    await _endPregnancy(app);
    await app.tab('Profil');
    await app.tapText('Kembali ke Hamil');
    await app.tapText('Ya, kembali');
    expect(app.profile.data, _pregnancy);
    expect(find.text('Kenangan'), findsNothing);
    expect(find.text('Kembali ke Hamil'), findsNothing);
  });

  testWidgets('hapus Kenangan butuh dua langkah dan bisa diulang bila gagal',
      (tester) async {
    final app = await _pump(tester, _pregnancy);
    await app.log(_vitamin);
    await _endPregnancy(app);
    await app.tab('Profil');
    await app.tapText('Kenangan');

    await app.tapText('Hapus permanen');
    await app.tapText('Simpan saja');
    await app.tapText('Hapus permanen');
    await app.tapText('Lanjut');
    await app.tapText('Batal');
    expect(app.profile.memories, hasLength(1));

    app.documents.failing = true;
    await app.tapText('Hapus permanen');
    await app.tapText('Lanjut');
    await app.tapText('Ya, hapus');
    expect(find.textContaining('belum terhapus semua'), findsOneWidget);
    expect(app.profile.memories, hasLength(1));

    app.documents.failing = false;
    await app.tapText('Hapus permanen');
    await app.tapText('Lanjut');
    await app.tapText('Ya, hapus');
    expect(app.profile.memories, isEmpty);
    expect(app.profile.undo, isNull);
    expect(app.logs.readAll(), isEmpty);
    expect(find.text('Tidak ada yang tersimpan di sini.'), findsOneWidget);
  });

  testWidgets('gagal menyimpan: isian tetap dan bisa dicoba lagi',
      (tester) async {
    final app = await _pump(tester, _pregnancy);
    app.documents.failing = true;
    await _endPregnancy(app);
    expect(find.textContaining('belum tersimpan'), findsOneWidget);
    expect(find.text('Selalu di hati'), findsOneWidget);
    expect(app.profile.phase, Phase.hamil);
    app.documents.failing = false;
    await app.tapText('Simpan ke Kenangan');
    expect(app.profile.phase, Phase.pemulihan);
  });

  testWidgets('mulai program hamil lagi: catatan lama tidak ikut tampil',
      (tester) async {
    final app = await _pump(tester, _pregnancy);
    await app.log(_vitamin);
    await _endPregnancy(app);
    await app.tab('Profil');
    await app.tapText('Ganti fase');
    expect(find.textContaining('Tidak perlu buru-buru'), findsOneWidget);
    expect(find.text('Pemulihan'), findsNothing);
    await app.container.read(profileActionsProvider).switchTo(
        PromilData(lastPeriodStart: DateTime(2026, 12, 20), cycleLength: 28));
    await tester.pumpAndSettle();
    expect(app.container.read(activeLogsProvider), isEmpty);
  });

  testWidgets('kehilangan bayi dari fase melahirkan', (tester) async {
    final app = await _pump(tester, _baby);
    await app.tab('Profil');
    await app.tapText('Ganti fase');
    await app.tapText('Kami kehilangan bayi kami');
    await app.tapText('Simpan ke Kenangan');
    expect(find.text('Segera ke dokter kalau ada'), findsOneWidget);
    expect(find.textContaining('kecil'), findsNothing);
  });

  testWidgets('selesai menyusui lalu mulai lagi', (tester) async {
    final app = await _pump(tester, _baby);
    await app.tab('Profil');
    await app.tapText('Selesai menyusui');
    await app.tapText('Ya, selesai');
    expect(find.textContaining('25 Desember 2026'), findsOneWidget);

    await app.tab('Beranda');
    expect(find.text('Botol'), findsOneWidget);
    await app.tab('Catat');
    expect(find.text('Menyusui'), findsNothing);
    expect(find.text('Perah ASI'), findsNothing);
    await app.tapText('Minum dari botol');
    expect(find.text('Isi manual'), findsNothing);
    expect(find.text('Catat botol'), findsOneWidget);
    await app.tap(find.byTooltip('Kembali'));

    await app.tab('Profil');
    await app.tapText('Mulai menyusui lagi');
    await app.tab('Catat');
    expect(find.text('Menyusui'), findsOneWidget);
    expect(find.text('Minum dari botol'), findsNothing);
  });

  testWidgets('semua layar muat di 320dp dengan huruf 2x', (tester) async {
    final app = await _pump(tester, _pregnancy,
        size: const Size(320, 568), textScale: 2);
    await app.log(_vitamin);
    await app.open(Routes.switchPhase);
    expect(tester.takeException(), isNull);
    await app.open(Routes.endPhase);
    expect(tester.takeException(), isNull);
    await app.tapText('Simpan ke Kenangan');
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await app.tab('Profil');
    expect(tester.takeException(), isNull);
    await app.open(Routes.memories);
    await app.tapText('Hapus permanen');
    expect(tester.takeException(), isNull);
  });
}
