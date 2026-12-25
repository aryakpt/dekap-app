import 'package:dekap/design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const items = [
    DekapNavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Beranda'),
    DekapNavItem(
        icon: Icons.edit_note_outlined,
        activeIcon: Icons.edit_note_rounded,
        label: 'Catat'),
    DekapNavItem(
        icon: Icons.show_chart_outlined,
        activeIcon: Icons.show_chart_rounded,
        label: 'Grafik'),
    DekapNavItem(
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month_rounded,
        label: 'Jadwal'),
    DekapNavItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: DekapNavBar(
        items: items,
        currentIndex: navigationShell.currentIndex,
        onSelected: (i) => navigationShell.goBranch(i,
            initialLocation: i == navigationShell.currentIndex),
      ),
    );
  }
}
