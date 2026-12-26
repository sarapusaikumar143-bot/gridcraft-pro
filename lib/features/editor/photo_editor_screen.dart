import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/export_service.dart';
import '../../state/app_state.dart';
import '../export/export_share_screen.dart';

class PhotoEditorScreen extends StatefulWidget {
  final String? initialFilePath;

  const PhotoEditorScreen({super.key, this.initialFilePath});

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  String? _photoPath;
  int _activeTab = 0; // 0: Crop, 1: Filters, 2: Neon, 3: Text, 4: Adjust
  double _brightness = 0.0;
  double _saturation = 1.0;
  double _rotation = 0.0;
  bool _flipH = false;
  String _selectedFilter = 'Original';
  String _neonEffect = 'None';
  String _captionText = '';
  final Color _neonColor = AppColors.cyanAccent;

  static const _filters = [
    ('Original', Color(0x00000000)),
    ('Vivid', Color(0x22F59E0B)),
    ('Nordic', Color(0x2238BDF8)),
    ('Cyber', Color(0x22EC4899)),
    ('B&W Film', Color(0x66111827)),
    ('Warm Sunset', Color(0x22EF4444)),
    ('Emerald', Color(0x2210B981)),
  ];

  static const _neonEffects = [
    'None',
    'Neon Outline',
    'Drip Glow',
    'Spiral Wings',
    'Insta Bokeh Blur',
  ];

  @override
  void initState() {
    super.initState();
    _photoPath = widget.initialFilePath;
  }

