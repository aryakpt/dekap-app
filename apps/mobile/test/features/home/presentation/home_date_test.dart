import 'package:dekap/app/app.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/month_calendar.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';
import '../../../support/in_memory_period_store.dart';

final _consent =
    Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false);

Future<void> _pump(WidgetTester tester, OnboardingProfile profile,
    {double height = 2400}) async {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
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
}

Future<void> _tapDay(WidgetTester tester, String day) async {
  await tester.tap(find.text(day));
  await tester.pumpAndSettle();
}

OnboardingProfile _hamil(DateTime lmp) => OnboardingProfile(
    consent: _consent, phase: Phase.hamil, pregnancy: PregnancyData(lmp: lmp));

void main() {
  testWidgets('hari lampau dan mendatang di strip mengubah PhaseHero',
      (tester) async {
    await _pump(tester, _hamil(DateTime(2026, 10, 1)));
    expect(find.text('lebih 1 hari · Trimester 1'), findsOneWidget);
    expect(find.text('Kembali ke hari ini'), findsNothing);

    await _tapDay(tester, '21');
    expect(find.text('Senin, 21 Des 2026'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.text('lebih 4 hari · Trimester 1'), findsOneWidget);
    expect(find.text('199 hari sebelum perkiraan lahir 8 Juli 2027'),
        findsOneWidget);

    await _tapDay(tester, '27');
    expect(find.text('lebih 3 hari · Trimester 1'), findsOneWidget);

    await tester.tap(find.text('Kembali ke hari ini'));
    await tester.pumpAndSettle();
    expect(find.text('Jumat, 25 Des 2026'), findsOneWidget);
    expect(find.text('Perkiraan lahir 8 Juli 2027 · 195 hari lagi'),
        findsOneWidget);
  });

  testWidgets('pergantian tanggal dianimasikan', (tester) async {
    await _pump(tester, _hamil(DateTime(2026, 10, 1)));
    await tester.tap(find.text('21'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.text('lebih 1 hari · Trimester 1'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('lebih 1 hari · Trimester 1'), findsNothing);
  });

  testWidgets('animasi dilewati bila reduced-motion aktif', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pump(tester, _hamil(DateTime(2026, 10, 1)));
    await tester.tap(find.text('21'));
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('lebih 4 hari · Trimester 1'), findsOneWidget);
    expect(find.text('lebih 1 hari · Trimester 1'), findsNothing);
  });

  testWidgets('tanggal dari kalender memindahkan strip dan PhaseHero',
      (tester) async {
    await _pump(tester, _hamil(DateTime(2026, 10, 1)));
    await tester.tap(find.byTooltip('Kalender kehamilan'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(MonthCalendar), matching: find.text('10')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tampilkan di Beranda'));
    await tester.tap(find.text('Tampilkan di Beranda'));
    await tester.pumpAndSettle();

    expect(find.text('Kamis, 10 Des 2026'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    expect(find.text('Trimester 1'), findsOneWidget);
  });

  testWidgets('hamil: sebelum HPHT tidak menampilkan angka minus',
      (tester) async {
    await _pump(tester, _hamil(DateTime(2026, 12, 23)));
    await _tapDay(tester, '22');
    expect(find.text('–'), findsOneWidget);
    expect(find.textContaining('Sebelum hari pertama'), findsOneWidget);
  });

  testWidgets('hamil: tepat 44 minggu masih dihitung', (tester) async {
    await _pump(tester, _hamil(DateTime(2026, 2, 22)), height: 3600);
    await _tapDay(tester, '27');
    expect(find.text('44'), findsOneWidget);
  });

  testWidgets('hamil: lewat 44 minggu menampilkan keterangan', (tester) async {
    await _pump(tester, _hamil(DateTime(2026, 2, 21)), height: 3600);
    await _tapDay(tester, '27');
    expect(find.textContaining('Sudah melewati'), findsOneWidget);
  });

  testWidgets('promil: sebelum haid terakhir menampilkan keterangan',
      (tester) async {
    await _pump(
      tester,
      OnboardingProfile(
        consent: _consent,
        phase: Phase.promil,
        promil: PromilData(
            lastPeriodStart: DateTime(2026, 12, 23), cycleLength: 28),
      ),
    );
    await _tapDay(tester, '24');
    expect(find.text('2'), findsOneWidget);
    await _tapDay(tester, '22');
    expect(find.textContaining('Sebelum haid pertama'), findsOneWidget);
  });

  testWidgets('bayi: sebelum tanggal lahir menampilkan keterangan',
      (tester) async {
    await _pump(
      tester,
      OnboardingProfile(
        consent: _consent,
        phase: Phase.melahirkan,
        baby: BabyData(birthDate: DateTime(2026, 12, 23), weightGram: 3000),
      ),
    );
    await _tapDay(tester, '22');
    expect(find.textContaining('belum lahir'), findsOneWidget);
  });
}
