import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:dekap/design_system/tokens/dekap_typography.dart';
import 'package:flutter/material.dart';

class DekapNavItem {
  const DekapNavItem(
      {required this.icon, required this.activeIcon, required this.label});

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class DekapNavBar extends StatelessWidget {
  const DekapNavBar(
      {super.key,
      required this.items,
      required this.currentIndex,
      required this.onSelected});

  final List<DekapNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: DekapSpace.s3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s5),
        child: Container(
          height: DekapSize.navHeight,
          padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s2),
          decoration: BoxDecoration(
            color: c.inverseSurface,
            borderRadius: BorderRadius.circular(DekapRadius.pill),
            boxShadow: DekapShadow.lg,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              children: [
                for (final (i, item) in items.indexed)
                  if (i == currentIndex)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth -
                              (items.length - 1) * DekapSize.controlSm),
                      child: _NavButton(
                          item: item,
                          selected: true,
                          onTap: () => onSelected(i)),
                    )
                  else
                    Expanded(
                      child: _NavButton(
                          item: item,
                          selected: false,
                          onTap: () => onSelected(i)),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton(
      {required this.item, required this.selected, required this.onTap});

  final DekapNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final fg = selected ? c.onPrimary : c.onInverseSurface.withOpacity(0.72);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Center(
            child: AnimatedContainer(
              duration: DekapMotion.duration(context, DekapDuration.base),
              curve: DekapEasing.standard,
              height: DekapSize.controlMd,
              decoration: BoxDecoration(
                color: selected ? c.primary : c.inverseSurface,
                borderRadius: BorderRadius.circular(DekapRadius.pill),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: selected ? DekapSpace.s3 : DekapSpace.s0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(selected ? item.activeIcon : item.icon,
                        size: DekapSize.iconMd, color: fg),
                    if (selected) ...[
                      const SizedBox(width: DekapSpace.inlineSm),
                      Flexible(
                          child: Text(item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textScaler: MediaQuery.textScalerOf(context)
                                  .clamp(maxScaleFactor: 1.3),
                              style: DekapType.label.copyWith(color: fg))),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
