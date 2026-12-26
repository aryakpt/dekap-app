import 'dart:io';
import 'dart:typed_data';

import 'package:dekap/core/share/pdf_sharer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

const pdfPrefix = 'dekap-catatan-';

class PrintingPdfSharer implements PdfSharer {
  const PrintingPdfSharer(
      {this.temporary = getTemporaryDirectory, this.open = _open});

  final Future<Directory> Function() temporary;
  final Future<void> Function(Uint8List bytes, String filename) open;

  static Future<void> _open(Uint8List bytes, String filename) =>
      Printing.sharePdf(bytes: bytes, filename: filename);

  @override
  Future<void> share(Uint8List bytes, {required String filename}) async {
    if (!filename.startsWith(pdfPrefix)) throw ArgumentError('Nama file');
    await clearLeftovers();
    await open(bytes, filename);
    // Paket printing hanya mencatat kegagalan menulis file di Android.
    if (Platform.isAndroid &&
        !await File('${(await _shareFolder()).path}/$filename').exists()) {
      throw const FileSystemException('PDF tidak tersimpan');
    }
  }

  Future<Directory> _shareFolder() async =>
      Directory('${(await temporary()).path}/share');

  @override
  Future<void> clearLeftovers() async {
    for (final folder in [await _shareFolder(), Directory.systemTemp]) {
      if (!await folder.exists()) continue;
      await for (final file in folder.list(followLinks: false)) {
        final name = file.uri.pathSegments.last;
        if (file is File &&
            name.startsWith(pdfPrefix) &&
            name.endsWith('.pdf')) {
          await file.delete();
        }
      }
    }
  }
}
