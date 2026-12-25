import 'package:dekap/core/clinical/clinical_dates.dart';

String formatGram(int gram) {
  final digits = gram.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '$buffer g';
}

const hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulanPanjang = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];
const _bulanPendek = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des'
];

String formatBulan(DateTime d) => '${_bulanPanjang[d.month - 1]} ${d.year}';

String formatHariTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulanPendek[d.month - 1]}';

String formatTanggalPendek(DateTime d) =>
    '${d.day} ${_bulanPendek[d.month - 1]}';

String formatTanggalLengkap(DateTime d) => '${formatHariTanggal(d)} ${d.year}';

String formatUkuran(double? value) => value == null
    ? ''
    : (value == value.roundToDouble() ? '${value.round()}' : '$value')
        .replaceAll('.', ',');

String formatJam(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

String formatDurasi(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes % 60;
  if (d.inMinutes < 1) return '${d.inSeconds} detik';
  return [
    if (hours > 0) '$hours jam',
    if (minutes > 0) '$minutes menit',
  ].join(' ');
}

String formatStopwatch(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final base = '${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  return d.inHours > 0 ? '${d.inHours}:$base' : base;
}

String formatLalu(DateTime at, DateTime now) {
  final elapsed = now.difference(at);
  if (elapsed.inMinutes < 1) return 'baru saja';
  final days = daysBetween(at, now);
  if (days == 0 || elapsed.inHours < 12) return '${formatDurasi(elapsed)} lalu';
  return days == 1 ? 'kemarin pukul ${formatJam(at)}' : '$days hari lalu';
}