  Future<void> _pickGalleryPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );
      if (picked != null && mounted) {
        setState(() => _photoPath = picked.path);
      }
    } catch (_) {}
  }

  Future<void> _importCustomFont() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['ttf', 'otf'],
      );
      if (result.isNotEmpty && mounted) {
        final name = result.first.name;
        context.read<AppState>().addImportedFont(name);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported custom font: $name')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      context.read<AppState>().addImportedFont('CustomDisplay.ttf');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Added sample custom font: CustomDisplay.ttf')),
      );
    }
  }

  Future<void> _exportEditedPhoto() async {
    final pngBytes = await ExportService.captureBoundary(_canvasKey);
    if (!mounted) return;
    context.read<AppState>().incrementEditedPhotos();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExportShareScreen(
          title: 'Edited Photo PRO',
          photoCount: 1,
          capturedPngBytes: pngBytes,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filterColor = _filters
        .firstWhere((f) => f.$1 == _selectedFilter, orElse: () => _filters.first)
        .$2;
    final hasFile = _photoPath != null && File(_photoPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Editor PRO'),
        actions: [
          IconButton(
            tooltip: 'Pick Photo from Gallery',
            onPressed: _pickGalleryPhoto,
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
          FilledButton.icon(
            onPressed: _exportEditedPhoto,
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Export',
                style: TextStyle(fontWeight: FontWeight.w800)),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.warmAmber,
              foregroundColor: Colors.black,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          // Live Preview Canvas
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: RepaintBoundary(
                    key: _canvasKey,
                    child: Transform.rotate(
                      angle: _rotation,
                      child: Transform.scale(
                        scaleX: _flipH ? -1 : 1,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: hasFile
                                ? null
                                : const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF0EA5E9),
                                      Color(0xFF6366F1),
                                      Color(0xFFEC4899),
                                    ],
                                  ),
                            boxShadow: [
                              if (_neonEffect != 'None')
                                BoxShadow(
                                  color: _neonColor.withValues(alpha: 0.65),
                                  blurRadius: 28,
                                  spreadRadius: 4,
                                ),
                            ],
                            border: _neonEffect == 'Neon Outline'
                                ? Border.all(color: _neonColor, width: 4)
                                : null,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                    filterColor.withValues(
                                      alpha:
                                          (_saturation * 0.35).clamp(0.0, 0.7),
                                    ),
                                    BlendMode.srcATop,
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      if (hasFile)
                                        Image.file(
                                          File(_photoPath!),
                                          fit: BoxFit.cover,
                                        )
                                      else
                                        GestureDetector(
                                          onTap: _pickGalleryPhoto,
                                          child: const Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons
                                                    .add_photo_alternate_rounded,
                                                size: 84,
                                                color: Colors.white70,
                                              ),
                                              SizedBox(height: 8),
                                              Text(
                                                'Tap to Pick Gallery Photo',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      if (_brightness != 0)
                                        Container(
                                          color: _brightness > 0
                                              ? Colors.white.withValues(
                                                  alpha: (_brightness * 0.35)
                                                      .clamp(0.0, 0.5),
                                                )
                                              : Colors.black.withValues(
                                                  alpha: (-_brightness * 0.45)
                                                      .clamp(0.0, 0.6),
                                                ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_neonEffect == 'Spiral Wings')
                                Center(
                                  child: Icon(
                                    Icons.all_inclusive_rounded,
                                    size: 180,
                                    color: _neonColor.withValues(alpha: 0.5),
                                  ),
                                ),
                              if (_neonEffect == 'Drip Glow')
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.vertical(
                                          bottom: Radius.circular(22)),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.transparent,
                                          _neonColor.withValues(alpha: 0.65),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              if (_neonEffect == 'Insta Bokeh Blur')
                                IgnorePointer(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color:
                                            Colors.white.withValues(alpha: 0.35),
                                        width: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              if (_captionText.isNotEmpty)
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _captionText,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Editor Dock
          Container(
            padding: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 118, child: _buildTabBody()),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _EditorTabBtn(
                          icon: Icons.crop_rotate_rounded,
                          label: 'Crop',
                          active: _activeTab == 0,
                          onTap: () => setState(() => _activeTab = 0),
                        ),
                        _EditorTabBtn(
                          icon: Icons.auto_awesome_rounded,
                          label: 'Filters',
                          active: _activeTab == 1,
                          onTap: () => setState(() => _activeTab = 1),
                        ),
                        _EditorTabBtn(
                          icon: Icons.bolt_rounded,
                          label: 'Neon',
                          active: _activeTab == 2,
                          onTap: () => setState(() => _activeTab = 2),
                        ),
                        _EditorTabBtn(
                          icon: Icons.font_download_rounded,
                          label: 'Text/Fonts',
                          active: _activeTab == 3,
                          onTap: () => setState(() => _activeTab = 3),
                        ),
                        _EditorTabBtn(
                          icon: Icons.tune_rounded,
                          label: 'Adjust',
                          active: _activeTab == 4,
                          onTap: () => setState(() => _activeTab = 4),
                        ),
                      ],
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

  Widget _buildTabBody() {
    switch (_activeTab) {
      case 0:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ActionChip(
              avatar: const Icon(Icons.rotate_right_rounded, size: 18),
              label: const Text('Rotate 90°'),
              onPressed: () => setState(() => _rotation += 1.5708),
            ),
            ActionChip(
              avatar: const Icon(Icons.flip_rounded, size: 18),
              label: const Text('Flip H'),
              onPressed: () => setState(() => _flipH = !_flipH),
            ),
            ActionChip(
              avatar: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reset'),
              onPressed: () => setState(() {
                _rotation = 0;
                _flipH = false;
              }),
            ),
          ],
        );

      case 1:
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
          itemCount: _filters.length,
          itemBuilder: (context, idx) {
            final (name, color) = _filters[idx];
            final active = _selectedFilter == name;
            return GestureDetector(
              onTap: () => setState(() => _selectedFilter = name),
              child: Container(
                width: 72,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: color == const Color(0x00000000)
                      ? AppColors.electricBlue.withValues(alpha: 0.14)
                      : color.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color:
                        active ? AppColors.electricBlue : AppColors.lightBorder,
                    width: active ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            );
          },
        );

      case 2:
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          children: _neonEffects.map((eff) {
            final active = _neonEffect == eff;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(eff),
                selected: active,
                onSelected: (_) => setState(() => _neonEffect = eff),
              ),
            );
          }).toList(),
        );

      case 3:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Add text overlay...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _captionText = v),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: _importCustomFont,
                icon: const Icon(Icons.upload_file_rounded, size: 18),
                label: const Text('.ttf/.otf'),
              ),
            ],
          ),
        );

      default:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                children: [
                  const SizedBox(width: 72, child: Text('Brightness')),
                  Expanded(
                    child: Slider(
                      value: _brightness,
                      min: -1,
                      max: 1,
                      onChanged: (v) => setState(() => _brightness = v),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const SizedBox(width: 72, child: Text('Saturation')),
                  Expanded(
                    child: Slider(
                      value: _saturation,
                      min: 0,
                      max: 2,
                      onChanged: (v) => setState(() => _saturation = v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
    }
  }
}

class _EditorTabBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _EditorTabBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? AppColors.warmAmber : null, size: 22),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppColors.warmAmber : null,
            ),
          ),
        ],
      ),
    );
  }
}
