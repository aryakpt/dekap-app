import 'package:dekap/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const items = [
    DekapNavItem(
        icon: PhosphorIconsRegular.house,
        activeIcon: PhosphorIconsFill.house,
        label: 'Beranda'),
    DekapNavItem(
        icon: PhosphorIconsRegular.chartLineUp,
        activeIcon: PhosphorIconsFill.chartLineUp,
        label: 'Grafik'),
    DekapNavItem(
        icon: PhosphorIconsBold.plus,
        activeIcon: PhosphorIconsFill.notePencil,
        label: 'Catat',
        emphasized: true),
    DekapNavItem(
        icon: PhosphorIconsRegular.calendarHeart,
        activeIcon: PhosphorIconsFill.calendarHeart,
        label: 'Jadwal'),
    DekapNavItem(
        icon: PhosphorIconsRegular.user,
        activeIcon: PhosphorIconsFill.user,
        label: 'Profil'),
  ];

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  late final _fade = _controller
      .drive(CurveTween(curve: DekapEasing.enter))
      .drive(Tween<double>(begin: 0.4, end: 1));

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.navigationShell.currentIndex ==
        widget.navigationShell.currentIndex) {
      return;
    }
    _controller
      ..duration = DekapMotion.duration(context, DekapDuration.base)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.navigationShell;
    return Scaffold(
      extendBody: true,
      body: FadeTransition(opacity: _fade, child: shell),
      bottomNavigationBar: DekapNavBar(
        items: AppShell.items,
        currentIndex: shell.currentIndex,
        onSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
