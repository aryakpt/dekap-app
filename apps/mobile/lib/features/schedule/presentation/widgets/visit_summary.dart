import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/schedule/domain/usecases/immunization_plan.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const immunizationPausedText =
    'Pengingat imunisasi dijeda selama dirawat. Tanyakan jadwal imunisasinya ke '
    'dokter yang merawat, lalu catat yang sudah diberikan.';

const _smallBabyAdvice = {
  BirthDoseAdvice.askDoctor: 'Berat lahirnya di bawah 2.000 g, jadi waktunya '
      'bisa berbeda. Segera tanyakan ke dokter. $_smallBabySource',
  BirthDoseAdvice.askIfSmall: 'Kalau berat lahirnya di bawah 2.000 g, waktunya '
      'bisa berbeda. Segera tanyakan ke dokter. $_smallBabySource',
};
const _smallBabySource = 'Sumber: Canadian Immunization Guide.';

String visitTitle(int month) => month == 0 ? 'Saat lahir' : 'Usia $month bulan';

class VisitHeader extends ConsumerWidget {
  const VisitHeader(this.visit, {super.key});

  final ImmunizationVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final smallBaby = visit.month == 0 && visit.status != VisitStatus.done
        ? _smallBabyAdvice[ref.watch(birthDoseAdviceProvider)]
        : null;
    final status = switch (visit.status) {
      VisitStatus.done => 'Lengkap',
      _ when smallBaby != null => smallBaby,
      VisitStatus.upcoming => 'Mulai ${formatTanggal(visit.date)}',
      VisitStatus.due when visit.month == 0 =>
        daysBetween(visit.date, ref.watch(todayProvider)) <= 1
            ? 'Diberikan sebelum usia 24 jam'
            : 'Dijadwalkan saat lahir. Tanyakan ke rumah sakit apakah sudah '
                'diberikan',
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
