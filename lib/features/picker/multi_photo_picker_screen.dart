import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../state/collage_state.dart';
import '../collage/collage_studio_screen.dart';

class _PickerItem {
  final String id;
  final String? filePath;
  final Color color;
  final String label;
  final String album;

  const _PickerItem({
    required this.id,
    this.filePath,
    required this.color,
    required this.label,
    required this.album,
  });
}

class MultiPhotoPickerScreen extends StatefulWidget {
  const MultiPhotoPickerScreen({super.key});

  @override
  State<MultiPhotoPickerScreen> createState() => _MultiPhotoPickerScreenState();
}

class _MultiPhotoPickerScreenState extends State<MultiPhotoPickerScreen> {
  static const _albums = ['All Photos', 'Camera', 'WhatsApp', 'Screenshots'];
  String _selectedAlbum = 'All Photos';
  final List<_PickerItem> _galleryItems = [];
  final List<_PickerItem> _selected = [];

  static const _palette = [
    Color(0xFF38BDF8),
    Color(0xFF818CF8),
    Color(0xFFF472B6),
    Color(0xFFFB923C),
    Color(0xFF34D399),
    Color(0xFFA78BFA),
    Color(0xFFFBBF24),
    Color(0xFF60A5FA),
    Color(0xFFEC4899),
    Color(0xFF2DD4BF),
  ];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 60; i++) {
      final album = _albums[1 + (i % 3)];
      _galleryItems.add(_PickerItem(
        id: 'sample_$i',
        color: _palette[i % _palette.length],
        label: 'IMG_${1001 + i}',
        album: album,
      ));
    }
  }

  List<_PickerItem> get _filteredItems {
    if (_selectedAlbum == 'All Photos') return _galleryItems;
    return _galleryItems.where((e) => e.album == _selectedAlbum).toList();
  }

  void _toggleItem(_PickerItem item) {
    final idx = _selected.indexWhere((s) => s.id == item.id);
    if (idx != -1) {
      setState(() => _selected.removeAt(idx));
    } else {
      if (_selected.length >= AppConstants.maxCollagePhotos) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Maximum 50 photos can be combined in one collage.'),
          ),
        );
        return;
      }
      setState(() => _selected.add(item));
    }
  }

  Future<void> _pickFromDeviceGallery() async {
    try {
      final picker = ImagePicker();
      final files = await picker.pickMultiImage(
        limit: AppConstants.maxCollagePhotos,
        imageQuality: 85,
      );
      if (files.isEmpty || !mounted) return;
      setState(() {
        for (final f in files) {
          if (_selected.length >= AppConstants.maxCollagePhotos) break;
          final item = _PickerItem(
            id: 'device_${f.path}',
            filePath: f.path,
            color: AppColors.electricBlue,
            label: f.name,
            album: 'Camera',
          );
          _galleryItems.insert(0, item);
          _selected.add(item);
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Opened sample gallery (device picker unavailable here).'),
        ),
      );
    }
  }

  void _proceedToStudio() {
    if (_selected.isEmpty) return;
    final paths = _selected.map((e) => e.filePath).toList();
    context.read<CollageState>().loadWithSamplePhotos(
          _selected.length,
          filePaths: paths.every((p) => p == null) ? null : paths,
        );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CollageStudioScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedAlbum,
            items: _albums
                .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedAlbum = val);
            },
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: _pickFromDeviceGallery,
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: const Text('Device'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_selected.length}/${AppConstants.maxCollagePhotos}',
                  style: const TextStyle(
                    color: AppColors.electricBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final selectedIdx =
                    _selected.indexWhere((s) => s.id == item.id);
                final isSelected = selectedIdx != -1;

                return GestureDetector(
                  onTap: () => _toggleItem(item),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: item.filePath != null &&
                                File(item.filePath!).existsSync()
                            ? Image.file(
                                File(item.filePath!),
                                fit: BoxFit.cover,
                                cacheWidth: 320,
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      item.color,
                                      item.color.withValues(alpha: 0.65),
                                    ],
                                  ),
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.photo_rounded,
                                          color: Colors.white70, size: 28),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                      if (isSelected)
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.electricBlue,
                              width: 3,
                            ),
                            color: AppColors.electricBlue.withValues(alpha: 0.18),
                          ),
                        ),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: isSelected
                              ? AppColors.electricBlue
                              : Colors.black45,
                          child: isSelected
                              ? Text(
                                  '${selectedIdx + 1}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                )
                              : const Icon(
                                  Icons.circle_outlined,
                                  color: Colors.white,
                                  size: 16,
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Bottom Selected-Photos Tray
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            decoration: BoxDecoration(
              color: theme.cardTheme.color ?? theme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: theme.brightness == Brightness.dark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        _selected.isEmpty
                            ? 'Select 1 to 50 photos to start'
                            : 'Selected ${_selected.length} photos (drag to reorder)',
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                      const Spacer(),
                      if (_selected.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(() => _selected.clear()),
                          child: const Text('Clear'),
                        ),
                    ],
                  ),
                  if (_selected.isNotEmpty) ...[
                    SizedBox(
                      height: 64,
                      child: ReorderableListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selected.length,
                        onReorder: (oldIndex, newIndex) {
                          setState(() {
                            if (newIndex > oldIndex) newIndex--;
                            final item = _selected.removeAt(oldIndex);
                            _selected.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, idx) {
                          final item = _selected[idx];
                          return Padding(
                            key: ValueKey(item.id),
                            padding: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    color: item.color,
                                    child: Center(
                                      child: Text(
                                        '${idx + 1}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: () =>
                                        setState(() => _selected.removeAt(idx)),
                                    child: const CircleAvatar(
                                      radius: 9,
                                      backgroundColor: Colors.black87,
                                      child: Icon(Icons.close,
                                          color: Colors.white, size: 11),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _selected.isEmpty ? null : _proceedToStudio,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.coralRed,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _selected.isEmpty
                            ? 'Select Photos'
                            : 'Next → (${_selected.length} Photos)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
