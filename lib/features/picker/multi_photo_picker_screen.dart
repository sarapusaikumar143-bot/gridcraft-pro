import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../state/collage_state.dart';
import '../collage/collage_studio_screen.dart';

class _PickerItem {
  final String id;
  final AssetEntity? asset;
  final String? filePath;
  final Color color;
  final String label;

  const _PickerItem({
    required this.id,
    this.asset,
    this.filePath,
    required this.color,
    required this.label,
  });
}

class MultiPhotoPickerScreen extends StatefulWidget {
  const MultiPhotoPickerScreen({super.key});

  @override
  State<MultiPhotoPickerScreen> createState() => _MultiPhotoPickerScreenState();
}

class _MultiPhotoPickerScreenState extends State<MultiPhotoPickerScreen> {
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _selectedAlbum;
  List<_PickerItem> _items = [];
  final List<_PickerItem> _selected = [];
  final Map<String, Uint8List> _thumbCache = {};
  bool _loading = true;
  bool _permissionDenied = false;

  static const _palette = [
    Color(0xFF38BDF8),
    Color(0xFF818CF8),
    Color(0xFFF472B6),
    Color(0xFFFB923C),
    Color(0xFF34D399),
    Color(0xFFA78BFA),
  ];

  @override
  void initState() {
    super.initState();
    _loadDeviceGallery();
  }

  Future<void> _loadDeviceGallery() async {
    setState(() => _loading = true);
    try {
      final perm = await PhotoManager.requestPermissionExtend();
      if (!perm.isAuth && !perm.hasAccess) {
        if (!mounted) return;
        setState(() {
          _permissionDenied = true;
          _loading = false;
        });
        return;
      }

      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );

      if (!mounted) return;
      if (albums.isEmpty) {
        _loadFallbackSamples();
        return;
      }

      _albums = albums;
      _selectedAlbum = albums.first;
      await _loadAlbumAssets(albums.first);
    } catch (_) {
      _loadFallbackSamples();
    }
  }

  Future<void> _loadAlbumAssets(AssetPathEntity album) async {
    setState(() => _loading = true);
    final assets = await album.getAssetListPaged(page: 0, size: 300);
    if (!mounted) return;
    setState(() {
      _items = assets
          .map((a) => _PickerItem(
                id: a.id,
                asset: a,
                color: AppColors.electricBlue,
                label: a.title ?? 'Photo',
              ))
          .toList();
      _loading = false;
    });
  }

  void _loadFallbackSamples() {
    if (!mounted) return;
    setState(() {
      _items = List.generate(
        30,
        (i) => _PickerItem(
          id: 'sample_$i',
          color: _palette[i % _palette.length],
          label: 'Photo ${i + 1}',
        ),
      );
      _loading = false;
    });
  }

  Future<Uint8List?> _getThumb(_PickerItem item) async {
    if (item.asset == null) return null;
    if (_thumbCache.containsKey(item.id)) return _thumbCache[item.id];
    final data = await item.asset!.thumbnailDataWithSize(
      const ThumbnailSize.square(260),
      quality: 85,
    );
    if (data != null) {
      _thumbCache[item.id] = data;
    }
    return data;
  }

  void _toggleItem(_PickerItem item) {
    final idx = _selected.indexWhere((s) => s.id == item.id);
    if (idx != -1) {
      setState(() => _selected.removeAt(idx));
    } else {
      if (_selected.length >= AppConstants.maxCollagePhotos) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Maximum 200 photos can be combined in one collage.'),
          ),
        );
        return;
      }
      setState(() => _selected.add(item));
    }
  }

  Future<void> _pickViaSystemPicker() async {
    try {
      final picker = ImagePicker();
      final files = await picker.pickMultiImage(
        limit: AppConstants.maxCollagePhotos,
        imageQuality: 95,
      );
      if (files.isEmpty || !mounted) return;
      setState(() {
        for (final f in files) {
          if (_selected.length >= AppConstants.maxCollagePhotos) break;
          final item = _PickerItem(
            id: 'picked_${f.path}',
            filePath: f.path,
            color: AppColors.electricBlue,
            label: f.name,
          );
          _items.insert(0, item);
          _selected.add(item);
        }
      });
    } catch (_) {}
  }

  Future<void> _proceedToStudio() async {
    if (_selected.isEmpty) return;
    final paths = <String?>[];
    for (final item in _selected) {
      if (item.filePath != null) {
        paths.add(item.filePath);
      } else if (item.asset != null) {
        final file = await item.asset!.file;
        paths.add(file?.path);
      } else {
        paths.add(null);
      }
    }
    if (!mounted) return;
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _albums.isNotEmpty && _selectedAlbum != null
            ? DropdownButtonHideUnderline(
                child: DropdownButton<AssetPathEntity>(
                  value: _selectedAlbum,
                  items: _albums
                      .map((a) => DropdownMenuItem(
                            value: a,
                            child: Text(a.name),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedAlbum = val);
                      _loadAlbumAssets(val);
                    }
                  },
                ),
              )
            : const Text('Select Photos'),
        actions: [
          TextButton.icon(
            onPressed: _pickViaSystemPicker,
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: const Text('System'),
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
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _permissionDenied
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.photo_library_outlined,
                                  size: 56),
                              const SizedBox(height: 12),
                              const Text(
                                'Gallery access is needed to preview your photos.',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => PhotoManager.openSetting(),
                                child: const Text('Open App Settings'),
                              ),
                              TextButton(
                                onPressed: _pickViaSystemPicker,
                                child: const Text('Use System Photo Picker'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(6),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final selectedIdx =
                              _selected.indexWhere((s) => s.id == item.id);
                          final isSelected = selectedIdx != -1;

                          return GestureDetector(
                            onTap: () => _toggleItem(item),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: _buildItemThumbnail(item),
                                ),
                                if (isSelected)
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.electricBlue,
                                        width: 3,
                                      ),
                                      color: AppColors.electricBlue
                                          .withValues(alpha: 0.2),
                                    ),
                                  ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: isSelected
                                        ? AppColors.electricBlue
                                        : Colors.black54,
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
                            ? 'Select 1 to 200 photos to start'
                            : 'Selected ${_selected.length} photos (drag to reorder)',
                        style:
                            theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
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
                                  child: SizedBox(
                                    width: 56,
                                    height: 56,
                                    child: _buildItemThumbnail(item),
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
                            ? 'Select Photos (Up to 200)'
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

  Widget _buildItemThumbnail(_PickerItem item) {
    if (item.filePath != null && File(item.filePath!).existsSync()) {
      return Image.file(
        File(item.filePath!),
        fit: BoxFit.cover,
        cacheWidth: 280,
      );
    }
    if (item.asset != null) {
      final cached = _thumbCache[item.id];
      if (cached != null) {
        return Image.memory(cached, fit: BoxFit.cover);
      }
      return FutureBuilder<Uint8List?>(
        future: _getThumb(item),
        builder: (context, snap) {
          if (snap.hasData && snap.data != null) {
            return Image.memory(snap.data!, fit: BoxFit.cover);
          }
          return Container(
            color: AppColors.darkSurfaceVariant,
            child: const Center(
              child: Icon(Icons.image_outlined, color: Colors.white38),
            ),
          );
        },
      );
    }
    return Container(
      color: item.color,
      child: Center(
        child: Text(
          item.label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
