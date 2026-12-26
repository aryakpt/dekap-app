import 'dart:typed_data';

import 'package:dekap/core/share/pdf_sharer.dart';

class FakePdfSharer implements PdfSharer {
  final filenames = <String>[];
  bool failing = false;

  @override
  Future<void> share(Uint8List bytes, {required String filename}) async {
    if (failing) throw Exception('gagal');
    filenames.add(filename);
  }

  @override
  Future<void> clearLeftovers() async {}
}
