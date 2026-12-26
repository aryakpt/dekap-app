import 'package:dekap/app/app.dart';
import 'package:dekap/app/router.dart';
import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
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

const _arka = Baby(number: 1, name: 'Arka', weightGram: 1400);
const _bima = Baby(number: 2, name: 'Bima', weightGram: 1250);

BabyData _twins([List<Baby> babies = const [_arka, _bima]]) =>
    BabyData.of(birthDate: DateTime(2026, 12, 1), babies: babies);

BottleFeed _bottle(String id, int baby) => BottleFeed(
    id: id,
    at: DateTime(2026, 12, 20, 8),
    baby: baby,
    ml: 30,
    source: MilkSource.formula);

final _pumping =
    Pumping(id: 'p', at: DateTime(2026, 12, 20, 9), leftMl: 40, rightMl: 40);

class _App {
  _App(this.tester, this.logs);

  final WidgetTester tester;
  final InMemoryLogStore logs;

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(DekapApp)));
  OnboardingProfile get profile => container.read(savedProfileProvider)!;
  ProfileActions get actions => container.read(profileActionsProvider);
  Iterable<String> get activeIds =>
      container.read(activeLogsProvider).map((e) => e.id);

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> enter(String key, String text) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pumpAndSettle();
  }

  Future<void> open(String route) async {
    container.read(routerProvider).push(route);
    await tester.pumpAndSettle();
  }

  Future<void> logAll() => container
      .read(logbookProvider.notifier)
      .apply(save: [_bottle('a', 1), _bottle('b', 2), _pumping]);
}

