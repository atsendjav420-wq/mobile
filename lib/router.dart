// lib/router.dart
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import 'data/places.dart';
import 'screens/add_place_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'screens/map_picker_screen.dart';
import 'screens/places_map_screen.dart';
import 'screens/places_screen.dart';
import 'screens/settings_screen.dart';
import 'state/auth_service.dart';

final router = GoRouter(
  refreshListenable: auth,
  redirect: (context, state) {
    final onLogin = state.matchedLocation == '/login';
    if (!auth.loggedIn) return onLogin ? null : '/login';
    if (onLogin) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    ShellRoute(
      builder: (context, state, child) =>
          HomeShell(location: state.matchedLocation, child: child),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const PlacesScreen()),
        GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      ],
    ),
    GoRoute(path: '/add', builder: (_, __) => const AddPlaceScreen()),
    GoRoute(
      path: '/map',
      builder: (_, state) => MapPickerScreen(
        args: state.extra as MapPickerArgs? ?? const MapPickerArgs(),
      ),
    ),
    GoRoute(path: '/places-map', builder: (_, __) => const PlacesMapScreen()),
    GoRoute(
      path: '/place/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        final matches = places.where((p) => p.id == id);
        if (matches.isEmpty) {
          return const Scaffold(body: Center(child: Text('Газар олдсонгүй')));
        }
        return DetailScreen(place: matches.first);
      },
    ),
    GoRoute(
      path: '/change-password',
      builder: (_, __) => const ChangePasswordScreen(),
    ),
  ],
);
