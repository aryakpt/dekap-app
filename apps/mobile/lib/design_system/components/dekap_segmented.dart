import 'dart:math' as math;

import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:dekap/design_system/tokens/dekap_typography.dart';
import 'package:material_ui/material_ui.dart';

class DekapSegmented<T> extends StatelessWidget {
  const DekapSegmented(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged});

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  double _widestLabel(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    var widest = 0.0;
    for (final label in options.values) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: base.merge(DekapType.label)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final needed =
          (_widestLabel(context) + DekapSpace.s3 * 2 + 2) * options.length;
      final stacked = needed > constraints.maxWidth;
      return SizedBox(
        width: double.infinity,
        child: SegmentedButton<T>(
          direction: stacked ? Axis.vertical : Axis.horizontal,
          showSelectedIcon: false,
          style: ButtonStyle(
            padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: DekapSpace.s3)),
            shape: stacked
                ? const WidgetStatePropertyAll(RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.all(Radius.circular(DekapRadius.lg))))
                : null,
          ),
          segments: [
            for (final MapEntry(:key, value: label) in options.entries)
              ButtonSegment(value: key, label: Text(label)),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.first),
        ),
      );
    });
  }
}
