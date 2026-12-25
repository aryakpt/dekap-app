import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:flutter_test/flutter_test.dart';

final _first = DateTime(2026, 6, 1);

/// Haid mulai 1 Juni 2026 lalu berulang sesuai [lengths].
CycleForecast _forecast(List<int> lengths,
    {int todayDay = 1, int fallback = 28, int periodDays = 5}) {
  final starts = [_first];
  for (final n in lengths) {
    starts.add(addDays(starts.last, n));
  }
  return CycleForecast.from(
    [
      for (final s in starts) Period(start: s, end: addDays(s, periodDays - 1)),
    ],
    fallbackLength: fallback,
    today: addDays(starts.last, todayDay - 1),
  );
}

void main() {
  group('F-04', () {
    test('dua siklus rata-rata 30 hari: ovulasi hari 16, subur hari 11–17', () {
      final f = _forecast([29, 31]);
      final start = f.periods.last.start;
      expect(f.averageLength, 30);
      final marks = {
        for (var n = 1; n <= 30; n++) n: f.markOf(addDays(start, n - 1))
      };
      expect(marks[10], DayMark.none);
      for (final n in [11, 12, 13, 14, 15, 17]) {
        expect(marks[n], DayMark.fertile, reason: 'hari $n');
      }
      expect(marks[16], DayMark.ovulation);
      expect(marks[18], DayMark.none);
    });

    test('satu siklus tercatat memakai panjang siklus dari profil', () {
      final f = _forecast([35]);
      expect(f.usesFallback, isTrue);
      expect(f.needsMoreCycles, isTrue);
      expect(f.averageLength, 28);
      expect(_forecast([], fallback: 31).averageLength, 31);
    });

    test('label akurasi hilang setelah 3 siklus', () {
      expect(_forecast([28, 28]).needsMoreCycles, isTrue);
      expect(_forecast([28, 28, 28]).needsMoreCycles, isFalse);
    });
  });

  test('rata-rata hanya memakai 6 siklus terakhir', () {
    final f = _forecast([40, 40, 30, 30, 30, 30, 30, 30]);
    expect(f.averageLength, 30);
    expect(f.isIrregular, isFalse);
  });

  test('jeda lebih dari 90 hari tidak dihitung sebagai siklus', () {
    final f = _forecast([28, 300, 30]);
    expect(f.lengths, [28, 30]);
    expect(f.averageLength, 29);
    expect(f.dayOf(addDays(_first, 28 + 100)), isNull);
  });

  group('siklus tidak teratur', () {
    test('selisih 7 hari masih teratur, 8 hari tidak', () {
      expect(_forecast([26, 33]).isIrregular, isFalse);
      expect(_forecast([26, 34]).isIrregular, isTrue);
    });

    test('prediksi menjadi rentang tanpa satu hari ovulasi', () {
      final f = _forecast([26, 36]);
      final start = f.periods.last.start;
      final now = f.current!;
      expect(now.nextPeriod, DateRange(addDays(start, 26), addDays(start, 36)));
      expect(now.fertile, DateRange(addDays(start, 6), addDays(start, 22)));
      expect(now.ovulation, isNull);
      expect(f.markOf(addDays(start, 30)), DayMark.predictedPeriod);
      expect(f.markOf(addDays(start, 37)), DayMark.none);
    });

    test('anjuran konsultasi muncul bila berlangsung 3 bulan', () {
      expect(_forecast([24, 34]).shouldConsult, isFalse);
      expect(_forecast([24, 34, 36]).shouldConsult, isTrue);
      expect(_forecast([30, 30, 30, 30]).shouldConsult, isFalse);
    });
  });

  group('siklus berjalan', () {
    test('siklus berikutnya diproyeksikan sampai 3 kali', () {
      final f = _forecast([28, 28, 28], todayDay: 10);
      final next = addDays(f.periods.last.start, 28);
      expect(f.markOf(next), DayMark.predictedPeriod);
      expect(f.dayOf(next)!.projected, isTrue);
      expect(f.dayOf(addDays(next, 13))!.ovulation, addDays(next, 13));
      expect(f.markOf(addDays(next, 28 * 2)), DayMark.predictedPeriod);
      expect(f.dayOf(addDays(next, 28 * 3)), isNull);
    });

    test('terlambat: hari terus dihitung dan tidak ada proyeksi baru', () {
      final f = _forecast([28, 28, 28], todayDay: 32);
      expect(f.current!.day, 32);
      expect(f.current!.overdueDays, 3);
      expect(f.markOf(f.today), DayMark.none);
      expect(f.dayOf(addDays(f.today, 1)), isNull);
      expect(f.upcoming, isNull);
    });

    test('tepat di hari perkiraan belum dihitung terlambat', () {
      final f = _forecast([28, 28, 28], todayDay: 29);
      expect(f.current!.overdueDays, 0);
      expect(f.markOf(f.today), DayMark.predictedPeriod);
      expect(f.dayOf(addDays(f.today, 1))!.day, 2);
    });

    test('masa subur yang sudah lewat diganti siklus berikutnya', () {
      final f = _forecast([28, 28, 28], todayDay: 20);
      expect(f.upcoming!.cycleStart, addDays(f.periods.last.start, 28));
      expect(_forecast([28, 28, 28], todayDay: 15).upcoming!.cycleStart,
          f.periods.last.start);
    });

    test('hari haid hanya ditandai pasti sampai hari ini', () {
      final f = CycleForecast.from([Period(start: _first)],
          fallbackLength: 28, today: addDays(_first, 1));
      expect(f.markOf(addDays(_first, 1)), DayMark.period);
      expect(f.markOf(addDays(_first, 2)), DayMark.predictedPeriod);
      expect(f.markOf(addDays(_first, -1)), DayMark.none);
    });

    test('siklus lampau memakai panjang sebenarnya', () {
      final f = _forecast([24, 30]);
      expect(f.markOf(addDays(_first, 9)), DayMark.ovulation);
    });

    test('siklus sangat pendek tidak menampilkan masa subur', () {
      final f = _forecast([15, 15]);
      expect(f.current!.fertile, isNull);
      expect(f.upcoming, isNull);
    });
  });
}
