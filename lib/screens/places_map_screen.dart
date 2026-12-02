// lib/screens/places_map_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../config.dart';
import '../data/places.dart';

/// Даалгавар 2: бүх газрыг marker-ээр харуулна; marker дарахад дэлгэрэнгүй нээнэ.
class PlacesMapScreen extends StatelessWidget {
  const PlacesMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final withLocation = places.where((p) => p.hasLocation).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Газрын зураг')),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(46.8625, 103.8467),
          initialZoom: 4.6,
          minZoom: 3,
          maxZoom: 18,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: appPackageName,
            maxNativeZoom: 19,
          ),
          MarkerLayer(
            markers: [
              for (final p in withLocation)
                Marker(
                  point: LatLng(p.latitude!, p.longitude!),
                  width: 120,
                  height: 64,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    onTap: () => context.push('/place/${p.id}'),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_pin,
                            size: 40,
                            color: scheme.error,
                            semanticLabel: p.name),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: scheme.surface.withAlpha(220),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SimpleAttributionWidget(
            source: Text('© OpenStreetMap contributors'),
          ),
        ],
      ),
    );
  }
}
