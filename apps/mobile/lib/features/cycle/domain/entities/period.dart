import 'package:dekap/core/clinical/clinical_dates.dart';

class Period {
  const Period({required this.start, this.end});

  final DateTime start;
  final DateTime? end;

  int? get durationDays => end == null ? null : daysBetween(start, end!) + 1;

  @override
  bool operator ==(Object other) =>
      other is Period && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}
