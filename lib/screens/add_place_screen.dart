// lib/screens/add_place_screen.dart
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import '../data/places.dart';
import '../models/picked_location.dart';
import '../models/place.dart';
import '../utils/geo.dart';
import 'map_picker_screen.dart';

const _maxImages = 3;

/// Шинэ газрын форм: нэр, бүс нутаг/байршил (OpenStreetMap), зай, тайлбар,
/// тохиромжтой улирал, зураг (3 хүртэл).
class AddPlaceScreen extends StatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _region = TextEditingController();
  final _description = TextEditingController();
  final _distance = TextEditingController();
  final _picker = ImagePicker();

  String _season = 'Зун';
  PickedLocation? _location;
  final List<Uint8List> _images = []; // Даалгавар 2: 3 хүртэлх зураг
  bool _distanceAuto = false;
  bool _pickingImage = false;

  @override
  void dispose() {
    _name.dispose();
    _region.dispose();
    _description.dispose();
    _distance.dispose();
    super.dispose();
  }

  String? _required(String? v, String field, {int min = 2}) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return '$field оруулна уу';
    if (t.length < min) return 'Хамгийн багадаа $min тэмдэгт';
    return null;
  }

  String? _validateDistance(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return null;
    final n = int.tryParse(t);
    if (n == null || n <= 0) return 'Эерэг бүхэл тоо оруулна уу';
    if (n > 5000) return 'Монгол дотор 5000 км-ээс бага байна';
    return null;
  }

  // ---------------- Газрын зураг ----------------
  Future<void> _pickOnMap() async {
    final picked = await context.push<PickedLocation>(
      '/map',
      extra: MapPickerArgs(initial: _location),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _location = picked;
      final region = picked.region ?? picked.address;
      if (region != null && region.isNotEmpty) _region.text = region;
      if (_name.text.trim().isEmpty && picked.name != null) {
        _name.text = picked.name!;
      }
      if (_distance.text.trim().isEmpty || _distanceAuto) {
        _distance.text =
            '${distanceFromUbKm(picked.latitude, picked.longitude)}';
        _distanceAuto = true;
      }
    });
  }

  void _clearLocation() => setState(() {
        _location = null;
        if (_distanceAuto) _distance.clear();
        _distanceAuto = false;
      });

  // ---------------- Зураг ----------------
  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Галерейгаас pickMultiImage()-ээр олон зураг сонгоно (нийт 3 хүртэл).
  Future<void> _pickGallery() async {
    if (_pickingImage) return;
    final room = _maxImages - _images.length;
    if (room <= 0) {
      _snack('Хамгийн ихдээ $_maxImages зураг оруулна');
      return;
    }
    setState(() => _pickingImage = true);
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (files.isEmpty) return;
      final bytes = <Uint8List>[];
      for (final f in files.take(room)) {
        bytes.add(await f.readAsBytes());
      }
      if (!mounted) return;
      setState(() => _images.addAll(bytes));
      if (files.length > room) {
        _snack('Зөвхөн $room зураг нэмэгдлээ (дээд хязгаар $_maxImages)');
      }
    } catch (e) {
      if (mounted) _snack('Зураг сонгоход алдаа гарлаа: $e');
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _pickCamera() async {
    if (_pickingImage) return;
    if (_images.length >= _maxImages) {
      _snack('Хамгийн ихдээ $_maxImages зураг оруулна');
      return;
    }
    setState(() => _pickingImage = true);
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _images.add(bytes));
    } catch (e) {
      if (mounted) _snack('Зураг сонгоход алдаа гарлаа: $e');
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  // ---------------- Хадгалах ----------------
  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final place = Place(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      region: _region.text.trim(),
      image: 'assets/images/placeholder.jpg',
      imageBytes: _images.isEmpty ? null : _images.first,
      imagesBytes: List.unmodifiable(_images),
      description: _description.text.trim(),
      rating: 0,
      distanceKm: int.tryParse(_distance.text.trim()) ?? 0,
      bestSeason: _season,
      latitude: _location?.latitude,
      longitude: _location?.longitude,
    );
    context.pop(place);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Газар нэмэх'),
        actions: [TextButton(onPressed: _save, child: const Text('Хадгалах'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _ImagesField(
              images: _images,
              busy: _pickingImage,
              onGallery: _pickGallery,
              onCamera: cameraSupported ? _pickCamera : null,
              onRemove: (i) => setState(() => _images.removeAt(i)),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Нэр',
                prefixIcon: Icon(Icons.place_outlined),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: (v) => _required(v, 'Нэр'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _region,
              decoration: InputDecoration(
                labelText: 'Бүс нутаг / байршил',
                hintText: 'Жишээ нь: Архангай аймаг',
                prefixIcon: const Icon(Icons.map_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.travel_explore),
                  tooltip: 'Газрын зургаас сонгох',
                  onPressed: _pickOnMap,
                ),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: (v) => _required(v, 'Бүс нутаг'),
            ),
            const SizedBox(height: 8),
            _LocationSummary(
              location: _location,
              onPick: _pickOnMap,
              onClear: _clearLocation,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _distance,
              decoration: InputDecoration(
                labelText: 'Улаанбаатараас зай (заавал биш)',
                suffixText: 'км',
                prefixIcon: const Icon(Icons.route),
                helperText: _distanceAuto
                    ? 'Газрын зургаас шулуун зайг тооцоолсон — засаж болно'
                    : null,
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_distanceAuto) setState(() => _distanceAuto = false);
              },
              validator: _validateDistance,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Тайлбар',
                alignLabelWithHint: true,
              ),
              minLines: 3,
              maxLines: 6,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => _required(v, 'Тайлбар', min: 10),
            ),
            const SizedBox(height: 12),
            Text('Тохиромжтой улирал', style: text.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in seasons)
                  ChoiceChip(
                    label: Text(s),
                    selected: s == _season,
                    onSelected: (_) => setState(() => _season = s),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Хадгалах'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3 хүртэл зураг сонгох, урьдчилан харах, хасах хэсэг.
class _ImagesField extends StatelessWidget {
  const _ImagesField({
    required this.images,
    required this.busy,
    required this.onGallery,
    required this.onCamera,
    required this.onRemove,
  });

  final List<Uint8List> images;
  final bool busy;
  final VoidCallback onGallery;
  final VoidCallback? onCamera;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final full = images.length >= _maxImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Зураг (${images.length}/$_maxImages)', style: text.titleSmall),
        const SizedBox(height: 8),
        if (images.isEmpty)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Material(
                color: scheme.surfaceContainerHighest,
                child: InkWell(
                  onTap: busy ? null : onGallery,
                  child: Center(
                    child: busy
                        ? const CircularProgressIndicator(
                            semanticsLabel: 'Зураг ачаалж байна',
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  size: 48, color: scheme.primary),
                              const SizedBox(height: 8),
                              Text('Зураг оруулах (заавал биш, 3 хүртэл)',
                                  style: text.bodyMedium),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => AspectRatio(
                aspectRatio: 4 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(images[i],
                          fit: BoxFit.cover,
                          semanticLabel: '${i + 1}-р зураг'),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: IconButton.filledTonal(
                          icon: const Icon(Icons.close),
                          tooltip: 'Зураг хасах',
                          onPressed: () => onRemove(i),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: busy || full ? null : onGallery,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Галерейгаас'),
            ),
            if (onCamera != null)
              OutlinedButton.icon(
                onPressed: busy || full ? null : onCamera,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Камераар'),
              ),
          ],
        ),
      ],
    );
  }
}

class _LocationSummary extends StatelessWidget {
  const _LocationSummary({
    required this.location,
    required this.onPick,
    required this.onClear,
  });

  final PickedLocation? location;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final loc = location;
    if (loc == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.add_location_alt_outlined),
          label: const Text('Газрын зураг дээр байршил тэмдэглэх'),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(Icons.push_pin,
            color: Theme.of(context).colorScheme.primary),
        title: Text(loc.address ?? loc.name ?? 'Тэмдэглэсэн цэг'),
        subtitle: Text(loc.coordinates),
        onTap: onPick,
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Байршил арилгах',
          onPressed: onClear,
        ),
      ),
    );
  }
}
