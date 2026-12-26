import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value,
      {super.key, this.spacing = DekapSpace.s1});

  final String label;
  final String value;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    // Dua kolom terlalu sempit untuk huruf besar dan memotong kata.
    final stacked = usesLargeText(context);
    final labelText =
        Text(label, style: DekapType.bodySm.copyWith(color: c.foregroundMuted));
    final valueText = Text(value,
        textAlign: stacked ? TextAlign.start : TextAlign.end,
        style: DekapType.label.copyWith(color: c.foreground));
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing),
      child: stacked
          ? SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [labelText, valueText],
              ),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: labelText),
                const SizedBox(width: DekapSpace.s3),
                Expanded(child: valueText),
              ],
            ),
    );
  }
}

bool usesLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;
