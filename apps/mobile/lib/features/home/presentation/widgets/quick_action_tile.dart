import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class QuickActionTile extends StatelessWidget {
  const QuickActionTile(
      {super.key,
      required this.tint,
      required this.art,
      required this.label,
      required this.detail,
      required this.onTap,
      this.attention});

  static const double _width = 144;

  final DekapTint tint;
  final DekapArt art;
  final String label;
  final String detail;
  final VoidCallback onTap;

  /// Teks peringatan yang menggantikan [detail].
  final String? attention;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final scale =
        MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6).toDouble();
    return Semantics(
      button: true,
      label: 'Catat $label, ${attention ?? detail}',
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: _width * scale,
        child: DekapSurfaceCard(
          onTap: onTap,
          elevated: false,
          color: tint.background,
          padding: const EdgeInsets.all(DekapSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ArtBubble(art),
              const SizedBox(height: DekapSpace.s4),
              Text(label,
                  style: DekapType.bodyStrong.copyWith(color: c.foreground)),
              const SizedBox(height: DekapSpace.half),
              Text(attention ?? detail,
                  style: attention != null
                      ? DekapType.overline.copyWith(color: c.onErrorSubtle)
                      : DekapType.caption.copyWith(color: c.foregroundMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
