import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class FieldPair extends StatelessWidget {
  const FieldPair(
      {super.key, required this.first, required this.second, this.secondWidth});

  static const _minWidth = 300.0;

  final Widget first;
  final Widget second;
  final double? secondWidth;

  @override
  Widget build(BuildContext context) {
    final minWidth = MediaQuery.textScalerOf(context).scale(_minWidth);
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < minWidth) {
        return Column(children: [
          first,
          const SizedBox(height: DekapSpace.s4),
          second,
        ]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: first),
          const SizedBox(width: DekapSpace.s3),
          if (secondWidth case final width?)
            SizedBox(width: width, child: second)
          else
            Expanded(child: second),
        ],
      );
    });
  }
}
