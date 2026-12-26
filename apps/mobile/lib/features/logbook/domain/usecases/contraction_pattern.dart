import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

/// Dihitung dari mulai ke mulai; jeda panjang berarti sesi yang berbeda.
Duration? contractionGap(Contraction later, Contraction earlier) {
  final gap = later.at.difference(earlier.at);
  return gap > const Duration(hours: 2) ? null : gap;
}

/// Pola 5-1-1: jarak rata-rata paling lama 5 menit, lama rata-rata minimal
/// 1 menit, dan berlangsung sekitar 1 jam.
class ContractionPattern {
  const ContractionPattern._(
      this.count, this.averageDuration, this.averageInterval, this.span);

  factory ContractionPattern.from(List<Contraction> all,
      {required DateTime now}) {
    final recent = [
      for (final c in all)
        if (now.difference(c.at) <= window && !c.at.isAfter(now)) c
    ]..sort((a, b) => a.at.compareTo(b.at));
    if (recent.isEmpty) {
      return const ContractionPattern._(0, null, null, Duration.zero);
    }
    final span = recent.last.at.difference(recent.first.at);
    final total = recent.fold(
        Duration.zero, (sum, contraction) => sum + contraction.duration);
    return ContractionPattern._(
      recent.length,
      total ~/ recent.length,
      recent.length < 2 ? null : span ~/ (recent.length - 1),
      span,
    );
  }

  static const window = Duration(hours: 1);
  static const maxInterval = Duration(minutes: 5);
  static const minDuration = Duration(minutes: 1);
  static const minSpan = Duration(minutes: 50);

  final int count;
  final Duration? averageDuration;
  final Duration? averageInterval;
  final Duration span;

  bool get shouldGoToFacility =>
      averageInterval != null &&
      averageInterval! <= maxInterval &&
      averageDuration! >= minDuration &&
      span >= minSpan;
}
