// lib/screens/detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/picked_location.dart';
import '../models/place.dart';
import '../state/ratings.dart';
import '../utils/geo.dart';
import '../widgets/favorite_button.dart';
import '../widgets/place_card.dart' show imageFallback;
import '../widgets/rating_input.dart';
import '../widgets/star_rating.dart';
import 'map_picker_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.place});
  final Place place;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(place.name),
          actions: [FavoriteButton(placeId: place.id)],
        ),
        body: PlaceDetailView(place: place),
      );
}

class PlaceDetailView extends StatelessWidget {
  const PlaceDetailView({super.key, required this.place});
  final Place place;

  void _rate(BuildContext context, int stars) {
    ratePlace(place.id, stars);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('«${place.name}»-д $stars од өглөө'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openMap(BuildContext context) {
    context.push(
      '/map',
      extra: MapPickerArgs(
        readOnly: true,
        title: place.name,
        initial: PickedLocation(
          latitude: place.latitude!,
          longitude: place.longitude!,
          name: place.name,
          address: place.region,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return ListView(
      children: [
        _Gallery(place: place),
        ValueListenableBuilder<Map<String, int>>(
          valueListenable: userRatings,
          builder: (context, ratings, _) {
            final summary = ratingOf(place, ratings);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: summary.hasRating
                      ? Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            StarRating(rating: summary.average),
                            Text(summary.label, style: text.titleMedium),
                            Text('(${summary.count} үнэлгээ)',
                                style: text.bodySmall),
                          ],
                        )
                      : Text(
                          'Шинэ газар — үнэлгээ хараахан алга',
                          style: text.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                ),
                _RateCard(
                  mine: summary.mine,
                  onRate: (stars) => _rate(context, stars),
                ),
              ],
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Stat(Icons.place, place.region)),
              Expanded(
                child: _Stat(
                  Icons.route,
                  place.distanceKm > 0 ? '${place.distanceKm} км' : '—',
                ),
              ),
              Expanded(child: _Stat(Icons.wb_sunny, place.bestSeason)),
            ],
          ),
        ),
        if (place.hasLocation)
          ListTile(
            leading: const Icon(Icons.my_location),
            title: const Text('Байршил'),
            subtitle:
                Text(formatCoordinates(place.latitude!, place.longitude!)),
            trailing: const Icon(Icons.map_outlined),
            onTap: () => _openMap(context),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Text(place.description, style: text.bodyLarge),
        ),
      ],
    );
  }
}

/// Даалгавар 2: олон зургийг PageView-ээр гүйлгэж харуулна.
class _Gallery extends StatefulWidget {
  const _Gallery({required this.place});
  final Place place;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final images = widget.place.gallery;

    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => Image(
              image: images[i],
              fit: BoxFit.cover,
              width: double.infinity,
              semanticLabel: '${widget.place.name} — зураг ${i + 1}',
              errorBuilder: imageFallback,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black54],
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        widget.place.name,
                        style:
                            text.headlineSmall?.copyWith(color: Colors.white),
                      ),
                    ),
                    if (images.length > 1)
                      Row(
                        children: [
                          for (var i = 0; i < images.length; i++)
                            Container(
                              margin: const EdgeInsets.only(left: 4),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == _page
                                    ? Colors.white
                                    : Colors.white54,
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RateCard extends StatelessWidget {
  const _RateCard({required this.mine, required this.onRate});
  final int? mine;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(
              mine == null ? 'Энэ газрыг үнэлэх' : 'Таны үнэлгээ: $mine/5',
              style: text.titleSmall,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: RatingInput(value: mine ?? 0, onChanged: onRate),
            ),
            if (mine == null)
              Text('Од дээр дарж үнэлгээ өгнө үү', style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center),
        ],
      );
}
