import 'package:dekap/design_system/components/focus_ring.dart';
import 'package:dekap/design_system/components/pressable_scale.dart';
import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_component_tokens.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:dekap/design_system/tokens/dekap_typography.dart';
import 'package:material_ui/material_ui.dart';

class DekapNavItem {
  const DekapNavItem(
      {required this.icon,
      required this.activeIcon,
      required this.label,
      this.emphasized = false});

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool emphasized;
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

  static const double _rise = DekapSpace.s5;
  static const double _side = DekapSpace.s2;
  static const double _indicatorWidth = DekapSize.controlLg;
  static const double _indicatorHeight = DekapSize.iconLg;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final emphasized = items.indexWhere((item) => item.emphasized);
    const height = _rise + DekapSpace.s1 + DekapComponentSize.navHeight;
    return CustomPaint(
      painter: _BarPainter(
        color: c.navBg,
        bumpAt: emphasized < 0 ? null : (emphasized + 0.5) / items.length,
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: DekapSpace.s2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration:
                          DekapMotion.duration(context, DekapDuration.slow),
                      curve: DekapEasing.standard,
                      top: _rise + DekapSpace.s2,
                      left: itemWidth * currentIndex +
                          (itemWidth - _indicatorWidth) / 2,
                      width: _indicatorWidth,
                      height: _indicatorHeight,
                      child: AnimatedOpacity(
                        duration:
                            DekapMotion.duration(context, DekapDuration.fast),
                        opacity: items[currentIndex].emphasized ? 0 : 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.dekapDecor.clay.background,
                            borderRadius:
                                BorderRadius.circular(DekapRadius.pill),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final (i, item) in items.indexed)
                          Expanded(
                            child: SizedBox(
                              height: item.emphasized ? height : height - _rise,
                              child: _NavButton(
                                item: item,
                                selected: i == currentIndex,
                                onTap: () => onSelected(i),
                              ),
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
    final iconColor = item.emphasized
        ? c.onPrimary
        : (selected ? c.navItemActive : c.navItem);
    final icon = AnimatedSwitcher(
      duration: duration,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
            scale: Tween<double>(begin: 0.8, end: 1).animate(animation),
            child: child),
      ),
      child: Icon(
        selected ? item.activeIcon : item.icon,
        key: ValueKey(selected),
        size: DekapSize.iconMd,
        color: iconColor,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: item.label,
        child: FocusRing(
          child: InkWell(
            onTap: onTap,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            child: Column(
              children: [
                SizedBox(
                    height: item.emphasized ? DekapSpace.s1 : DekapSpace.s2),
                if (item.emphasized)
                  PressableScale(
                    child: Container(
                      width: DekapSize.fab,
                      height: DekapSize.fab,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.primary,
                        boxShadow: DekapShadow.md,
                      ),
                      child: icon,
                    ),
                  )
                else
                  SizedBox(
                      height: DekapNavBar._indicatorHeight,
                      child: PressableScale(child: icon)),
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
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({required this.color, required this.bumpAt});

  final Color color;
  final double? bumpAt;

  @override
  void paint(Canvas canvas, Size size) {
    const top = DekapNavBar._rise;
    const radius = Radius.circular(DekapRadius.xl2);
    const halfBump = DekapSize.fab;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, top + radius.y)
      ..arcToPoint(Offset(radius.x, top), radius: radius);
    if (bumpAt case final at?) {
      final cx = DekapNavBar._side + (size.width - DekapNavBar._side * 2) * at;
      const peak = -DekapSpace.s1;
      path
        ..lineTo(cx - halfBump, top)
        ..cubicTo(
            cx - halfBump * 0.6, top, cx - halfBump * 0.55, peak, cx, peak)
        ..cubicTo(cx + halfBump * 0.55, peak, cx + halfBump * 0.6, top,
            cx + halfBump, top);
    }
    path
      ..lineTo(size.width - radius.x, top)
      ..arcToPoint(Offset(size.width, top + radius.y), radius: radius)
      ..lineTo(size.width, size.height)
      ..close();
    for (final shadow in DekapShadow.nav) {
      canvas.drawPath(path.shift(shadow.offset), shadow.toPaint());
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool hitTest(Offset position) => position.dy >= DekapNavBar._rise;

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.color != color || old.bumpAt != bumpAt;
}