Future<_App> _pump(WidgetTester tester, PhaseData data,
    {Size size = const Size(360, 2400), double textScale = 1}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final app = _App(tester, InMemoryLogStore());
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(InMemoryDocumentStore({
        OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
            OnboardingProfile.withData(
                consent: Consent(
                    acceptedAt: DateTime.utc(2026, 8, 1), analytics: false),
                data: data)),
      })),
      periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
      logStoreProvider.overrideWithValue(app.logs),
      todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 10)),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testWidgets('data lama dilengkapi per bayi, nama tampil di catatan',
      (tester) async {
    final app = await _pump(tester,
        _twins(const [Baby(number: 1, weightGram: 1400), Baby(number: 2)]));
    await app.open(Routes.editPhase);
    await app.enter('baby-name', 'Arka');
    await app.enter('baby-name-2', 'arka ');
    await app.tapText('Simpan');
    expect(find.textContaining('sama dengan saudaranya'), findsWidgets);
    expect(app.profile.baby!.babies.first.name, isEmpty);

    await app.enter('baby-name-2', 'Bima');
    await app.enter('weight-2', '1250');
    await app.tapText('Simpan');
    expect(app.profile.baby!.babies, const [_arka, _bima]);

    await app.open(Routes.logKind(LogKind.growth.name));
    expect(app.container.read(latestWeightProvider), 1400);
    await app.tapText('Bima');
    expect(app.container.read(latestWeightProvider), 1250);
  });

  testWidgets('berat saudara boleh kosong untuk data lama', (tester) async {
    final app = await _pump(tester,
        _twins(const [Baby(number: 1, weightGram: 1400), Baby(number: 2)]));
    await app.open(Routes.editPhase);
    await app.enter('baby-name', 'Arka');
    await app.tapText('Simpan');
    expect(app.profile.baby!.babies, const [_arka, Baby(number: 2)]);
  });

  testWidgets('kehilangan satu bayi: saudaranya tetap di Beranda',
      (tester) async {
    final app = await _pump(tester, _twins());
    await app.logAll();
    await app.container.read(timersProvider.notifier).put(NursingTimer.start(
        DateTime(2026, 12, 25, 9), const [1, 2], BreastSide.left));
    await app.open(Routes.endPhase);
    await app.tapText('Simpan ke Kenangan');
    expect(find.text('Pilih dulu bayinya.'), findsOneWidget);
    expect(app.profile.memories, isEmpty);

    await app.tapText('Arka');
    expect(find.textContaining('Catatan Bima tetap ada'), findsOneWidget);
    await app.tapText('Simpan ke Kenangan');

    expect(app.profile.phase, Phase.melahirkan);
    expect(app.profile.baby!.babies, const [_bima]);
    expect(app.container.read(selectedBabyProvider), 2);
    expect(app.activeIds, unorderedEquals(['b', 'p']));
    final timer =
        app.container.read(timersProvider)[LogKind.nursing]! as NursingTimer;
    expect(timer.babies, [2]);

    await app.open(Routes.memories);
    expect(find.text('Arka'), findsOneWidget);
    expect(find.text('Buka 1 catatan harian'), findsOneWidget);
    await app.open(Routes.editPhase);
    expect(find.text('Jumlah bayi'), findsNothing);
    expect(find.text('Bima'), findsOneWidget);
  });

  testWidgets('batal mengembalikan bayi tanpa membuang ubahan saudaranya',
      (tester) async {
    final app = await _pump(tester, _twins());
    await app.actions.endWithLoss(babies: {1});
    const heavier = Baby(number: 2, name: 'Bima', weightGram: 1300);
    await app.actions.updateData(app.profile.baby!.withBabies([heavier]));
    await tester.pumpAndSettle();
    await app.tap(find.byTooltip('Profil'));
    await app.tapText('Kembalikan catatan Arka');
    await app.tapText('Ya, kembalikan');
    expect(app.profile.baby!.babies, const [_arka, heavier]);
    expect(app.profile.memories, isEmpty);
  });

  testWidgets('hapus Kenangan hanya menghapus catatan bayi itu',
      (tester) async {
    final app = await _pump(tester, _twins());
    await app.logAll();
    final targets = app.container.read(careTargetsProvider.notifier);
    await targets.set(1, const CareTargets(milkMlPerDay: 200));
    await targets.set(2, const CareTargets(milkMlPerDay: 300));
    await app.actions.endWithLoss(babies: {1});
    await app.actions.deleteMemory(app.profile.memories.single.loss!);
    await tester.pumpAndSettle();
    expect(app.logs.readAll().map((e) => e.id), unorderedEquals(['b', 'p']));
    expect(app.container.read(careTargetsProvider).keys, [2]);
  });

  testWidgets('kehilangan bayi kedua kemudian menutup fase', (tester) async {
    final app = await _pump(tester, _twins());
    await app.logAll();
    await app.actions.endWithLoss(babies: {1});
    await app.actions.endWithLoss();
    await tester.pumpAndSettle();
    expect(app.profile.phase, Phase.pemulihan);
    expect(app.profile.memories, hasLength(2));
    expect(app.activeIds, isEmpty);
  });

  testWidgets('layar kembar muat di 320dp dengan huruf 2x', (tester) async {
    const long = 'Muhammad Arkananta Pradipta Wi';
    final app = await _pump(tester,
        _twins(const [Baby(number: 1, name: long, weightGram: 1400), _bima]),
        size: const Size(320, 568), textScale: 2);
    await app.logAll();
    for (final route in [
      Routes.editPhase,
      Routes.logKind(LogKind.bottle.name),
      Routes.endPhase,
    ]) {
      await app.open(route);
      await tester.drag(find.byType(ListView).last, const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
    }
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(find.widgetWithText(FilterChip, long),
        find.byType(ListView).last, const Offset(0, -100));
    await app.tap(find.widgetWithText(FilterChip, long));
    await app.tapText('Simpan ke Kenangan');
    await app.tap(find.byTooltip('Profil'));
    expect(tester.takeException(), isNull);
    await app.open(Routes.memories);
    await app.tapText('Buka 1 catatan harian');
    expect(tester.takeException(), isNull);
  });
}
