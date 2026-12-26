import 'dart:typed_data';

abstract interface class PdfSharer {
  /// Membuka menu berbagi milik sistem.
  Future<void> share(Uint8List bytes, {required String filename});

  /// Sistem membaca PDF dari file sementara yang tidak terenkripsi.
  Future<void> clearLeftovers();
}

class NoPdfSharer implements PdfSharer {
  const NoPdfSharer();

  @override
  Future<void> share(Uint8List bytes, {required String filename}) async {}
  @override
  Future<void> clearLeftovers() async {}
}

Future<void> clearQuietly(PdfSharer sharer) async {
  try {
    await sharer.clearLeftovers();
  } catch (_) {
    // Dicoba lagi saat aplikasi dibuka atau PDF berikutnya dibagikan.
  }
}
