import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DekapSpace.s1),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: DekapType.bodySm.copyWith(color: c.foregroundMuted))),
          const SizedBox(width: DekapSpace.s3),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: DekapType.label.copyWith(color: c.foreground)),
          ),
        ],
      ),
    );
  }
}
