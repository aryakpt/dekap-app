import 'dart:convert';

import 'package:dekap/app/app.dart';
import 'package:dekap/app/shell/app_shell.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpOnboarded(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final profile = OnboardingProfile(
    consent: Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
    phase: Phase.hamil,
    pregnancy: PregnancyData(lmp: DateTime(2026, 10, 1)),
  );
  SharedPreferences.setMockInitialValues({
    OnboardingLocalDataSource.storageKey:
        jsonEncode(OnboardingProfileModel.toJson(profile)),
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
      ],
      child: const DekapApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('bottom navigation menampilkan lima tab', (tester) async {
    await _pumpOnboarded(tester);
    expect(find.byType(DekapNavBar), findsOneWidget);
    for (final label in ['Beranda', 'Catat', 'Grafik', 'Jadwal', 'Profil']) {
      expect(find.byTooltip(label), findsOneWidget);
    }
  });

  testWidgets(
      'pindah tab menampilkan halaman tujuan dan posisi scroll Beranda terjaga',
      (tester) async {
    await _pumpOnboarded(tester);
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(offset, greaterThan(0));

    await tester.tap(find.byTooltip('Grafik'));
    await tester.pumpAndSettle();
    expect(find.text('Grafik pertumbuhan'), findsOneWidget);

    await tester.tap(find.byTooltip('Beranda'));
    await tester.pumpAndSettle();
    expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        offset);
  });

  testWidgets('tombol tengah yang menonjol membuka Catat', (tester) async {
    await _pumpOnboarded(tester);
    expect(AppShell.items[2].label, 'Catat');
    expect(AppShell.items[2].emphasized, isTrue);
    final button = tester.getRect(find.byTooltip('Catat'));
    await tester.tapAt(button.topCenter + const Offset(0, 8));
    await tester.pumpAndSettle();
    expect(find.text('Catatan harian'), findsOneWidget);
  });

  testWidgets('bottom navigation muat di layar 320dp dengan teks besar',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: DekapTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: DekapNavBar(
              items: AppShell.items,
              currentIndex: index,
              onSelected: (i) => setState(() => index = i),
            ),
          ),
        ),
      ),
    );
    for (final item in AppShell.items) {
      await tester.tap(find.byTooltip(item.label));
      await tester.pumpAndSettle();
      expect(find.text(item.label), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('onboarding tidak menampilkan bottom navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const DekapApp()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DekapNavBar), findsNothing);
  });
}
