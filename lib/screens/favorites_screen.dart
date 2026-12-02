// lib/screens/favorites_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/places.dart';
import '../state/favorites.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Дуртай газрууд')),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: favoriteIds,
        builder: (context, ids, _) {
          final favs = places.where((p) => ids.contains(p.id)).toList();
          if (favs.isEmpty) {
            return const Center(child: Text('Дуртай газар алга'));
          }
          return ListView(
            children: [
              for (final p in favs)
                ListTile(
                  leading: CircleAvatar(
                    backgroundImage: p.imageProvider,
                    onBackgroundImageError: (_, __) {},
                    child: null,
                  ),
                  title: Text(p.name),
                  subtitle: Text(p.region),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Дуртайгаас хасах',
                    onPressed: () => toggleFavorite(p.id),
                  ),
                  onTap: () => context.push('/place/${p.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}
