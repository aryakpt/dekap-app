import 'dart:async';
import 'dart:ui' as ui;

import 'package:dekap/app/bootstrap.dart';
import 'package:dekap/app/splash_page.dart';
import 'package:dekap/core/storage/local_stores.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

import '../support/in_memory_document_store.dart';
import '../support/in_memory_log_store.dart';
import '../support/in_memory_period_store.dart';

LocalStores _stores() => LocalStores(
    documents: InMemoryDocumentStore(),
    periods: InMemoryPeriodStore(),
    logs: InMemoryLogStore());

LocalStores _filledStores() => LocalStores(
    documents: InMemoryDocumentStore({
      OnboardingLocalDataSource.storageKey: OnboardingProfileModel.toJson(
          OnboardingProfile.withData(
              consent: Consent(
                  acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
              data: PromilData(
                  lastPeriodStart: DateTime(2026, 12, 8), cycleLength: 28)))
    }),
    periods: InMemoryPeriodStore(),
    logs: InMemoryLogStore());

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openDeletePage(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await _tap(tester, find.byTooltip('Profil'));
  await tester.scrollUntilVisible(find.text('Hapus semua data'), 200,
      scrollable: find.byType(Scrollable).last);
  await _tap(tester, find.text('Hapus semua data'));
}

const _error = StorageException(StorageFailure.keyMissing);

void main() {
  testWidgets('bilah status transparan sejak layar pembuka', (tester) async {
    final opening = Completer<LocalStores>();
    await tester
        .pumpWidget(Bootstrap(open: () => opening.future, erase: () async {}));
    await tester.pump();
    expect(find.byType(SplashPage), findsOneWidget);
    expect(SystemChrome.latestStyle?.statusBarColor, const Color(0x00000000));
    opening.complete(_stores());
    await tester.pumpAndSettle();
  });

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

  group('hapus semua data dari Profil', () {
    testWidgets('batal di tiap langkah tidak menghapus apa pun',
        (tester) async {
      var erases = 0;
      await tester.pumpWidget(Bootstrap(
          open: () async => _filledStores(), erase: () async => erases++));
      await _openDeletePage(tester);
      expect(find.text('Yang akan dihapus'), findsOneWidget);
      expect(find.textContaining('tidak bisa dikembalikan'), findsOneWidget);

      await _tap(tester, find.text('Lanjut'));
      await _tap(tester, find.text('Batal'));
      expect(find.text('Yang akan dihapus'), findsOneWidget);
      await _tap(tester, find.text('Lanjut'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Kembali'));
      expect(find.text('Izin data kesehatan'), findsOneWidget);
      expect(erases, 0);
    });

    testWidgets('setelah dikonfirmasi kembali ke layar awal', (tester) async {
      var erased = false;
      await tester.pumpWidget(Bootstrap(
        open: () async => erased ? _stores() : _filledStores(),
        erase: () async => erased = true,
      ));
      await _openDeletePage(tester);
      await _tap(tester, find.text('Lanjut'));
      await _tap(tester, find.text('Ya, hapus semua'));
      expect(erased, isTrue);
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.text('Yang akan dihapus'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('selama menghapus, data lama sudah tidak tampil',
        (tester) async {
      final erasing = Completer<void>();
      await tester.pumpWidget(Bootstrap(
        open: () async => erasing.isCompleted ? _stores() : _filledStores(),
        erase: () => erasing.future,
      ));
      await _openDeletePage(tester);
      await _tap(tester, find.text('Lanjut'));
      await _tap(tester, find.text('Ya, hapus semua'));
      expect(find.text('Menghapus data…'), findsOneWidget);
      expect(find.text('Yang akan dihapus'), findsNothing);

      erasing.complete();
      await tester.pumpAndSettle();
      expect(find.text('Mulai'), findsOneWidget);
    });

    testWidgets('gagal di tengah: ada pesan dan bisa dicoba lagi',
        (tester) async {
      var attempts = 0;
      await tester.pumpWidget(Bootstrap(
        open: () async => attempts >= 2 ? _stores() : _filledStores(),
        erase: () async {
          if (++attempts < 2) {
            throw const StorageException(StorageFailure.eraseFailed);
          }
        },
      ));
      await _openDeletePage(tester);
      await _tap(tester, find.text('Lanjut'));
      await _tap(tester, find.text('Ya, hapus semua'));
      expect(find.text('Data belum terhapus semua'), findsOneWidget);
      expect(find.text('Mulai'), findsNothing);

      await _tap(tester, find.text('Coba hapus lagi'));
      expect(attempts, 2);
      expect(find.text('Mulai'), findsOneWidget);
    });

    testWidgets('muat di layar kecil dengan huruf besar', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(Bootstrap(
        open: () async => _filledStores(),
        erase: () async =>
            throw const StorageException(StorageFailure.eraseFailed),
      ));
      await _openDeletePage(tester);
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('Lanjut'));
      expect(tester.takeException(), isNull);
      await _tap(tester, find.text('Ya, hapus semua'));
      expect(find.text('Coba hapus lagi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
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

  for (final (mode, brightness, background) in [
    ('terang', Brightness.light, DekapColors.light.background),
    ('gelap', Brightness.dark, DekapColors.dark.background),
  ]) {
    testWidgets('pergantian dari layar pembuka tidak pernah kosong ($mode)',
        (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
          key: key,
          child: Bootstrap(open: () async => _stores(), erase: () async {})));

      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final corner = await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data =
              await image.toByteData(format: ui.ImageByteFormat.rawRgba);
          image.dispose();
          return Color.fromARGB(data!.getUint8(3), data.getUint8(0),
              data.getUint8(1), data.getUint8(2));
        });
        expect(corner, background, reason: 'frame ke-$i');
      }
      expect(find.byType(SplashPage), findsNothing);
      expect(find.text('Mulai'), findsOneWidget);
    });
  }
}
