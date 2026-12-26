import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/contraction_pattern.dart';

/// Semua daftar di sini berurutan dari yang terbaru. Ambang waktunya perlu
/// validasi tenaga medis.
const _recent = Duration(hours: 24);
const _repeatWithin = Duration(hours: 1);

/// Tinja pertama (mekonium) memang hitam sampai usia ini.
const meconiumDays = 3;

/// Sesi yang dihentikan lebih awal tidak menghapus peringatan sesi sebelumnya.
bool kickNeedsCare(Iterable<KickSession> sessions) =>
    sessions
        .where((s) => s.reachedTarget || s.ranOutOfTime)
        .firstOrNull
        ?.ranOutOfTime ??
    false;

bool isPretermPregnancy(int? weeks) =>
    weeks != null && weeks < prematureBeforeWeeks;

bool hasRepeatedContractions(List<Contraction> all, DateTime now) {
  final recent = [
    for (final c in all)
      if (now.difference(c.at) <= _recent) c
  ];
  for (var i = 1; i < recent.length; i++) {
    if (recent[i - 1].at.difference(recent[i].at) <= _repeatWithin) return true;
  }
  return false;
}

bool contractionNeedsCare(List<Contraction> all,
        {required DateTime now, required int? weeks}) =>
    ContractionPattern.from(all, now: now).shouldGoToFacility ||
    (isPretermPregnancy(weeks) && hasRepeatedContractions(all, now));

/// Popok basah tanpa warna tinja tidak menghapus peringatan sebelumnya.
StoolColor? worryingStool(Iterable<Diaper> diapers,
    {required DateTime? birthDate}) {
  final latest = diapers.where((d) => d.color != null).firstOrNull;
  final color = latest?.color;
  if (latest == null || color == null || !color.needsAttention) return null;
  final meconium = color == StoolColor.black &&
      birthDate != null &&
      daysBetween(birthDate, latest.at) <= meconiumDays;
  return meconium ? null : color;
}

bool needsCare(LogKind kind, List<LogEntry> entries,
        {required DateTime now,
        required int? weeks,
        required DateTime? birthDate}) =>
    switch (kind) {
      LogKind.kick => kickNeedsCare(entries.cast<KickSession>()),
      LogKind.contraction => contractionNeedsCare(entries.cast<Contraction>(),
          now: now, weeks: weeks),
      LogKind.diaper =>
        worryingStool(entries.cast<Diaper>(), birthDate: birthDate) != null,
      _ => false,
    };
