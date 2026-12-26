import 'dart:typed_data';

import 'package:dekap/app/app.dart';
import 'package:dekap/app/router.dart';
import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/report/domain/entities/report.dart';
import 'package:dekap/features/report/presentation/providers/report_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_pdf_sharer.dart';
import '../../support/in_memory_document_store.dart';
import '../../support/in_memory_log_store.dart';
import '../../support/in_memory_period_store.dart';

final _today = DateTime(2026, 12, 26);
final _twins = BabyData.of(birthDate: DateTime(2026, 9, 1), babies: const [
  Baby(number: 1, name: 'Arka'),
  Baby(number: 2, name: 'Bima'),
]);
final _loss = Loss(closedAt: DateTime(2026, 3, 1, 9), note: 'surat untuk dia');

class _App {
  final sharer = FakePdfSharer();
  final reports = <Report>[];
  late WidgetTester tester;

  Future<void> tapText(String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  ProviderContainer get container =>
      ProviderScope.containerOf(tester.element(find.byType(DekapApp)));

  Future<void> open(String route, {Object? extra}) async {
    container.read(routerProvider).push(route, extra: extra);
    await tester.pumpAndSettle();
  }
}

Future<_App> _pump(WidgetTester tester,
    {PhaseData? data,
    List<PhaseRecord> history = const [],
    Size size = const Size(360, 2400),
    double textScale = 1}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final app = _App()..tester = tester;
  await tester.pumpWidget(ProviderScope(
    overrides: [
      documentStoreProvider.overrideWithValue(InMemoryDocumentStore({
        OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
            OnboardingProfile.withData(
                consent:
                    Consent(acceptedAt: DateTime.utc(2026), analytics: false),
                data: data ?? _twins,
                history: history)),
      })),
      periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
      logStoreProvider.overrideWithValue(InMemoryLogStore()),
      pdfSharerProvider.overrideWithValue(app.sharer),
      reportRendererProvider.overrideWithValue((report) async {
        app.reports.add(report);
        return Uint8List(1);
      }),
      todayProvider.overrideWithValue(_today),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 26, 10)),
    ],
    child: const DekapApp(),
  ));
  await tester.pumpAndSettle();
  return app;
}

BottleFeed _bottle(int baby, DateTime at) => BottleFeed(
    id: '$baby$at', at: at, baby: baby, ml: 60, source: MilkSource.formula);

FilledButton _button(WidgetTester tester) =>
    tester.widget(find.widgetWithText(FilledButton, 'Buat dan bagikan'));

void main() {
  testWidgets('PDF dibuat dari Profil untuk bayi dan isi yang dipilih',
      (tester) async {
    final app = await _pump(tester);
    await app.container.read(logbookProvider.notifier).apply(save: [
      _bottle(1, DateTime(2026, 12, 25, 8)),
      _bottle(2, DateTime(2026, 12, 25, 9)),
      _bottle(2, DateTime(2026, 10, 1, 9)),
      Diaper(
          id: 'd',
          at: DateTime(2026, 12, 25, 10),
          baby: 2,
          type: DiaperType.wet),
    ]);
    await app.tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await app.tapText('Buat PDF catatan');
    expect(find.textContaining('PDF ini tidak terkunci'), findsOneWidget);
    await app.tapText('Bima');
    await app.tapText('Popok');
    await app.tapText('Buat dan bagikan');

    final report = app.reports.single;
    expect(report.sections.map((s) => s.title),
        ['Ringkasan per hari', 'Minum dari botol']);
    expect(report.sections.last.rows.single.last, '09.00 Formula 60 ml');
    expect(app.sharer.filenames, ['dekap-catatan-2026-12-26.pdf']);

    await app.tapText('Semua');
    await app.tapText('Buat dan bagikan');
    expect(app.reports.last.sections.last.rows.length, 2);
  });

  testWidgets('tanpa catatan tombolnya mati', (tester) async {
    final app = await _pump(tester);
    await app.open(Routes.report);
    expect(find.text('Tidak ada catatan di rentang ini.'), findsOneWidget);
    expect(_button(tester).onPressed, isNull);
  });

  testWidgets('gagal membagikan diberitahukan dan bisa dicoba lagi',
      (tester) async {
    final app = await _pump(tester);
    await app.container
        .read(logbookProvider.notifier)
        .apply(save: [_bottle(1, DateTime(2026, 12, 25, 8))]);
    await app.open(Routes.report);
    app.sharer.failing = true;
    await app.tapText('Buat dan bagikan');
    expect(find.textContaining('PDF belum jadi'), findsOneWidget);
    expect(_button(tester).onPressed, isNotNull);
  });

  testWidgets('riwayat fase bisa dipilih, Kenangan tidak ikut di daftar',
      (tester) async {
    final app = await _pump(tester, history: [
      PhaseRecord(
          data: PregnancyData(lmp: DateTime(2026, 1, 1)),
          endedAt: DateTime(2026, 3, 1),
          loss: _loss),
      PhaseRecord(
          data: PromilData(
              lastPeriodStart: DateTime(2026, 4, 1), cycleLength: 28),
          endedAt: DateTime(2026, 5, 1)),
    ]);
    await app.open(Routes.report);
    expect(find.text('Hamil'), findsNothing);
    await app.tapText('Program hamil');
    await app.tapText('Buat dan bagikan');
    expect(app.reports.single.sections.single.title, 'Haid');
    expect(app.reports.single.period, '1 April 2026 – 1 Mei 2026');
  });

  testWidgets('Kenangan dibuka dari halamannya, catatan pribadi tidak otomatis',
      (tester) async {
    final app = await _pump(tester, history: [
      PhaseRecord(
          data: PregnancyData(lmp: DateTime(2026, 1, 1)),
          endedAt: DateTime(2026, 3, 1),
          loss: _loss),
    ]);
    await app.open(Routes.memories);
    await app.tapText('Simpan sebagai PDF');
    await app.tapText('Buat dan bagikan');
    expect(app.reports.last.note, isEmpty);
    await app.tapText('Catatan pribadi');
    await app.tapText('Buat dan bagikan');
    expect(app.reports.last.note, 'surat untuk dia');
  });

  testWidgets('muat di layar kecil dengan huruf besar', (tester) async {
    final app =
        await _pump(tester, size: const Size(320, 568), textScale: 2, history: [
      PhaseRecord(
          data: PregnancyData(lmp: DateTime(2025, 12, 1)),
          endedAt: DateTime(2026, 9, 1)),
    ]);
    await app.container
        .read(logbookProvider.notifier)
        .apply(save: [_bottle(1, DateTime(2026, 12, 25, 8))]);
    await app.open(Routes.report);
    await tester.dragUntilVisible(find.textContaining('PDF ini tidak'),
        find.byType(ListView).last, const Offset(0, -200));
    expect(tester.takeException(), isNull);
  });
}
