import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/pages/contraction_page.dart';
import 'package:dekap/features/logbook/presentation/pages/kick_page.dart';
import 'package:dekap/features/logbook/presentation/pages/kmc_page.dart';
import 'package:dekap/features/logbook/presentation/pages/milk_page.dart';
import 'package:dekap/features/logbook/presentation/pages/nursing_page.dart';
import 'package:dekap/features/logbook/presentation/pages/simple_log_page.dart';
import 'package:dekap/features/logbook/presentation/pages/supplement_page.dart';
import 'package:dekap/features/schedule/presentation/pages/immunization_page.dart';
import 'package:material_ui/material_ui.dart';

class LogKindPage extends StatelessWidget {
  const LogKindPage({super.key, required this.kind});

  final LogKind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
        LogKind.kick => const KickPage(),
        LogKind.contraction => const ContractionPage(),
        LogKind.supplement => const SupplementPage(),
        LogKind.nursing || LogKind.bottle => const NursingPage(),
        LogKind.kmc => const KmcPage(),
        LogKind.milkBag => const MilkPage(),
        LogKind.immunization => const ImmunizationPage(),
        _ => SimpleLogPage(kind: kind),
      };
}
