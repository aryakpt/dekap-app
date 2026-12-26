import 'package:dekap/app/app.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/home/presentation/widgets/week_strip.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/in_memory_document_store.dart';
import '../support/in_memory_log_store.dart';
import '../support/in_memory_period_store.dart';

Future<void> _pump(WidgetTester tester) async {
  final profile = OnboardingProfile(
    consent: Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
    phase: Phase.hamil,
    pregnancy: PregnancyData(lmp: DateTime(2026, 10, 1)),
  );
  await tester.pumpWidget(ProviderScope(overrides: [
    documentStoreProvider.overrideWithValue(InMemoryDocumentStore({
      OnboardingLocalDataSource.storageKey:
          OnboardingProfileModel.toJson(profile)
    })),
    periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
    logStoreProvider.overrideWithValue(InMemoryLogStore()),
    todayProvider.overrideWithValue(DateTime(2026, 12, 25)),
  ], child: const DekapApp()));
  await tester.pumpAndSettle();
}

/// Menekan Tab sampai fokus masuk ke dalam [target].
Future<bool> _tabInto(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 40; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || target.evaluate().isEmpty) continue;
    final wanted = target.evaluate().single;
    var inside = false;
    focused.visitAncestorElements((e) {
      inside = e == wanted;
      return !inside;
    });
    if (inside) return true;
  }
  return false;
}

bool _ringVisible(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(find.descendant(
        of: find.byType(FocusRing), matching: find.byType(DecoratedBox)))
    .any((box) =>
        box.position == DecorationPosition.foreground &&
        (box.decoration as BoxDecoration).border != null);

void main() {
  testWidgets('tab navigasi bisa dibuka dengan keyboard', (tester) async {
    await _pump(tester);
    expect(_ringVisible(tester), isFalse);
    expect(await _tabInto(tester, find.byTooltip('Profil')), isTrue);
    expect(_ringVisible(tester), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Fase saat ini'), findsOneWidget);
  });

  testWidgets('tanggal di strip minggu bisa dipilih dengan keyboard',
      (tester) async {
    await _pump(tester);
    expect(await _tabInto(tester, find.byType(WeekStrip)), isTrue);
    expect(_ringVisible(tester), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Kembali ke hari ini'), findsOneWidget);
  });

  test('cincin fokus terlihat jelas di atas latar halaman dan kartu', () {
    for (final c in [DekapColors.light, DekapColors.dark]) {
      for (final surface in [c.background, c.surface]) {
        final a = c.focusRing.computeLuminance() + 0.05;
        final b = surface.computeLuminance() + 0.05;
        expect(a > b ? a / b : b / a, greaterThanOrEqualTo(3));
      }
    }
  });
}
