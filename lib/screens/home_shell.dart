// lib/screens/home_shell.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Доод навигаци: Газрууд / Дуртай / Тохиргоо.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.location, required this.child});
  final String location;
  final Widget child;

  static const _paths = ['/', '/favorites', '/settings'];

  @override
  Widget build(BuildContext context) {
    final index = _paths.indexOf(location).clamp(0, 2);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(_paths[i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Газрууд'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Дуртай'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Тохиргоо'),
        ],
      ),
    );
  }
}
