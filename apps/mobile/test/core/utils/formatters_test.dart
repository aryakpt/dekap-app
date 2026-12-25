import 'package:dekap/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('waktu lalu memakai bahasa sehari-hari', () {
    final now = DateTime(2026, 12, 25, 10);
    expect(formatLalu(now, now), 'baru saja');
    expect(
        formatLalu(DateTime(2026, 12, 25, 7, 30), now), '2 jam 30 menit lalu');
    expect(formatLalu(DateTime(2026, 12, 24, 23), now), '11 jam lalu');
    expect(formatLalu(DateTime(2026, 12, 24, 9), now), 'kemarin pukul 09.00');
    expect(formatLalu(DateTime(2026, 12, 23, 23), now), '2 hari lalu');
  });
}
