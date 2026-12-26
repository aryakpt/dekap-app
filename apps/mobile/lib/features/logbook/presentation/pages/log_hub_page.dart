import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/presentation/widgets/baby_picker.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_hub.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:material_ui/material_ui.dart';

class LogHubPage extends StatelessWidget {
  const LogHubPage({super.key, required this.phase});

  final Phase phase;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Scaffold(
      body: DekapBackdrop(
        intensity: 0.6,
        calm: true,
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
                DekapLayout.gutter(context),
                DekapSpace.s4,
                DekapLayout.gutter(context),
                DekapSpace.s10 + MediaQuery.paddingOf(context).bottom),
            children: [
              Text('Catat', style: DekapType.h1.copyWith(color: c.foreground)),
              const SizedBox(height: DekapSpace.s4),
              const BabyFilter(),
              LogHub(phase: phase),
            ],
          ),
        ),
      ),
    );
  }
}
