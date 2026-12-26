import 'package:dekap/design_system/components/focus_ring.dart';
import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_component_tokens.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

class DekapSurfaceCard extends StatelessWidget {
  const DekapSurfaceCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(DekapComponentSize.cardPadding),
    this.onTap,
    this.elevated = true,
    this.borderColor,
  });

  final Widget child;
  final Color? color;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final bool elevated;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    const radius =
        BorderRadius.all(Radius.circular(DekapComponentSize.cardRadius));
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated ? DekapShadow.card : null,
      ),
      child: Material(
        color: color ?? context.dekapColors.cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: borderColor == null
              ? BorderSide.none
              : BorderSide(color: borderColor!, width: DekapBorderWidth.thick),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
    if (onTap == null) return card;
    return FocusRing(radius: DekapComponentSize.cardRadius, child: card);
  }
}
