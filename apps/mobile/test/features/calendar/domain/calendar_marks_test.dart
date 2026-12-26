import 'package:dekap/features/calendar/domain/entities/calendar_mark.dart';
import 'package:dekap/features/calendar/domain/usecases/calendar_marks.dart';
import 'package:dekap/features/calendar/domain/usecases/day_logs.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('kehamilan', () {
    final data = PregnancyData(lmp: DateTime(2026, 3, 1));
    CalendarMark after(int days) =>
        pregnancyMark(data, DateTime(2026, 3, 1 + days));

    test('batas trimester sama dengan banner Beranda', () {
      expect(after(-1), CalendarMark.none);
      expect(after(0), CalendarMark.trimester1);
      expect(after(14 * 7 - 1), CalendarMark.trimester1);
      expect(after(14 * 7), CalendarMark.trimester2);
      expect(after(28 * 7 - 1), CalendarMark.trimester2);
      expect(after(28 * 7), CalendarMark.trimester3);
    });

    test('perkiraan lahir dan batas 44 minggu', () {
      expect(pregnancyMark(data, DateTime(2026, 12, 6)), CalendarMark.dueDate);
      expect(after(44 * 7), CalendarMark.trimester3);
      expect(after(44 * 7 + 1), CalendarMark.none);
    });
  });

  group('bayi', () {
    test('genap bulan mengikuti tanggal lahir', () {
      final birth = DateTime(2026, 11, 15);
      expect(completedMonthOn(birth, DateTime(2026, 11, 15)), isNull);
      expect(completedMonthOn(birth, DateTime(2026, 12, 15)), 1);
      expect(completedMonthOn(birth, DateTime(2027, 11, 15)), 12);
      expect(completedMonthOn(birth, DateTime(2026, 10, 15)), isNull);
    });

    test('lahir tanggal 31 genap di hari terakhir bulan pendek', () {
      final birth = DateTime(2026, 12, 31);
      expect(completedMonthOn(birth, DateTime(2027, 2, 28)), 2);
      expect(completedMonthOn(birth, DateTime(2027, 2, 27)), isNull);
      expect(completedMonthOn(birth, DateTime(2027, 3, 31)), 3);
      expect(completedMonthOn(birth, DateTime(2028, 2, 29)), 14);
    });

    test('awal usia koreksi hanya untuk bayi prematur', () {
      BabyData born(int? weeks) => BabyData(
          birthDate: DateTime(2026, 12, 1),
          gestationalWeeks: weeks,
          weightGram: 1600);
      expect(correctedStartOf(born(32)), DateTime(2027, 1, 26));
      expect(babyMark(born(32), DateTime(2027, 1, 26)),
          CalendarMark.correctedStart);
      expect(correctedStartOf(born(38)), isNull);
      expect(correctedStartOf(born(null)), isNull);
      expect(babyMark(born(38), DateTime(2026, 12, 1)), CalendarMark.birth);
    });
  });

  group('catatan per hari', () {
    test('sesi mendekap lewat tengah malam masuk ke dua hari', () {
      final kmc = KmcSession(
          id: 'k',
          at: DateTime(2026, 12, 24, 23),
          endedAt: DateTime(2026, 12, 25, 1),
          baby: 1);
      expect(logsByDay([kmc]).keys,
          [DateTime(2026, 12, 24), DateTime(2026, 12, 25)]);
    });

    test('sesi yang selesai tepat tengah malam hanya satu hari', () {
      final kmc = KmcSession(
          id: 'k',
          at: DateTime(2026, 12, 24, 23),
          endedAt: DateTime(2026, 12, 25),
          baby: 1);
      expect(logsByDay([kmc]).keys, [DateTime(2026, 12, 24)]);
    });

    test('catatan bayi kembar dikelompokkan terpisah', () {
      Diaper diaper(String id, int baby) => Diaper(
          id: id,
          at: DateTime(2026, 12, 24, 8),
          baby: baby,
          type: DiaperType.wet);
      final groups =
          groupLogs([diaper('a', 2), diaper('b', 1), diaper('c', 2)]);
      expect(groups.keys, [
        (kind: LogKind.diaper, baby: 1),
        (kind: LogKind.diaper, baby: 2),
      ]);
      expect(groups[(kind: LogKind.diaper, baby: 2)], hasLength(2));
    });
  });
}
