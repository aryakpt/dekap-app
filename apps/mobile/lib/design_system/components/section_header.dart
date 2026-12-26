import 'package:dekap/design_system/components/focus_ring.dart';
import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_icons.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:dekap/design_system/tokens/dekap_typography.dart';
import 'package:material_ui/material_ui.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title,
      {super.key, this.action, this.onAction, this.actionTooltip});

  final String title;
  final String? action;
  final VoidCallback? onAction;
  final String? actionTooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final heading = Semantics(
      container: true,
      header: true,
      child: Text(title, style: DekapType.h3.copyWith(color: c.foreground)),
    );
    if (action == null) return heading;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: DekapSpace.s3,
        children: [
          heading,
          MergeSemantics(
            child: Tooltip(
              message: actionTooltip ?? action!,
              child: FocusRing(
                child: InkWell(
                  onTap: onAction,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(DekapRadius.sm)),
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(minHeight: DekapSize.touchMin),
                    child: Semantics(
                      button: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(action!,
                                textAlign: TextAlign.end,
                                style: DekapType.bodySm
                                    .copyWith(color: c.foregroundMuted)),
                          ),
                          const SizedBox(width: DekapSpace.s1),
                          Icon(DekapIcons.caretRight,
                              size: DekapSize.iconXs, color: c.foregroundMuted),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
