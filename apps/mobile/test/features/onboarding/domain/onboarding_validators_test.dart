import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 23);

  test('tanggal tidak boleh di masa depan', () {
    expect(validatePastDate(DateTime(2026, 12, 24), today: today), isNotNull);
    expect(validatePastDate(DateTime(2026, 12, 23), today: today), isNull);
    expect(validatePastDate(null, today: today), isNotNull);
  });

  test('hasil USG yang tidak masuk akal ditolak', () {
    final today = DateTime(2026, 12, 25);
    String? weeks(String v, DateTime scan) =>
        validateScanWeeks(v, days: 0, scanDate: scan, today: today);
    expect(validateScanDate(DateTime(2026, 12, 26), today: today), isNotNull);
    expect(weeks('3', today), isNotNull);
    expect(weeks('43', today), isNotNull);
    expect(weeks('42', today), isNull);
    expect(weeks('42', DateTime(2026, 12, 1)), contains('44 minggu'));
  });

  test('perkiraan lahir dibatasi 4 minggu lalu sampai 40 minggu lagi', () {
    final today = DateTime(2026, 12, 25);
    String? check(DateTime d) => validateDueDate(d, today: today);
    expect(check(DateTime(2026, 11, 27)), isNull);
    expect(check(DateTime(2026, 11, 26)), isNotNull);
    expect(check(DateTime(2027, 10, 1)), isNull);
    expect(check(DateTime(2027, 10, 2)), isNotNull);
  });

  test('HPHT lebih dari 44 minggu lalu ditolak', () {
    expect(
        validateLmp(today.subtract(const Duration(days: 45 * 7)), today: today),
        isNotNull);
    expect(
        validateLmp(today.subtract(const Duration(days: 10 * 7)), today: today),
        isNull);
  });

  test('panjang siklus 20–45 hari', () {
    expect(validateCycleLength('19'), isNotNull);
    expect(validateCycleLength('28'), isNull);
    expect(validateCycleLength('46'), isNotNull);
    expect(validateCycleLength(''), isNotNull);
  });

  test('usia kehamilan saat lahir 20–44 minggu, hari 0–6', () {
    expect(validateGestationalWeeks('19'), isNotNull);
    expect(validateGestationalWeeks('20'), isNull);
    expect(validateGestationalWeeks('30'), isNull);
    expect(validateGestationalWeeks('45'), isNotNull);
    expect(validateGestationalDays('7'), isNotNull);
    expect(validateGestationalDays(''), isNull);
  });

  test('BB lahir wajib angka positif; nilai tidak wajar hanya minta konfirmasi',
      () {
    expect(validateBirthWeight(''), isNotNull);
    expect(validateBirthWeight('0'), isNotNull);
    expect(validateBirthWeight('1350'), isNull);
    expect(isUnusualBirthWeight(1350), isFalse);
    expect(isUnusualBirthWeight(250), isTrue);
    expect(isUnusualBirthWeight(7000), isTrue);
  });

  test('ukuran opsional boleh kosong, bila diisi harus positif', () {
    expect(validateOptionalMeasure(''), isNull);
    expect(validateOptionalMeasure('41,5'), isNull);
    expect(validateOptionalMeasure('-3'), isNotNull);
  });
}
