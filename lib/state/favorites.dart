// lib/state/favorites.dart
import 'package:flutter/foundation.dart';

/// Дуртай газруудын id-ууд.
final favoriteIds = ValueNotifier<Set<String>>({});

void toggleFavorite(String id) {
  final next = {...favoriteIds.value};
  if (!next.add(id)) next.remove(id);
  favoriteIds.value = next; // шинэ Set оноох нь чухал
}
