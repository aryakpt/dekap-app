import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class ErasingPage extends StatelessWidget {
  const ErasingPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(DekapSpace.s8),
              child: Semantics(
                liveRegion: true,
                child: Text('Menghapus data…',
                    textAlign: TextAlign.center,
                    style: DekapType.h3
                        .copyWith(color: context.dekapColors.foreground)),
              ),
            ),
          ),
        ),
      );
}
