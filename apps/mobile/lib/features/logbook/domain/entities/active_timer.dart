import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

/// Waktu dihitung dari jam mulai yang tersimpan, jadi timer tetap benar
/// walau aplikasi ditutup.
sealed class ActiveTimer {
  const ActiveTimer({required this.startedAt});

  final DateTime startedAt;

  LogKind get kind;

  /// Timer tanpa bayi [numbers]; null bila tidak ada bayi tersisa.
  ActiveTimer? without(Set<int> numbers) => this;
}

class KickTimer extends ActiveTimer {
  const KickTimer({required super.startedAt, this.count = 0});

  static const target = 10;
  static const limit = Duration(hours: 2);

  final int count;

  DateTime get deadline => startedAt.add(limit);
  bool isOver(DateTime now) => count >= target || !now.isBefore(deadline);
  KickTimer tap() => KickTimer(startedAt: startedAt, count: count + 1);
  KickTimer untap() =>
      KickTimer(startedAt: startedAt, count: count > 0 ? count - 1 : 0);

  KickSession finish(DateTime now) => KickSession(
        id: 'kick-${startedAt.microsecondsSinceEpoch}',
        at: startedAt,
        endedAt: now.isAfter(deadline) ? deadline : now,
        count: count,
        target: target,
        limit: limit,
      );

  @override
  LogKind get kind => LogKind.kick;
}

class ContractionTimer extends ActiveTimer {
  const ContractionTimer({required super.startedAt});

  Contraction finish(DateTime now) => Contraction(
        id: 'contraction-${startedAt.microsecondsSinceEpoch}',
        at: startedAt,
        endedAt: now,
      );

  @override
  LogKind get kind => LogKind.contraction;
}

class KmcTimer extends ActiveTimer {
  const KmcTimer({required super.startedAt, required this.babies});

  static const maxLength = Duration(hours: 24);

  final List<int> babies;

  @override
  KmcTimer? without(Set<int> numbers) {
    final rest = babies.where((b) => !numbers.contains(b)).toList();
    return rest.isEmpty ? null : KmcTimer(startedAt: startedAt, babies: rest);
  }

  List<KmcSession> finish(DateTime now) {
    final latest = startedAt.add(maxLength);
    return [
      for (final baby in babies)
        KmcSession(
          id: 'kmc-${startedAt.microsecondsSinceEpoch}-$baby',
          at: startedAt,
          baby: baby,
          endedAt: now.isAfter(latest) ? latest : now,
        ),
    ];
  }

  @override
  LogKind get kind => LogKind.kmc;
}

class NursingTimer extends ActiveTimer {
  const NursingTimer(
      {required super.startedAt,
      required this.babies,
      required this.side,
      required this.runningSince,
      this.left = Duration.zero,
      this.right = Duration.zero});

  NursingTimer.start(DateTime now, this.babies, this.side)
      : runningSince = now,
        left = Duration.zero,
        right = Duration.zero,
        super(startedAt: now);

  final List<int> babies;
  final BreastSide side;
  final DateTime? runningSince;
  final Duration left;
  final Duration right;

  bool get isPaused => runningSince == null;

  Duration elapsed(BreastSide which, DateTime now) {
    final saved = which == BreastSide.left ? left : right;
    if (which != side || runningSince == null) return saved;
    return saved + now.difference(runningSince!);
  }

  Duration total(DateTime now) =>
      elapsed(BreastSide.left, now) + elapsed(BreastSide.right, now);

  NursingTimer pause(DateTime now) => _at(now, side: side, running: false);

  NursingTimer resume(DateTime now, [BreastSide? next]) =>
      _at(now, side: next ?? side, running: true);

  NursingTimer _at(DateTime now,
          {required BreastSide side, required bool running}) =>
      NursingTimer(
        startedAt: startedAt,
        babies: babies,
        side: side,
        runningSince: running ? now : null,
        left: elapsed(BreastSide.left, now),
        right: elapsed(BreastSide.right, now),
      );

  @override
  NursingTimer? without(Set<int> numbers) {
    final rest = babies.where((b) => !numbers.contains(b)).toList();
    return rest.isEmpty
        ? null
        : NursingTimer(
            startedAt: startedAt,
            babies: rest,
            side: side,
            runningSince: runningSince,
            left: left,
            right: right);
  }

  List<Nursing> finish(DateTime now) => [
        for (final baby in babies)
          Nursing(
            id: 'nursing-${startedAt.microsecondsSinceEpoch}-$baby',
            at: startedAt,
            baby: baby,
            left: elapsed(BreastSide.left, now),
            right: elapsed(BreastSide.right, now),
            lastSide: side,
          ),
      ];

  @override
  LogKind get kind => LogKind.nursing;
}
