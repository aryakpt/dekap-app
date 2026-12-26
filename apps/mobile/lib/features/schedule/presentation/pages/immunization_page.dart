import 'package:dekap/app/routes.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/entities/vaccine_dose.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/baby_picker.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_history.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/schedule/domain/usecases/immunization_plan.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:dekap/features/schedule/presentation/widgets/visit_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ImmunizationPage extends ConsumerWidget {
  const ImmunizationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final visits = ref.watch(immunizationPlanProvider);
    final premature =
        ref.watch(savedProfileProvider)?.baby?.isPremature ?? false;
    final paused = ref.watch(selectedBabyInNicuProvider);
    final late = visits.any((v) => v.status == VisitStatus.late);
    return LogScaffold(
      title: 'Imunisasi',
      kind: LogKind.immunization,
      children: [
        const BabyFilter(),
        if (paused) ...[
          Text(immunizationPausedText,
              style: DekapType.body.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s4),
        ] else if (premature) ...[
          Text(
              'Jadwal bayi prematur memakai usia sejak lahir. Tanyakan ke '
              'dokter anak kalau tanggalnya perlu disesuaikan.',
              style: DekapType.body.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s4),
        ],
        if (late && !paused) ...[
          Text(
              'Kalau ada imunisasi yang memang terlewat, tanyakan imunisasi '
              'kejar ke posyandu, puskesmas, atau dokter anak.',
              style: DekapType.body.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.s4),
        ],
        for (final visit in visits)
          Padding(
            padding: const EdgeInsets.only(bottom: DekapSpace.s3),
            child: _VisitCard(visit),
          ),
        const DisclaimerBanner(
            text: 'Sumber: Kemenkes RI, Kepmenkes 1098/2024. Dokter anak bisa '
                'memakai jadwal lain, misalnya dari IDAI.'),
      ],
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard(this.visit);

  final ImmunizationVisit visit;

  @override
  Widget build(BuildContext context) => DekapSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VisitHeader(visit),
            const SizedBox(height: DekapSpace.s3),
            for (final dose in visit.doses)
              _DoseRow(dose: dose, record: visit.given[dose]),
            if (visit.missing.isNotEmpty) ...[
              const SizedBox(height: DekapSpace.s2),
              OutlinedButton(
                key: Key('record-${visit.month}'),
                onPressed: () =>
                    context.push(Routes.immunizationForm(visit.month)),
                child: const Text('Catat sudah diberikan'),
              ),
            ],
          ],
        ),
      );
}

class _DoseRow extends ConsumerWidget {
  const _DoseRow({required this.dose, required this.record});

  final VaccineDose dose;
  final Immunization? record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final record = this.record;
    final detail = record != null
        ? [
            formatTanggalLengkap(record.at),
            if (record.place.isNotEmpty) record.place,
          ].join(' · ')
        : dose.regional
            ? 'Hanya di daerah tertentu'
            : null;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DekapSize.controlMd),
      child: Row(
        children: [
          Icon(
              record == null
                  ? Icons.circle_outlined
                  : Icons.check_circle_rounded,
              semanticLabel: record == null ? 'Belum dicatat' : 'Sudah',
              color: record == null ? c.borderStrong : c.success),
          const SizedBox(width: DekapSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dose.label,
                    style: DekapType.body.copyWith(color: c.foreground)),
                if (detail != null)
                  Text(detail,
                      style:
                          DekapType.bodySm.copyWith(color: c.foregroundMuted)),
              ],
            ),
          ),
          if (record != null)
            IconButton(
              tooltip: 'Hapus catatan ${dose.label}',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => deleteLog(context, ref, record),
            ),
        ],
      ),
    );
  }
}
