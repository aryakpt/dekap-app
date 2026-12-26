import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class Insight {
  const Insight(
      {required this.tint,
      required this.icon,
      required this.title,
      required this.body,
      this.source});

  final DekapTint tint;
  final IconData icon;
  final String title;
  final String body;
  final String? source;
}

/// Info pertama tampil besar karena paling penting untuk fase itu.
class InsightSection extends StatelessWidget {
  const InsightSection({super.key, required this.insights});

  final List<Insight> insights;

  @override
  Widget build(BuildContext context) {
    final main = insights.first;
    final others = insights.skip(1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DekapSurfaceCard(
          elevated: false,
          color: main.tint.background,
          child: _InsightText(
              insight: main,
              iconSize: DekapSize.iconLg,
              titleStyle: DekapType.h3.copyWith(color: main.tint.foreground),
              bodyStyle: DekapType.body.copyWith(color: main.tint.foreground),
              sourceColor: main.tint.foreground),
        ),
        for (final insight in others)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                DekapSpace.s5, DekapSpace.s5, DekapSpace.s5, 0),
            child: _InsightText(
                insight: insight,
                iconSize: DekapSize.iconMd,
                titleStyle: DekapType.bodyStrong
                    .copyWith(color: context.dekapColors.foreground),
                bodyStyle: DekapType.bodySm
                    .copyWith(color: context.dekapColors.foregroundMuted),
                sourceColor: context.dekapColors.foregroundMuted),
          ),
      ],
    );
  }
}

class _InsightText extends StatelessWidget {
  const _InsightText(
      {required this.insight,
      required this.iconSize,
      required this.titleStyle,
      required this.bodyStyle,
      required this.sourceColor});

  final Insight insight;
  final double iconSize;
  final TextStyle titleStyle;
  final TextStyle bodyStyle;
  final Color sourceColor;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: DekapSize.iconLg,
              child: Icon(insight.icon,
                  size: iconSize, color: insight.tint.accent)),
          const SizedBox(width: DekapSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title, style: titleStyle),
                const SizedBox(height: DekapSpace.s1),
                Text(insight.body, style: bodyStyle),
                if (insight.source case final source?) ...[
                  const SizedBox(height: DekapSpace.s1),
                  Text('Sumber: $source',
                      style: DekapType.caption.copyWith(color: sourceColor)),
                ],
              ],
            ),
          ),
        ],
      );
}
