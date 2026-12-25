import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';

const minDaysBetweenPeriods = 10;
const maxPeriodDays = 30;
const longPeriodDays = 8;

String? validatePeriodStart(DateTime? start,
    {required List<Period> others, required DateTime today}) {
  if (start == null) return 'Pilih tanggal mulai.';
  if (start.isAfter(today)) return 'Tanggal tidak boleh setelah hari ini.';
  for (final other in others) {
    final end = other.end;
    if (daysBetween(other.start, start).abs() < minDaysBetweenPeriods ||
        (end != null && start.isAfter(other.start) && !start.isAfter(end))) {
      return 'Terlalu dekat dengan haid ${formatTanggal(other.start)}. Ubah catatan itu saja.';
    }
  }
  return null;
}

String? validatePeriodEnd(DateTime? start, DateTime? end,
    {required List<Period> others, required DateTime today}) {
  if (end == null) return 'Pilih tanggal selesai.';
  if (end.isAfter(today)) return 'Tanggal tidak boleh setelah hari ini.';
  if (start == null) return null;
  if (end.isBefore(start)) return 'Tidak boleh sebelum tanggal mulai.';
  if (daysBetween(start, end) + 1 > maxPeriodDays) {
    return 'Lebih dari $maxPeriodDays hari. Periksa lagi tanggalnya.';
  }
  if (others.any((o) => o.start.isAfter(start) && !o.start.isAfter(end))) {
    return 'Bertumpuk dengan catatan haid lain.';
  }
  return null;
}
