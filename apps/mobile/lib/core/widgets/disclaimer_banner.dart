import 'package:material_ui/material_ui.dart';

import 'package:dekap/design_system/design_system.dart';

class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner(
      {super.key,
      this.text =
          'Perkiraan, bukan diagnosis. Diskusikan dengan tenaga kesehatan.'});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Container(
      padding: const EdgeInsets.all(DekapSpace.insetMd),
      decoration: BoxDecoration(
        color: c.infoSubtle,
        borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.md)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline,
              size: DekapSize.iconSm, color: c.onInfoSubtle),
          const SizedBox(width: DekapSpace.s3),
          Expanded(
              child: Text(text,
                  style: DekapType.bodySm.copyWith(color: c.onInfoSubtle))),
        ],
      ),
    );
  }
}
