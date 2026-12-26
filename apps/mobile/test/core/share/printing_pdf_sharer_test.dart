import 'dart:io';
import 'dart:typed_data';

import 'package:dekap/core/share/printing_pdf_sharer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('dekap_pdf'));
  tearDown(() => dir.delete(recursive: true));

  File shared(String name) => File('${dir.path}/share/$name');

  test('PDF lama dihapus sebelum yang baru dibagikan, file lain tetap',
      () async {
    await shared('dekap-catatan-2026-12-01.pdf').create(recursive: true);
    await shared('lain.pdf').create();
    final sharer = PrintingPdfSharer(
        temporary: () async => dir,
        open: (bytes, name) => shared(name).writeAsBytes(bytes));
    await sharer.share(Uint8List(3), filename: 'dekap-catatan-2026-12-26.pdf');
    expect(await shared('dekap-catatan-2026-12-01.pdf').exists(), isFalse);
    expect(await shared('dekap-catatan-2026-12-26.pdf').exists(), isTrue);

    await sharer.clearLeftovers();
    expect(await shared('dekap-catatan-2026-12-26.pdf').exists(), isFalse);
    expect(await shared('lain.pdf').exists(), isTrue);
  });

  test('tanpa folder sisa, pembersihan tidak gagal', () async {
    await PrintingPdfSharer(temporary: () async => dir).clearLeftovers();
  });

  test('nama file yang tidak akan terhapus ditolak', () {
    expect(
        () => PrintingPdfSharer(
                temporary: () async => dir, open: (_, __) async {})
            .share(Uint8List(0), filename: 'arka.pdf'),
        throwsArgumentError);
  });
}
