import 'package:dekap/app/bootstrap.dart';
import 'package:dekap/core/storage/local_stores.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/in_memory_document_store.dart';
import '../support/in_memory_log_store.dart';
import '../support/in_memory_period_store.dart';

LocalStores _stores() => LocalStores(
    documents: InMemoryDocumentStore(),
    periods: InMemoryPeriodStore(),
    logs: InMemoryLogStore());

const _error = StorageException(StorageFailure.keyMissing);

void main() {
  testWidgets('penyimpanan terbuka langsung masuk aplikasi', (tester) async {
    await tester
        .pumpWidget(Bootstrap(open: () async => _stores(), erase: () async {}));
    await tester.pumpAndSettle();
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('gagal dibuka lalu berhasil saat dicoba lagi', (tester) async {
    var attempts = 0;
    var erased = false;
    await tester.pumpWidget(Bootstrap(
      open: () async => ++attempts < 2 ? throw _error : _stores(),
      erase: () async => erased = true,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Data belum bisa dibuka'), findsOneWidget);
    expect(find.textContaining('keyMissing'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai'), findsOneWidget);
    expect(erased, isFalse);
  });

  testWidgets('data hanya dihapus setelah dikonfirmasi', (tester) async {
    var erased = false;
    await tester.pumpWidget(Bootstrap(
      open: () async => erased ? _stores() : throw _error,
      erase: () async => erased = true,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hapus data dan mulai ulang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(erased, isFalse);

    await tester.tap(find.text('Hapus data dan mulai ulang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus & mulai ulang'));
    await tester.pumpAndSettle();
    expect(erased, isTrue);
    expect(find.text('Mulai'), findsOneWidget);
  });
}
