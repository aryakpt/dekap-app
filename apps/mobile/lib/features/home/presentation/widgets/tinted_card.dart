import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class TintedCard extends StatelessWidget {
  const TintedCard(
      {super.key,
      required this.title,
      required this.body,
      required this.children});

  final String title;
  final String body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return DekapSurfaceCard(
      elevated: false,
      color: context.dekapDecor.mint.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            header: true,
            child: Text(title,
                style: DekapType.title.copyWith(color: c.foreground)),
          ),
          const SizedBox(height: DekapSpace.s1),
          Semantics(
            container: true,
            child: Text(body,
                style: DekapType.bodySm.copyWith(color: c.foreground)),
          ),
          const SizedBox(height: DekapSpace.s4),
          ...children,
        ],
      ),
    );
  }
}
