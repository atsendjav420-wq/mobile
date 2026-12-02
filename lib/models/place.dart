// lib/models/place.dart
import 'dart:typed_data';
import 'package:flutter/widgets.dart';

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.region,
    required this.image,
    required this.description,
    required this.rating,
    this.ratingCount = 0,
    required this.distanceKm,
    required this.bestSeason,
    this.latitude,
    this.longitude,
    this.imageBytes,
    this.imagesBytes = const [],
  });

  final String id;
  final String name;
  final String region;
  final String image; // 'assets/images/...'
  final String description;
  final double rating; // анхны дундаж үнэлгээ 0–5; 0 = үнэлгээгүй
  final int ratingCount; // анхны үнэлгээний тоо
  final int distanceKm; // Улаанбаатараас (ойролцоо); 0 = тодорхойгүй
  final String bestSeason; // 'Хавар' | 'Зун' | 'Намар' | 'Өвөл'
  final double? latitude; // өргөрөг (газрын зургаас сонгосон)
  final double? longitude; // уртраг
  final Uint8List? imageBytes; // хэрэглэгчийн оруулсан гол зураг
  final List<Uint8List> imagesBytes; // Даалгавар 2: 3 хүртэлх зураг

  bool get hasLocation => latitude != null && longitude != null;

  /// Хэрэглэгч зураг оруулсан бол түүнийг, үгүй бол asset зургийг буцаана.
  ImageProvider get imageProvider =>
      imageBytes != null ? MemoryImage(imageBytes!) : AssetImage(image);

  /// Дэлгэрэнгүй дэлгэцийн PageView-д харуулах бүх зураг.
  List<ImageProvider> get gallery {
    if (imagesBytes.isNotEmpty) {
      return [for (final b in imagesBytes) MemoryImage(b)];
    }
    return [imageProvider];
  }
}
