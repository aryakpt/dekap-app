import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_component_tokens.dart';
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

  static const double _indicatorWidth = DekapSize.controlLg;
  static const double _indicatorHeight = DekapSize.iconLg;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.navBg,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(DekapRadius.xl2)),
        boxShadow: DekapShadow.nav,
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: DekapSpace.s2),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              DekapSpace.s2, DekapSpace.s1, DekapSpace.s2, 0),
          child: SizedBox(
            height: DekapComponentSize.navHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration:
                          DekapMotion.duration(context, DekapDuration.slow),
                      curve: DekapEasing.standard,
                      top: DekapSpace.s2,
                      left: itemWidth * currentIndex +
                          (itemWidth - _indicatorWidth) / 2,
                      width: _indicatorWidth,
                      height: _indicatorHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.navItemActive,
                          borderRadius: BorderRadius.circular(DekapRadius.pill),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (final (i, item) in items.indexed)
                          Expanded(
                            child: _NavButton(
                              item: item,
                              selected: i == currentIndex,
                              onTap: () => onSelected(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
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
    final duration = DekapMotion.duration(context, DekapDuration.base);
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: item.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            children: [
              const SizedBox(height: DekapSpace.s2),
              SizedBox(
                height: DekapNavBar._indicatorHeight,
                child: AnimatedSwitcher(
                  duration: duration,
                  child: Icon(
                    selected ? item.activeIcon : item.icon,
                    key: ValueKey(selected),
                    size: DekapSize.iconMd,
                    color: selected ? c.onPrimary : c.navItem,
                  ),
                ),
              ),
              const SizedBox(height: DekapSpace.half),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    style: DefaultTextStyle.of(context)
                        .style
                        .merge(DekapType.caption.copyWith(
                          color: selected ? c.navItemActive : c.navItem,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        )),
                    child: Text(item.label, maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
