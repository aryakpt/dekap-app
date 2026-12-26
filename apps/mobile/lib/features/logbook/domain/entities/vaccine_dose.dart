/// Jadwal imunisasi rutin bayi dan baduta di Lampiran Kepmenkes
/// HK.01.07/MENKES/1098/2024. Nama nilai tersimpan di database.
enum VaccineDose {
  hepatitisB0('Hepatitis B', 0),
  bcg('BCG', 1),
  opv1('Polio tetes (OPV) 1', 1),
  dpt1('DPT-HB-Hib 1', 2),
  opv2('Polio tetes (OPV) 2', 2),
  pcv1('PCV 1', 2),
  rv1('Rotavirus 1', 2),
  dpt2('DPT-HB-Hib 2', 3),
  opv3('Polio tetes (OPV) 3', 3),
  pcv2('PCV 2', 3),
  rv2('Rotavirus 2', 3),
  dpt3('DPT-HB-Hib 3', 4),
  opv4('Polio tetes (OPV) 4', 4),
  rv3('Rotavirus 3', 4),
  ipv1('Polio suntik (IPV) 1', 4),
  ipv2('Polio suntik (IPV) 2', 9),
  mr1('Campak rubela (MR) 1', 9),
  je('Japanese encephalitis (JE)', 10, regional: true),
  pcv3('PCV 3', 12),
  dpt4('DPT-HB-Hib 4', 18),
  mr2('Campak rubela (MR) 2', 18);

  const VaccineDose(this.label, this.month, {this.regional = false});

  final String label;
  final int month;

  /// Hanya diberikan di daerah tertentu.
  final bool regional;

  static final months = {for (final d in values) d.month}.toList();

  static List<VaccineDose> at(int month) => [
        for (final d in values)
          if (d.month == month) d
      ];
}
