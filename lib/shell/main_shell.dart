import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Kerangka dengan bilah navigasi bawah (4 tab sesuai desain).
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Symbols.home),
            selectedIcon: Icon(Symbols.home, fill: 1),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Symbols.sensors),
            selectedIcon: Icon(Symbols.sensors, fill: 1),
            label: 'Gempa',
          ),
          NavigationDestination(
            icon: Icon(Symbols.partly_cloudy_day),
            selectedIcon: Icon(Symbols.partly_cloudy_day, fill: 1),
            label: 'Cuaca',
          ),
          NavigationDestination(
            icon: Icon(Symbols.person),
            selectedIcon: Icon(Symbols.person, fill: 1),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
