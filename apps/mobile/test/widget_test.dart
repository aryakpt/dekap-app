import 'package:dekap/app/app.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/in_memory_document_store.dart';
import 'support/in_memory_log_store.dart';
import 'support/in_memory_period_store.dart';

void main() {
  test('Light dan Dark memakai token semantic yang berbeda', () {
    expect(
        DekapTheme.light.scaffoldBackgroundColor, DekapColors.light.background);
    expect(
        DekapTheme.dark.scaffoldBackgroundColor, DekapColors.dark.background);
    expect(DekapColors.light.primary, isNot(DekapColors.dark.primary));
  });

  testWidgets('Aplikasi baru dibuka menampilkan layar sambutan',
      (tester) async {
    final store = InMemoryDocumentStore();
    await tester.pumpWidget(
      ProviderScope(overrides: [
        documentStoreProvider.overrideWithValue(store),
        periodStoreProvider.overrideWithValue(InMemoryPeriodStore()),
        logStoreProvider.overrideWithValue(InMemoryLogStore())
      ], child: const DekapApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mulai'), findsOneWidget);
  });
}
