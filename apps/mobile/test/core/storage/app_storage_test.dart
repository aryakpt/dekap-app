import 'dart:convert';
import 'dart:io';

import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/app_storage.dart';
import 'package:dekap/core/storage/database_key_store.dart';
import 'package:dekap/core/storage/encrypted_database.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeKeyStore implements DatabaseKeyStore {
  String? key;
  bool failDelete = false;

  @override
  Future<String?> read() async => key;

  @override
  Future<String> create() async => key = generateDatabaseKey();

  @override
  Future<void> delete() async {
    if (failDelete) throw const StorageException(StorageFailure.keyUnavailable);
    key = null;
  }
}

const _docKey = 'onboarding_profile_v1';
const _secret = 'penanda-data-kesehatan';

Matcher _fails(StorageFailure failure) => throwsA(
    isA<StorageException>().having((e) => e.failure, 'failure', failure));

void main() {
  late Directory dir;
  late _FakeKeyStore keys;
  late AppStorage storage;

  File dbFile() => File('${dir.path}/${AppStorage.fileName}');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('dekap_test');
    keys = _FakeKeyStore();
    storage = AppStorage(keyStore: keys, directory: () async => dir);
  });

  tearDown(() async {
    await storage.close();
    await dir.delete(recursive: true);
  });

  test('data bertahan setelah aplikasi dibuka ulang', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    final reopened = (await storage.open()).documents;
    expect(reopened.read(_docKey), {'catatan': _secret});
    await reopened.delete(_docKey);
    expect((await storage.open()).documents.read(_docKey), isNull);
  });

  test('hapus semua tetap membersihkan sisa lain saat satu langkah gagal',
      () async {
    var cleared = false;
    final erasing =
        AppStorage(keyStore: keys, directory: () async => dir, onErase: [
      () async => throw Exception('gagal'),
      () async => cleared = true,
    ]);
    await erasing.open();
    await expectLater(
        erasing.eraseEverything(), _fails(StorageFailure.eraseFailed));
    expect(cleared, isTrue);
    expect(await dbFile().exists(), isFalse);
  });

  test('file di disk terenkripsi', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    await storage.close();

    for (final file in dir.listSync().whereType<File>()) {
      final text = latin1.decode(await file.readAsBytes());
      expect(text, isNot(contains(_secret)));
      expect(text, isNot(contains('SQLite format 3')));
      expect(text, isNot(contains('documents')));
    }
    expect(await dbFile().length(), greaterThan(0));
  });

  test('kunci salah ditolak dan data tidak berubah', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    await storage.close();
    final before = await dbFile().readAsBytes();
    final right = keys.key;

    keys.key = generateDatabaseKey();
    await expectLater(
        storage.open(), _fails(StorageFailure.databaseUnreadable));
    expect(await dbFile().readAsBytes(), before);

    keys.key = right;
    expect(
        (await storage.open()).documents.read(_docKey), {'catatan': _secret});
  });

  test('kunci hilang tidak membuat kunci baru atau menghapus data', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    await storage.close();
    final before = await dbFile().readAsBytes();

    keys.key = null;
    await expectLater(storage.open(), _fails(StorageFailure.keyMissing));
    expect(keys.key, isNull);
    expect(await dbFile().readAsBytes(), before);
  });

  test('kunci dengan format tidak sah ditolak', () async {
    await expectLater(openEncryptedDatabase(dbFile(), "x'; drop table"),
        _fails(StorageFailure.keyUnavailable));
  });

  test('data lama dipindahkan lalu salinan polosnya dihapus', () async {
    SharedPreferences.setMockInitialValues({
      _docKey: jsonEncode({'catatan': _secret}),
      'lain': 'tetap',
    });
    expect(
        (await storage.open()).documents.read(_docKey), {'catatan': _secret});
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(_docKey), isNull);
    expect(prefs.getString('lain'), 'tetap');
    expect(
        (await storage.open()).documents.read(_docKey), {'catatan': _secret});
  });

  test('salinan lama tidak menimpa data yang sudah ada di database', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': 'baru'});
    SharedPreferences.setMockInitialValues({
      _docKey: jsonEncode({'catatan': 'lama'}),
    });
    expect((await storage.open()).documents.read(_docKey), {'catatan': 'baru'});
    expect((await SharedPreferences.getInstance()).getString(_docKey), isNull);
  });

  test('data lama yang rusak tidak dihapus diam-diam', () async {
    SharedPreferences.setMockInitialValues({_docKey: '{rusak'});
    await expectLater(storage.open(), _fails(StorageFailure.migrationFailed));
    expect(
        (await SharedPreferences.getInstance()).getString(_docKey), '{rusak');
  });

  test('hapus semua membersihkan database, kunci, dan data lama', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    SharedPreferences.setMockInitialValues({_docKey: '{rusak'});
    await storage.eraseEverything();
    expect(dir.listSync(), isEmpty);
    expect(keys.key, isNull);
    expect((await storage.open()).documents.read(_docKey), isNull);
  });

  test('kunci gagal dihapus: file tetap dihapus dan bisa dicoba lagi',
      () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    keys.failDelete = true;
    await expectLater(
        storage.eraseEverything(), _fails(StorageFailure.eraseFailed));
    expect(dir.listSync(), isEmpty);
    expect((await storage.open()).documents.read(_docKey), isNull);

    keys.failDelete = false;
    await storage.eraseEverything();
    expect(dir.listSync(), isEmpty);
    expect(keys.key, isNull);
  });

  test('file gagal dihapus: kunci sudah hilang dan bisa dicoba lagi', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    await Process.run('chmod', ['500', dir.path]);
    try {
      await expectLater(
          storage.eraseEverything(), _fails(StorageFailure.eraseFailed));
    } finally {
      await Process.run('chmod', ['700', dir.path]);
    }
    expect(keys.key, isNull);
    expect(dbFile().existsSync(), isTrue);
    await expectLater(storage.open(), _fails(StorageFailure.keyMissing));

    await storage.eraseEverything();
    expect(dir.listSync(), isEmpty);
    expect((await storage.open()).documents.read(_docKey), isNull);
  });

  test('gagal menulis tidak membocorkan isi data', () async {
    final store = (await storage.open()).documents;
    await store.write(_docKey, {'catatan': 'awal'});
    await storage.close();
    try {
      await store.write(_docKey, {'catatan': _secret});
      fail('seharusnya gagal');
    } on StorageException catch (e) {
      expect(e.failure, StorageFailure.writeFailed);
      expect('$e', isNot(contains(_secret)));
    }
    expect(store.read(_docKey), {'catatan': 'awal'});
  });

  test('catatan haid tersimpan terenkripsi dan bertahan', () async {
    final periods = (await storage.open()).periods;
    await periods.apply(save: const [
      PeriodRow(startDate: '2026-11-20', endDate: '2026-11-25'),
      PeriodRow(startDate: '2026-12-20'),
    ]);
    await periods.apply(
        save: const [PeriodRow(startDate: '2026-12-18')],
        delete: ['2026-12-20']);

    final reopened = (await storage.open()).periods;
    expect(reopened.readAll().map((r) => (r.startDate, r.endDate)),
        [('2026-11-20', '2026-11-25'), ('2026-12-18', null)]);
    await storage.close();
    expect(latin1.decode(await dbFile().readAsBytes()),
        isNot(contains('2026-11-20')));

    await (await storage.open()).periods.clear();
    expect((await storage.open()).periods.readAll(), isEmpty);
  });

  test('database versi 1 naik ke versi 2 tanpa kehilangan profil', () async {
    await (await storage.open()).documents.write(_docKey, {'catatan': _secret});
    await storage.close();
    final old = await openEncryptedDatabase(dbFile(), keys.key!);
    await old.customStatement('drop table periods');
    await old.customStatement('drop table logs');
    await old.customStatement('pragma user_version = 1');
    await old.close();

    final stores = await storage.open();
    expect(stores.documents.read(_docKey), {'catatan': _secret});
    await stores.periods
        .apply(save: const [PeriodRow(startDate: '2026-12-20')]);
    expect(stores.periods.readAll(), hasLength(1));
  });

  test('database versi 2 naik ke versi 3 tanpa kehilangan catatan haid',
      () async {
    await (await storage.open())
        .periods
        .apply(save: const [PeriodRow(startDate: '2026-12-20')]);
    await storage.close();
    final old = await openEncryptedDatabase(dbFile(), keys.key!);
    await old.customStatement('drop table logs');
    await old.customStatement('pragma user_version = 2');
    await old.close();

    final stores = await storage.open();
    expect(stores.periods.readAll(), hasLength(1));
    expect(stores.logs.readAll(), isEmpty);
  });

  test('catatan harian terenkripsi, bertahan, dan bisa dihapus', () async {
    const row = LogRow(
        id: 'a', kind: 'symptom', at: '2026-12-20T01:00:00Z', body: _secret);
    await (await storage.open()).logs.apply(save: const [row]);
    expect((await storage.open()).logs.readAll(), [row]);
    await storage.close();
    expect(
        latin1.decode(await dbFile().readAsBytes()), isNot(contains(_secret)));

    await (await storage.open()).logs.apply(delete: ['a']);
    expect((await storage.open()).logs.readAll(), isEmpty);
  });

  test('kunci acak 256-bit', () {
    final a = generateDatabaseKey();
    expect(isValidDatabaseKey(a), isTrue);
    expect(a, isNot(generateDatabaseKey()));
  });
}
