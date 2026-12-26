import 'dart:async';

import 'package:dekap/app/bootstrap.dart';
import 'package:dekap/app/splash_page.dart';
import 'package:dekap/core/storage/local_stores.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:flutter/widgets.dart';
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

  testWidgets('layar pembuka tampil dulu, lalu berganti ke aplikasi',
      (tester) async {
    await tester
        .pumpWidget(Bootstrap(open: () async => _stores(), erase: () async {}));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text('Mulai'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(SplashPage), findsNothing);
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('layar pembuka menunggu penyimpanan yang lambat', (tester) async {
    final opening = Completer<LocalStores>();
    await tester
        .pumpWidget(Bootstrap(open: () => opening.future, erase: () async {}));
    await tester.pumpAndSettle();
    expect(find.byType(SplashPage), findsOneWidget);

    opening.complete(_stores());
    await tester.pumpAndSettle();
    expect(find.text('Mulai'), findsOneWidget);
  });

  testWidgets('layar pembuka muat di layar kecil dengan huruf besar',
      (tester) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..textScaleFactorTestValue = 2
      ..accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final opening = Completer<LocalStores>();
    await tester
        .pumpWidget(Bootstrap(open: () => opening.future, erase: () async {}));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SplashPage), findsOneWidget);
  });
}
