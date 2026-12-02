// lib/widgets/favorite_button.dart
import 'package:flutter/material.dart';

import '../state/favorites.dart';

/// Дуртай гэж тэмдэглэх/хасах зүрхэн товч.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.placeId});
  final String placeId;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: favoriteIds,
      builder: (context, ids, _) {
        final fav = ids.contains(placeId);
        return IconButton(
          isSelected: fav,
          tooltip: fav ? 'Дуртайгаас хасах' : 'Дуртайд нэмэх',
          icon: const Icon(Icons.favorite_border),
          selectedIcon: const Icon(Icons.favorite, color: Colors.redAccent),
          onPressed: () => toggleFavorite(placeId),
        );
      },
    );
  }
}
