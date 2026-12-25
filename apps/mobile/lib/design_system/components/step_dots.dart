import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

class StepDots extends StatelessWidget {
  const StepDots({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Semantics(
      label: 'Langkah ${current + 1} dari $total',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++)
            AnimatedContainer(
              duration: DekapMotion.duration(context, DekapDuration.base),
              curve: DekapEasing.standard,
              margin: const EdgeInsets.symmetric(horizontal: DekapSpace.half),
              width: i == current ? DekapSpace.s6 : DekapSpace.s2,
              height: DekapSpace.s2,
              decoration: BoxDecoration(
                color: i <= current ? c.primary : c.border,
                borderRadius:
                    const BorderRadius.all(Radius.circular(DekapRadius.full)),
              ),
            ),
        ],
      ),
    );
  }
}
