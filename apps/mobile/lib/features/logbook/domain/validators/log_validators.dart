double? parseNumber(String? value) {
  final text = value?.trim().replaceAll(',', '.') ?? '';
  final n = double.tryParse(text);
  return n == null || !n.isFinite ? null : n;
}

String? validateRange(String? value,
    {required num min,
    required num max,
    required String unit,
    bool optional = false}) {
  if ((value?.trim() ?? '').isEmpty) {
    return optional ? null : 'Wajib diisi.';
  }
  final n = parseNumber(value);
  if (n == null || n < min || n > max) return 'Isi $min–$max $unit.';
  return null;
}

bool isUnusualTemperature(double celsius) => celsius < 35.5 || celsius > 37.8;

/// Perubahan berat yang jarang terjadi, biasanya salah ketik.
bool isUnusualWeightChange(int gram, {int? previous}) =>
    gram < 400 ||
    gram > 25000 ||
    (previous != null && (gram < previous * 0.85 || gram > previous * 1.5));
