import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Kehamilan', () {
    test('HPL = HPHT + 280 hari (HPHT 1 Mar 2026 → 6 Des 2026)', () {
      expect(dueDateFromLmp(DateTime(2026, 3, 1)), DateTime(2026, 12, 6));
    });

    test('usia kehamilan dalam minggu + hari', () {
      final age =
          gestationalAge(DateTime(2026, 3, 1), today: DateTime(2026, 5, 6));
      expect(age, const WeeksDays(9, 3));
    });
  });

  group('Usia koreksi', () {
    test('lahir 30 minggu, usia kronologis 16 minggu → koreksi 6 minggu', () {
      final birth = DateTime(2026, 1, 1);
      final today = birth.add(const Duration(days: 16 * 7));
      expect(chronologicalAge(birth, today: today), const WeeksDays(16, 0));
      expect(correctedAge(birth, gestationalWeeksAtBirth: 30, today: today),
          const WeeksDays(6, 0));
    });

    test('lahir 38 minggu tidak prematur dan tanpa usia koreksi', () {
      expect(isPremature(38), isFalse);
      expect(
          correctedAge(DateTime(2026, 1, 1),
              gestationalWeeksAtBirth: 38, today: DateTime(2026, 3, 1)),
          isNull);
    });

    test('usia koreksi tidak negatif sebelum HPL', () {
      final birth = DateTime(2026, 1, 1);
      expect(
        correctedAge(birth,
            gestationalWeeksAtBirth: 30,
            today: birth.add(const Duration(days: 14))),
        const WeeksDays(0, 0),
      );
    });
  });

  group('Siklus & masa subur (F-04)', () {
    test('siklus 30 hari: ovulasi hari ke-16, jendela subur hari ke-11 s.d. 17',
        () {
      final start = DateTime(2026, 12, 1);
      final w = fertileWindow(start, cycleLength: 30);
      expect(w.ovulationDay, 16);
      expect(w.startDay, 11);
      expect(w.endDay, 17);
      expect(w.ovulation, DateTime(2026, 12, 16));
    });

    test('hari siklus berjalan berulang setelah satu siklus penuh', () {
      final start = DateTime(2026, 11, 1);
      expect(cycleDay(start, cycleLength: 28, today: DateTime(2026, 11, 1)), 1);
      expect(
          cycleDay(start, cycleLength: 28, today: DateTime(2026, 11, 29)), 1);
      expect(
          currentCycleStart(start,
              cycleLength: 28, today: DateTime(2026, 12, 5)),
          DateTime(2026, 11, 29));
    });
  });

  test('format tanggal Indonesia', () {
    expect(formatTanggal(DateTime(2026, 12, 6)), '6 Desember 2026');
  });
}
