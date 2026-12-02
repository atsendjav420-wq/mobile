// lib/screens/places_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/places.dart';
import '../models/place.dart';
import '../state/ratings.dart';
import '../widgets/place_card.dart';

enum PlaceSort { none, rating }

/// Газрууд: нэрээр хайх, улирлаар шүүх, дундаж үнэлгээгээр эрэмбэлэх.
class PlacesScreen extends StatefulWidget {
  const PlacesScreen({super.key});

  @override
  State<PlacesScreen> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends State<PlacesScreen> {
  final _search = TextEditingController();
  bool _searching = false;
  String _query = '';
  String? _season; // null = бүгд
  PlaceSort _sort = PlaceSort.none;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Place> _visible(Map<String, int> ratings) {
    final q = _query.trim().toLowerCase();
    final list = places.where((p) {
      final matchQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.region.toLowerCase().contains(q);
      final matchSeason = _season == null || p.bestSeason == _season;
      return matchQuery && matchSeason;
    }).toList();
    if (_sort == PlaceSort.rating) {
      // Хэрэглэгч од өгөхөд ratings өөрчлөгдөж эрэмбэ шууд шинэчлэгдэнэ
      list.sort((a, b) => ratingOf(b, ratings)
          .average
          .compareTo(ratingOf(a, ratings).average));
    }
    return list;
  }

  Future<void> _add() async {
    final place = await context.push<Place>('/add');
    if (place != null && mounted) setState(() => places.add(place));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _search,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Газрын нэрээр хайх',
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _query = v),
              )
            : const Text('Аяллын газрууд'),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            tooltip: _searching ? 'Хайлт хаах' : 'Хайх',
            onPressed: () => setState(() {
              _searching = !_searching;
              if (!_searching) {
                _search.clear();
                _query = '';
              }
            }),
          ),
          PopupMenuButton<PlaceSort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Эрэмбэлэх',
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: PlaceSort.none, child: Text('Анхны дараалал')),
              PopupMenuItem(
                  value: PlaceSort.rating,
                  child: Text('Дундаж үнэлгээгээр')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Газрын зураг',
            onPressed: () => context.push('/places-map'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Газар нэмэх',
        onPressed: _add,
        child: const Icon(Icons.add_location_alt_outlined),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Бүгд'),
                  selected: _season == null,
                  onSelected: (_) => setState(() => _season = null),
                ),
                for (final s in seasons)
                  ChoiceChip(
                    label: Text(s),
                    selected: _season == s,
                    onSelected: (_) =>
                        setState(() => _season = _season == s ? null : s),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<Map<String, int>>(
              valueListenable: userRatings,
              builder: (context, ratings, _) {
                final list = _visible(ratings);
                if (list.isEmpty) {
                  return const Center(child: Text('Газар олдсонгүй'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) => PlaceCard(
                    place: list[i],
                    onTap: () => context.push('/place/${list[i].id}'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
