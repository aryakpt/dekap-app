import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const items = [
    DekapNavItem(
        icon: DekapIcons.house,
        activeIcon: DekapIcons.houseFill,
        label: 'Beranda'),
    DekapNavItem(
        icon: DekapIcons.chartLineUp,
        activeIcon: DekapIcons.chartLineUpFill,
        label: 'Grafik'),
    DekapNavItem(
        icon: DekapIcons.plusBold,
        activeIcon: DekapIcons.notePencilFill,
        label: 'Catat',
        emphasized: true),
    DekapNavItem(
        icon: DekapIcons.calendarHeart,
        activeIcon: DekapIcons.calendarHeartFill,
        label: 'Jadwal'),
    DekapNavItem(
        icon: DekapIcons.user,
        activeIcon: DekapIcons.userFill,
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
