import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/schedule/domain/usecases/immunization_plan.dart';
import 'package:material_ui/material_ui.dart';

const immunizationPausedText =
    'Pengingat imunisasi dijeda selama dirawat. Tanyakan jadwal imunisasinya ke '
    'dokter yang merawat, lalu catat yang sudah diberikan.';

String visitTitle(int month) => month == 0 ? 'Saat lahir' : 'Usia $month bulan';

class VisitHeader extends StatelessWidget {
  const VisitHeader(this.visit, {super.key});

  final ImmunizationVisit visit;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final status = switch (visit.status) {
      VisitStatus.done => 'Lengkap',
      VisitStatus.upcoming => 'Mulai ${formatTanggal(visit.date)}',
      VisitStatus.due when visit.month == 0 => 'Diberikan sebelum usia 24 jam',
      VisitStatus.due => 'Sudah waktunya sejak ${formatTanggal(visit.date)}',
      VisitStatus.late => 'Belum lengkap dicatat, jadwalnya '
          '${formatTanggalPendek(visit.date)} ${visit.date.year}',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(visitTitle(visit.month),
            style: DekapType.title.copyWith(color: c.foreground)),
        const SizedBox(height: DekapSpace.half),
        Text(status,
            style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
      ],
    );
  }
}
