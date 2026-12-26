import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/domain/usecases/contraction_pattern.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/domain/usecases/milk_storage.dart';
import 'package:dekap/features/logbook/domain/validators/log_validators.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 6, 1, 8);

MilkBag _bag(MilkLocation location, {DateTime? at, String id = 'b'}) => MilkBag(
    id: id,
    at: at ?? _now,
    ml: 100,
    location: location,
    expiresAt: milkExpiry(at ?? _now, location));

Contraction _contraction(DateTime at, {int seconds = 60}) =>
    Contraction(id: '$at', at: at, endedAt: at.add(Duration(seconds: seconds)));

KmcSession _kmc(DateTime at, int minutes) => KmcSession(
    id: '$at', at: at, baby: 1, endedAt: at.add(Duration(minutes: minutes)));

void main() {
  group('gerakan janin', () {
    test('10 gerakan dalam 45 menit mencapai target', () {
      var timer = KickTimer(startedAt: _now);
      for (var i = 0; i < 10; i++) {
        timer = timer.tap();
      }
      final end = _now.add(const Duration(minutes: 45));
      expect(timer.isOver(end), isTrue);
      final s = timer.finish(end);
      expect((s.count, s.duration.inMinutes, s.reachedTarget), (10, 45, true));
    });

    test('6 gerakan dalam 2 jam habis waktu, dan sesi tidak melewati batas',
        () {
      final timer = KickTimer(startedAt: _now, count: 6);
      expect(timer.isOver(_now.add(const Duration(minutes: 119))), isFalse);
      final late = _now.add(const Duration(hours: 5));
      expect(timer.isOver(late), isTrue);
      final s = timer.finish(late);
      expect(s.ranOutOfTime, isTrue);
      expect(s.duration, const Duration(hours: 2));
    });

    test('dihentikan lebih awal bukan habis waktu', () {
      final s = KickTimer(startedAt: _now, count: 3)
          .finish(_now.add(const Duration(minutes: 10)));
      expect((s.reachedTarget, s.ranOutOfTime), (false, false));
    });
  });

  group('kontraksi', () {
    ContractionPattern pattern(int every, int count, {int seconds = 60}) =>
        ContractionPattern.from([
          for (var i = 0; i < count; i++)
            _contraction(_now.subtract(Duration(minutes: every * i + 1)),
                seconds: seconds)
        ], now: _now);

    test('pola 5-1-1 menyarankan ke faskes', () {
      final p = pattern(5, 12);
      expect(p.averageInterval, const Duration(minutes: 5));
      expect(p.averageDuration, const Duration(minutes: 1));
      expect(p.shouldGoToFacility, isTrue);
    });

    test('terlalu jarang, terlalu singkat, atau baru sebentar belum memenuhi',
        () {
      expect(pattern(8, 8).shouldGoToFacility, isFalse);
      expect(pattern(5, 12, seconds: 40).shouldGoToFacility, isFalse);
      expect(pattern(5, 5).shouldGoToFacility, isFalse);
      expect(pattern(5, 1).averageInterval, isNull);
    });

    test('kontraksi lebih dari 1 jam lalu tidak dihitung', () {
      final p = ContractionPattern.from(
          [_contraction(_now.subtract(const Duration(minutes: 61)))],
          now: _now);
      expect(p.count, 0);
    });
  });

  group('ASIP', () {
    test('kedaluwarsa mengikuti lokasi', () {
      expect(milkExpiry(_now, MilkLocation.room), DateTime(2026, 6, 1, 12));
      expect(milkExpiry(_now, MilkLocation.fridge), DateTime(2026, 6, 5, 8));
      expect(milkExpiry(_now, MilkLocation.freezer),
          _now.add(const Duration(days: 180)));
    });

    test('pindah ke kulkas tetap dihitung dari jam perah', () {
      final moved = moveMilk(_bag(MilkLocation.room), MilkLocation.fridge,
          _now.add(const Duration(hours: 3)));
      expect(moved.expiresAt, DateTime(2026, 6, 5, 8));
    });

    test('keluar dari freezer jadi 24 jam dan tidak bisa dibekukan lagi', () {
      final later = _now.add(const Duration(days: 30));
      final thawed =
          moveMilk(_bag(MilkLocation.freezer), MilkLocation.fridge, later);
      expect(thawed.thawed, isTrue);
      expect(thawed.expiresAt, later.add(const Duration(hours: 24)));
      expect(milkMoves(thawed, later), [MilkLocation.room]);
      expect(() => moveMilk(thawed, MilkLocation.freezer, later),
          throwsArgumentError);
    });

    test('pindah ke suhu ruang tidak memperpanjang umur', () {
      final almost = DateTime(2026, 6, 5, 7);
      final moved =
          moveMilk(_bag(MilkLocation.fridge), MilkLocation.room, almost);
      expect(moved.expiresAt, DateTime(2026, 6, 5, 8));
    });

    test('yang kedaluwarsa tidak bisa dipindah atau dipakai', () {
      final late = _now.add(const Duration(hours: 4));
      final bag = _bag(MilkLocation.room);
      expect(bag.isExpired(late), isTrue);
      expect(milkMoves(bag, late), isEmpty);
      expect(() => closeMilk(bag, MilkStatus.used, late), throwsArgumentError);
      expect(closeMilk(bag, MilkStatus.discarded, late).isStored, isFalse);
    });

    test('kantong tertua disarankan pertama', () {
      final queue = milkQueue([
        _bag(MilkLocation.fridge, id: 'baru'),
        _bag(MilkLocation.fridge,
            id: 'lama', at: _now.subtract(const Duration(days: 2))),
        _bag(MilkLocation.freezer, id: 'beku'),
      ], MilkLocation.fridge);
      expect(queue.map((b) => b.id), ['lama', 'baru']);
    });
  });

  group('KMC dan target', () {
    test('3 sesi total 5 jam 30 menit dari 8 jam = 69%', () {
      final total = kmcOn(_now, [
        _kmc(DateTime(2026, 6, 1, 1), 120),
        _kmc(DateTime(2026, 6, 1, 5), 120),
        _kmc(DateTime(2026, 6, 1, 10), 90),
      ]);
      expect(total, const Duration(hours: 5, minutes: 30));
      expect(
          percentOf(total.inSeconds, const Duration(hours: 8).inSeconds), 69);
    });

    test('sesi lewat tengah malam dibagi ke dua hari', () {
      final s = [_kmc(DateTime(2026, 6, 1, 23), 90)];
      expect(kmcOn(DateTime(2026, 6, 1), s), const Duration(minutes: 60));
      expect(kmcOn(DateTime(2026, 6, 2), s), const Duration(minutes: 30));
    });

    test('target susu per hari atau per kg', () {
      expect(const CareTargets(milkMlPerDay: 240).dailyMilk(), 240);
      expect(
          const CareTargets(milkMlPerKg: 150).dailyMilk(weightGram: 1600), 240);
      expect(const CareTargets(milkMlPerKg: 150).dailyMilk(), isNull);
    });
  });

  test('timer menyusui: ganti sisi, jeda, lanjut', () {
    DateTime at(int m) => _now.add(Duration(minutes: m));
    var t = NursingTimer.start(at(0), [1, 2], BreastSide.left);
    t = t.resume(at(10), BreastSide.right);
    t = t.pause(at(15));
    expect(t.total(at(60)), const Duration(minutes: 15));
    t = t.resume(at(60));
    final saved = t.finish(at(65));
    expect(saved.map((n) => n.baby), [1, 2]);
    expect(saved.map((n) => n.id).toSet(), hasLength(2));
    expect(saved.first.left, const Duration(minutes: 10));
    expect(saved.first.right, const Duration(minutes: 10));
    expect(saved.first.lastSide, BreastSide.right);
  });

  test('popok campur dihitung basah dan kotor, hanya 24 jam terakhir', () {
    Diaper d(DiaperType type, int hoursAgo) => Diaper(
        id: '$type$hoursAgo',
        at: _now.subtract(Duration(hours: hoursAgo)),
        baby: 1,
        type: type);
    expect(
        diapersLast24Hours([
          d(DiaperType.wet, 1),
          d(DiaperType.mixed, 2),
          d(DiaperType.dirty, 24),
        ], _now),
        (wet: 2, dirty: 1));
  });

  test('rangkaian suplemen tidak putus saat hari ini belum diminum', () {
    SupplementIntake i(int day) => SupplementIntake(
        id: '$day', at: DateTime(2026, 6, day, 7), type: SupplementType.iron);
    final today = DateTime(2026, 6, 10);
    expect(intakeStreak([i(9), i(8), i(7), i(5)], today), 3);
    expect(intakeStreak([i(10), i(9)], today), 2);
    expect(intakeStreak([i(8)], today), 0);
  });

  test('validasi angka', () {
    String? check(String v) =>
        validateRange(v, min: 34, max: 42, unit: '°C', optional: true);
    expect(check('36,6'), isNull);
    expect(check(''), isNull);
    expect(validateRange('', min: 1, max: 2, unit: 'x'), isNotNull);
    for (final bad in ['366', '-1', 'NaN', '1e999', '3.6.6']) {
      expect(check(bad), isNotNull, reason: bad);
    }
    expect(isUnusualWeightChange(3000, previous: 1500), isTrue);
    expect(isUnusualWeightChange(1600, previous: 1500), isFalse);
  });

  group('perlu perhatian', () {
    final now = DateTime(2026, 12, 25, 10);
    DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));
    KickSession kick(int hoursAgo, int count, int minutes) => KickSession(
        id: 'k$hoursAgo',
        at: ago(hoursAgo * 60),
        endedAt: ago(hoursAgo * 60 - minutes),
        count: count,
        target: 10,
        limit: const Duration(hours: 2));
    Contraction contraction(int minutes) => Contraction(
        id: 'c$minutes', at: ago(minutes), endedAt: ago(minutes - 1));
    Diaper diaper(DiaperType type, [StoolColor? color]) =>
        Diaper(id: 'd', at: now, baby: 1, type: type, color: color);

    test('sesi yang dihentikan awal tidak menghapus peringatan gerakan', () {
      expect(kickNeedsCare([kick(3, 6, 120)]), isTrue);
      expect(kickNeedsCare([kick(1, 2, 5), kick(4, 6, 120)]), isTrue);
      expect(kickNeedsCare([kick(1, 10, 40), kick(4, 6, 120)]), isFalse);
      expect(kickNeedsCare([kick(1, 2, 5)]), isFalse);
    });

    test('kontraksi berulang hanya ditandai sebelum 37 minggu', () {
      final repeated = [contraction(10), contraction(40)];
      expect(contractionNeedsCare(repeated, now: now, weeks: 36), isTrue);
      expect(contractionNeedsCare(repeated, now: now, weeks: 37), isFalse);
      expect(
          contractionNeedsCare([contraction(10), contraction(90)],
              now: now, weeks: 30),
          isFalse);
      expect(
          contractionNeedsCare([contraction(1500), contraction(1510)],
              now: now, weeks: 30),
          isFalse);
    });

    test('popok basah tidak menghapus peringatan warna tinja', () {
      final red = diaper(DiaperType.dirty, StoolColor.red);
      final birthDate = DateTime(2026, 11, 1);
      expect(worryingStool([diaper(DiaperType.wet), red], birthDate: birthDate),
          StoolColor.red);
      expect(
          worryingStool([diaper(DiaperType.dirty, StoolColor.yellow), red],
              birthDate: birthDate),
          isNull);
    });

    test('tinja hitam ditandai setelah hari-hari mekonium', () {
      final black = [diaper(DiaperType.dirty, StoolColor.black)];
      for (final (day, color) in [
        (25, null),
        (22, null),
        (21, StoolColor.black),
      ]) {
        final birthDate = DateTime(2026, 12, day);
        expect(worryingStool(black, birthDate: birthDate), color,
            reason: 'lahir $day Desember');
        expect(
            needsCare(LogKind.diaper, black,
                now: now, weeks: null, birthDate: birthDate),
            color != null);
      }
      expect(worryingStool(black, birthDate: null), StoolColor.black);
    });

    test('mekonium dinilai dari tanggal popok, bukan hari ini', () {
      final old = Diaper(
          id: 'd',
          at: DateTime(2026, 12, 2),
          baby: 1,
          type: DiaperType.dirty,
          color: StoolColor.black);
      expect(worryingStool([old], birthDate: DateTime(2026, 12, 1)), isNull);
    });
  });
}
