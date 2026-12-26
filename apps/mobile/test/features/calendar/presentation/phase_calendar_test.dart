import 'package:dekap/app/app.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/month_calendar.dart';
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

final _pregnant = PregnancyData(lmp: DateTime(2026, 10, 1));
BabyData _baby({int? weeks, int count = 1}) => BabyData(
    birthDate: DateTime(2026, 12, 1),
    gestationalWeeks: weeks,
    weightGram: 1600,
    babyCount: count);

Future<void> _open(WidgetTester tester, PhaseData data, String tooltip,
    {List<LogEntry> logs = const [],
    Size size = const Size(390, 844),
    double textScale = 1}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final profile = OnboardingProfile.withData(
      consent: Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
      data: data);
  await tester.pumpWidget(ProviderScope(overrides: [
    documentStoreProvider.overrideWithValue(InMemoryDocumentStore({
      OnboardingLocalDataSource.storageKey:
          OnboardingProfileModel.toJson(profile)
    })),
    periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
    logStoreProvider.overrideWithValue(InMemoryLogStore()),
    todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
    clockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 10)),
  ], child: const DekapApp()));
  await tester.pumpAndSettle();
  await ProviderScope.containerOf(tester.element(find.byType(DekapApp)))
      .read(logbookProvider.notifier)
      .apply(save: logs);
  await tester.scrollUntilVisible(find.byTooltip(tooltip), 200,
      scrollable: find.byType(Scrollable).first);
  await _tap(tester, find.byTooltip(tooltip));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _day(String day) =>
    find.descendant(of: find.byType(MonthCalendar), matching: find.text(day));

void main() {
  testWidgets('hamil: tanggal menampilkan usia kehamilan dan sisa hari',
      (tester) async {
    await _open(tester, _pregnant, 'Kalender kehamilan');
    expect(find.text('12 minggu 1 hari'), findsOneWidget);
    expect(find.text('195 hari'), findsOneWidget);

    await _tap(tester, _day('10'));
    expect(find.text('10 minggu'), findsOneWidget);

    await _tap(tester, find.text('Ke perkiraan lahir'));
    expect(find.text('Juli 2027'), findsOneWidget);
    expect(find.text('Hari perkiraan lahir'), findsOneWidget);
    expect(find.text('Catatan di tanggal ini'), findsNothing);

    await _tap(tester, find.text('Ke hari ini'));
    expect(find.text('Desember 2026'), findsWidgets);
  });

  testWidgets('bayi prematur: kedua usia tampil berdampingan', (tester) async {
    await _open(tester, _baby(weeks: 38 - 6), 'Kalender si kecil');
    expect(find.text('3 minggu 3 hari'), findsOneWidget);
    expect(find.text('Mulai 26 Januari 2027'), findsOneWidget);
    expect(find.text('Usia koreksi mulai'), findsOneWidget);

    await _tap(tester, find.byTooltip('Bulan berikutnya'));
    await _tap(tester, _day('27'));
    expect(find.text('0 minggu 1 hari'), findsOneWidget);
    await _tap(tester, _day('1'));
    expect(find.text('Genap 1 bulan'), findsOneWidget);
  });

  testWidgets('bayi cukup bulan: usia koreksi tidak ditampilkan',
      (tester) async {
    await _open(tester, _baby(weeks: 39), 'Kalender si kecil');
    expect(find.textContaining('koreksi'), findsNothing);
    await _tap(tester, find.byTooltip('Bulan sebelumnya'));
    await _tap(tester, _day('30'));
    expect(find.text('Si kecil belum lahir pada tanggal ini.'), findsOneWidget);
  });

  testWidgets('ringkasan catatan bayi kembar bisa dibuka', (tester) async {
    Diaper diaper(String id, int baby, int day) => Diaper(
        id: id,
        at: DateTime(2026, 12, day, 8),
        baby: baby,
        type: DiaperType.wet);
    await _open(tester, _baby(count: 2), 'Kalender si kecil', logs: [
      diaper('a', 1, 24),
      diaper('b', 2, 24),
      diaper('c', 2, 24),
    ]);
    expect(find.text('Belum ada catatan.'), findsOneWidget);

    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(RegExp('24 Desember 2026.*ada catatan')),
        findsOneWidget);
    semantics.dispose();

    final dot = find.descendant(
        of: find.byType(MonthCalendar), matching: find.byType(CalendarDot));
    expect(tester.getRect(dot).overlaps(tester.getRect(_day('24'))), isFalse);
    await _tap(tester, _day('24'));
    expect(tester.getRect(dot).overlaps(tester.getRect(_day('24'))), isFalse);
    expect(find.text('Popok · Bayi 1'), findsOneWidget);
    expect(find.text('2 kali'), findsOneWidget);

    await _tap(tester, find.text('Popok · Bayi 2'));
    expect(find.byType(MonthCalendar), findsNothing);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(
        ProviderScope.containerOf(tester.element(find.byType(DekapApp)))
            .read(selectedBabyProvider),
        2);
  });

  for (final (name, data, tooltip) in [
    ('hamil', _pregnant as PhaseData, 'Kalender kehamilan'),
    ('bayi', _baby(weeks: 32, count: 2) as PhaseData, 'Kalender si kecil'),
  ]) {
    testWidgets('$name: muat di 320dp dengan huruf 2x', (tester) async {
      await _open(tester, data, tooltip,
          size: const Size(320, 640), textScale: 2);
      await _tap(tester, _day('20'));
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Tampilkan di Beranda'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
