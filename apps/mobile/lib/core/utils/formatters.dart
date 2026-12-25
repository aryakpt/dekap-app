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
