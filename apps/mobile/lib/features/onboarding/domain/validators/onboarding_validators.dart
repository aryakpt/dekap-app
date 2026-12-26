import 'package:dekap/core/clinical/clinical_dates.dart';

const minCycleLength = 20;
const maxCycleLength = 45;
const minGestationalWeeks = 22;
const maxGestationalWeeks = 44;
const maxLmpWeeksAgo = 44;
const minScanWeeks = 4;
const maxScanWeeks = 42;

String? validatePastDate(DateTime? date, {required DateTime today}) {
  if (date == null) return 'Pilih tanggal.';
  if (daysBetween(today, date) > 0) {
    return 'Tanggal tidak boleh setelah hari ini.';
  }
  return null;
}

String? validateLmp(DateTime? lmp, {required DateTime today}) {
  final base = validatePastDate(lmp, today: today);
  if (base != null) return base;
  if (daysBetween(lmp!, today) > maxLmpWeeksAgo * 7) {
    return 'Lebih dari $maxLmpWeeksAgo minggu lalu. Jika bayi sudah lahir, pilih "Sudah melahirkan".';
  }
  return null;
}

String? validateScanDate(DateTime? date, {required DateTime today}) {
  final base = validatePastDate(date, today: today);
  if (base != null) return base;
  if (daysBetween(date!, today) > (maxLmpWeeksAgo - minScanWeeks) * 7) {
    return 'USG ini terlalu lama untuk kehamilan sekarang.';
  }
  return null;
}

String? validateScanWeeks(String? value,
    {required int days, required DateTime? scanDate, required DateTime today}) {
  final weeks = int.tryParse(value?.trim() ?? '');
  if (weeks == null) return 'Isi usia kehamilan di hasil USG.';
  if (weeks < minScanWeeks || weeks > maxScanWeeks) {
    return 'Isi antara $minScanWeeks–$maxScanWeeks minggu.';
  }
  if (scanDate == null) return null;
  final now = daysBetween(scanDate, today) + weeks * 7 + days;
  return now > maxLmpWeeksAgo * 7
      ? 'Usia kehamilan sekarang jadi lebih dari $maxLmpWeeksAgo minggu. Periksa tanggal dan angkanya.'
      : null;
}

DateTime earliestDueDate(DateTime today) =>
    addDays(today, pregnancyDays - maxLmpWeeksAgo * 7);

DateTime latestDueDate(DateTime today) => addDays(today, pregnancyDays);

String? validateDueDate(DateTime? date, {required DateTime today}) {
  if (date == null) return 'Pilih tanggal.';
  if (date.isBefore(earliestDueDate(today))) {
    return 'Sudah lewat lebih dari 4 minggu. Jika bayi sudah lahir, pilih "Sudah melahirkan".';
  }
  if (date.isAfter(latestDueDate(today))) {
    return 'Tanggal ini lebih dari 40 minggu lagi. Periksa lagi.';
  }
  return null;
}

String? validateCycleLength(String? value) {
  final n = int.tryParse(value?.trim() ?? '');
  if (n == null) return 'Isi rata-rata panjang siklus.';
  if (n < minCycleLength || n > maxCycleLength) {
    return 'Isi antara $minCycleLength–$maxCycleLength hari.';
  }
  return null;
}

String? validateGestationalWeeks(String? value) {
  final n = int.tryParse(value?.trim() ?? '');
  if (n == null) return 'Isi usia kehamilan saat lahir.';
  if (n < minGestationalWeeks || n > maxGestationalWeeks) {
    return 'Isi antara $minGestationalWeeks–$maxGestationalWeeks minggu.';
  }
  return null;
}

String? validateGestationalDays(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return null;
  final n = int.tryParse(text);
  if (n == null || n < 0 || n > 6) return 'Isi 0–6 hari.';
  return null;
}

String? validateBirthWeight(String? value) {
  final n = int.tryParse(value?.trim() ?? '');
  if (n == null || n <= 0) return 'Isi berat lahir dalam gram.';
  return null;
}

bool isUnusualBirthWeight(int gram) => gram < 400 || gram > 5500;

double? parseMeasure(String? value) {
  final text = value?.trim().replaceAll(',', '.') ?? '';
  return text.isEmpty ? null : double.tryParse(text);
}

String? validateOptionalMeasure(String? value) {
  if ((value?.trim() ?? '').isEmpty) return null;
  final n = parseMeasure(value);
  if (n == null || n <= 0) return 'Isi angka lebih dari 0, atau kosongkan.';
  return null;
}
