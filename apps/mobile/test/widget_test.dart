import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Katalog design system tampil dan bisa ganti tema',
      (tester) async {
    await tester.pumpWidget(const DekapApp());
    expect(find.text('Design System Dekap'), findsOneWidget);

    await tester.tap(find.byTooltip('Ganti tema'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).extension<DekapColors>(), isNotNull);
  });

  test('Light dan Dark memakai token semantic yang berbeda', () {
    expect(
        DekapTheme.light.scaffoldBackgroundColor, DekapColors.light.background);
    expect(
        DekapTheme.dark.scaffoldBackgroundColor, DekapColors.dark.background);
    expect(DekapColors.light.primary, isNot(DekapColors.dark.primary));
  });
}
