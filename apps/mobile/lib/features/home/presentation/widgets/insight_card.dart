import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class Insight {
  const Insight(
      {required this.tint,
      required this.art,
      required this.title,
      required this.body,
      this.source});

  final DekapTint tint;
  final DekapArt art;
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
    final c = context.dekapColors;
    final main = insights.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DekapSurfaceCard(
          elevated: false,
          color: main.tint.background,
          child: Row(
            children: [
              Expanded(
                child: _InsightText(
                    insight: main,
                    titleStyle: DekapType.title,
                    color: c.foreground),
              ),
              const SizedBox(width: DekapSpace.s3),
              ArtImage(main.art, size: DekapSize.artLg),
            ],
          ),
        ),
        for (final insight in insights.skip(1))
          Padding(
            padding: const EdgeInsets.only(top: DekapSpace.s5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ArtBubble(insight.art, color: insight.tint.background),
                const SizedBox(width: DekapSpace.s4),
                Expanded(
                  child: _InsightText(
                      insight: insight,
                      titleStyle: DekapType.bodyStrong,
                      color: c.foregroundMuted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _InsightText extends StatelessWidget {
  const _InsightText(
      {required this.insight, required this.titleStyle, required this.color});

  final Insight insight;
  final TextStyle titleStyle;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(insight.title,
              style:
                  titleStyle.copyWith(color: context.dekapColors.foreground)),
          const SizedBox(height: DekapSpace.s1),
          Text(insight.body, style: DekapType.bodySm.copyWith(color: color)),
          if (insight.source case final source?) ...[
            const SizedBox(height: DekapSpace.s1),
            Text('Sumber: $source',
                style: DekapType.caption.copyWith(color: color)),
          ],
        ],
      );
}
