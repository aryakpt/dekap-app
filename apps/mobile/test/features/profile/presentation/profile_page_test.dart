import 'dart:convert';

import 'package:dekap/app/app.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _pumpProfile(
    WidgetTester tester, PhaseData data) async {
  tester.view.physicalSize = const Size(1080, 3600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final profile = OnboardingProfile.withData(
    consent: Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
    data: data,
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
  await _tap(tester, find.byTooltip('Profil'));
  return prefs;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

OnboardingProfile _saved(SharedPreferences prefs) =>
    OnboardingProfileModel.fromJson(
        jsonDecode(prefs.getString(OnboardingLocalDataSource.storageKey)!)
            as Map<String, Object?>);

final _promil =
    PromilData(lastPeriodStart: DateTime(2026, 12, 8), cycleLength: 28);

void main() {
  testWidgets('ubah data fase aktif lalu tampil di Profil', (tester) async {
    final prefs = await _pumpProfile(tester, _promil);
    expect(find.text('28 hari'), findsOneWidget);

    await _tap(tester, find.text('Ubah data'));
    await tester.enterText(find.widgetWithText(TextFormField, '28'), '99');
    await _tap(tester, find.text('Simpan'));
    expect(find.text('Isi antara 20–45 hari.'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '99'), '31');
    await _tap(tester, find.text('Simpan'));
    expect(find.text('31 hari'), findsOneWidget);
    expect((_saved(prefs).data as PromilData).cycleLength, 31);
    expect(_saved(prefs).history, isEmpty);
  });

  testWidgets(
      'promil ke hamil: HPHT terisi, perlu konfirmasi, riwayat tersimpan',
      (tester) async {
    final prefs = await _pumpProfile(tester, _promil);
    await _tap(tester, find.text('Ganti fase'));
    expect(find.text('Program hamil'), findsNothing);
    await _tap(tester, find.text('Hamil'));
    await _tap(tester, find.text('Lanjut'));
    expect(find.text('8 Desember 2026'), findsOneWidget);

    await _tap(tester, find.widgetWithText(FilledButton, 'Ganti fase'));
    await _tap(tester, find.text('Batal'));
    expect(_saved(prefs).phase, Phase.promil);

    await _tap(tester, find.widgetWithText(FilledButton, 'Ganti fase'));
    await _tap(tester, find.text('Ya, pindah'));
    expect(find.text('MINGGU'), findsOneWidget);
    expect(_saved(prefs).phase, Phase.hamil);
    expect(_saved(prefs).history.single.data, _promil);

    await _tap(tester, find.byTooltip('Profil'));
    expect(find.text('Riwayat fase'), findsOneWidget);
    expect(
        find.textContaining('Haid terakhir 8 Desember 2026'), findsOneWidget);
  });

  testWidgets('hamil ke melahirkan: usia kehamilan dihitung dari HPHT',
      (tester) async {
    final prefs =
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
    final baby = _saved(prefs).data as BabyData;
    expect((baby.gestationalWeeks, baby.gestationalDays), (33, 2));
    expect(find.text('USIA SEJAK LAHIR'), findsOneWidget);
  });

  testWidgets('izin analytics bisa diberikan dan dicabut', (tester) async {
    final prefs = await _pumpProfile(tester, _promil);
    await _tap(tester, find.byKey(const Key('profile-analytics')));
    expect(_saved(prefs).consent.analytics, isTrue);
    await _tap(tester, find.byKey(const Key('profile-analytics')));
    expect(_saved(prefs).consent.analytics, isFalse);
    expect(_saved(prefs).consent.analyticsChangedAt, isNotNull);
  });

  testWidgets('atur ulang butuh konfirmasi', (tester) async {
    final prefs = await _pumpProfile(tester, _promil);
    await _tap(tester, find.text('Atur ulang onboarding'));
    await _tap(tester, find.text('Batal'));
    expect(_saved(prefs).data, _promil);
    await _tap(tester, find.text('Atur ulang onboarding'));
    await _tap(tester, find.text('Hapus & ulang'));
    expect(prefs.getString(OnboardingLocalDataSource.storageKey), isNull);
    expect(find.text('Mulai'), findsOneWidget);
  });
}
