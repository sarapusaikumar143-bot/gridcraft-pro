import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  double _aspectRatio = 4 / 5;
  double _brightness = 0.0; // -0.5 .. 0.5
  double _contrast = 1.0; // 0.5 .. 1.8
  double _saturation = 1.0; // 0.0 .. 2.0
  double _warmth = 0.0; // -0.4 .. 0.4
  double _vignette = 0.0; // 0.0 .. 0.8
  double _rotation = 0.0;
  bool _flipH = false;
  bool _flipV = false;

  String _selectedFilter = 'Original';
  String _neonEffect = 'None';
  Color _neonColor = AppColors.cyanAccent;

  String _captionText = '';
  Color _captionColor = Colors.white;
  double _captionSize = 22;
  String? _activeFontFamily;

  static const _cropRatios = [
    ('4:5', 4 / 5),
    ('1:1', 1.0),
    ('16:9', 16 / 9),
    ('9:16', 9 / 16),
    ('3:4', 3 / 4),
  ];

  static const _filters = [
    ('Original', Color(0x00000000), 1.0, 1.0),
    ('AI Vivid', Color(0x22F59E0B), 1.12, 1.25),
    ('Nordic', Color(0x2238BDF8), 1.05, 0.92),
    ('Cyber', Color(0x28EC4899), 1.18, 1.3),
    ('B&W Noir', Color(0x88111827), 1.25, 0.0),
    ('Warm Sunset', Color(0x28EF4444), 1.08, 1.15),
    ('Emerald', Color(0x2210B981), 1.06, 1.12),
    ('Cinema', Color(0x240F172A), 1.15, 0.88),
    ('Golden Hour', Color(0x26FBBF24), 1.06, 1.2),
    ('HDR Pro', Color(0x182563EB), 1.24, 1.28),
  ];

  static const _neonEffects = [
    'None',
    'Neon Outline',
    'Drip Glow',
    'Spiral Wings',
    'Insta Bokeh Blur',
  ];

  static const _neonColors = [
    AppColors.cyanAccent,
    AppColors.proPink,
    AppColors.electricBlue,
    AppColors.warmAmber,
    AppColors.emerald,
    Colors.white,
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

  void _applyAiAutoEnhance() {
    setState(() {
      _brightness = 0.06;
      _contrast = 1.16;
      _saturation = 1.22;
      _warmth = 0.05;
      _vignette = 0.18;
      _selectedFilter = 'AI Vivid';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI Auto-Enhance applied!')),
    );
  }

  Future<void> _importCustomFont() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['ttf', 'otf'],
      );
      if (result.isNotEmpty && mounted) {
        final file = result.first;
        final fontName = file.name.replaceAll(RegExp(r'\.(ttf|otf)$', caseSensitive: false), '');
        if (file.path != null && File(file.path!).existsSync()) {
          final bytes = await File(file.path!).readAsBytes();
          final loader = FontLoader(fontName);
          loader.addFont(Future.value(ByteData.sublistView(bytes)));
          await loader.load();
          if (!mounted) return;
          setState(() => _activeFontFamily = fontName);
        }
        context.read<AppState>().addImportedFont(file.name);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Loaded custom font: ${file.name}')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      context.read<AppState>().addImportedFont('CustomDisplay.ttf');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added sample custom font: CustomDisplay.ttf')),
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

  List<double> _buildColorMatrix() {
    final b = _brightness * 255.0;
    final c = _contrast;
    final t = (1.0 - c) * 128.0;
    final s = _saturation;
    final sr = (1 - s) * 0.2126;
    final sg = (1 - s) * 0.7152;
    final sb = (1 - s) * 0.0722;
    final warmR = _warmth * 35.0;
    final warmB = -_warmth * 35.0;

    return [
      c * (sr + s), c * sg, c * sb, 0, t + b + warmR,
      c * sr, c * (sg + s), c * sb, 0, t + b,
      c * sr, c * sg, c * (sb + s), 0, t + b + warmB,
      0, 0, 0, 1, 0,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final filterTuple = _filters.firstWhere(
      (f) => f.$1 == _selectedFilter,
      orElse: () => _filters.first,
    );
    final filterColor = filterTuple.$2;
    final hasFile = _photoPath != null && File(_photoPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Editor PRO'),
        actions: [
          IconButton(
            tooltip: 'AI Auto-Enhance',
            onPressed: _applyAiAutoEnhance,
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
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
                padding: const EdgeInsets.all(18),
                child: AspectRatio(
                  aspectRatio: _aspectRatio,
                  child: RepaintBoundary(
                    key: _canvasKey,
                    child: Transform.rotate(
                      angle: _rotation,
                      child: Transform.scale(
                        scaleX: _flipH ? -1 : 1,
                        scaleY: _flipV ? -1 : 1,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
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
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColorFiltered(
                                  colorFilter:
                                      ColorFilter.matrix(_buildColorMatrix()),
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                      filterColor,
                                      BlendMode.srcATop,
                                    ),
                                    child: hasFile
                                        ? Image.file(
                                            File(_photoPath!),
                                            fit: BoxFit.cover,
                                          )
                                        : GestureDetector(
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
                                  ),
                                ),
                                if (_vignette > 0)
                                  IgnorePointer(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: RadialGradient(
                                          radius: 1.0,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black
                                                .withValues(alpha: _vignette),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                if (_neonEffect == 'Spiral Wings')
                                  Center(
                                    child: Icon(
                                      Icons.all_inclusive_rounded,
                                      size: 180,
                                      color: _neonColor.withValues(alpha: 0.55),
                                    ),
                                  ),
                                if (_neonEffect == 'Drip Glow')
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      height: 48,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            _neonColor.withValues(alpha: 0.68),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                if (_neonEffect == 'Insta Bokeh Blur')
                                  IgnorePointer(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.38),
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
                                        color: Colors.black45,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        _captionText,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _captionColor,
                                          fontSize: _captionSize,
                                          fontFamily: _activeFontFamily,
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
          ),

          // Editor Dock
          Container(
            padding: const EdgeInsets.only(bottom: 10),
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
                  SizedBox(height: 126, child: _buildTabBody()),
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
      case 0: // Crop & Transform
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: _cropRatios.map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(r.$1),
                      selected: (_aspectRatio - r.$2).abs() < 0.01,
                      onSelected: (_) => setState(() => _aspectRatio = r.$2),
                    ),
                  );
                }).toList(),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.rotate_right_rounded, size: 18),
                    label: const Text('Rotate 90°'),
                    onPressed: () => setState(() => _rotation += 1.5708),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.flip_rounded, size: 18),
                    label: const Text('Flip H'),
                    onPressed: () => setState(() => _flipH = !_flipH),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.flip_camera_android_rounded, size: 18),
                    label: const Text('Flip V'),
                    onPressed: () => setState(() => _flipV = !_flipV),
                  ),
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Reset'),
                    onPressed: () => setState(() {
                      _rotation = 0;
                      _flipH = false;
                      _flipV = false;
                      _aspectRatio = 4 / 5;
                    }),
                  ),
                ],
              ),
            ),
          ],
        );

      case 1: // Filters
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
          itemCount: _filters.length,
          itemBuilder: (context, idx) {
            final (name, color, cVal, sVal) = _filters[idx];
            final active = _selectedFilter == name;
            return GestureDetector(
              onTap: () => setState(() {
                _selectedFilter = name;
                _contrast = cVal;
                _saturation = sVal;
              }),
              child: Container(
                width: 78,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: color == const Color(0x00000000)
                      ? AppColors.electricBlue.withValues(alpha: 0.14)
                      : color.withValues(alpha: 0.65),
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

      case 2: // Neon + Color Picker
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: _neonEffects.map((eff) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(eff),
                      selected: _neonEffect == eff,
                      onSelected: (_) => setState(() => _neonEffect = eff),
                    ),
                  );
                }).toList(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _neonColors.map((c) {
                return GestureDetector(
                  onTap: () => setState(() => _neonColor = c),
                  child: Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _neonColor == c
                            ? AppColors.electricBlue
                            : Colors.grey,
                        width: _neonColor == c ? 3 : 1,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case 3: // Text & Custom Font
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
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
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _importCustomFont,
                    icon: const Icon(Icons.upload_file_rounded, size: 18),
                    label: const Text('.ttf/.otf'),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Size', style: TextStyle(fontSize: 12)),
                  Expanded(
                    child: Slider(
                      value: _captionSize,
                      min: 14,
                      max: 42,
                      onChanged: (v) => setState(() => _captionSize = v),
                    ),
                  ),
                  ...[Colors.white, Colors.amber, Colors.pinkAccent, Colors.cyanAccent]
                      .map((c) => GestureDetector(
                            onTap: () => setState(() => _captionColor = c),
                            child: Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.grey),
                              ),
                            ),
                          )),
                ],
              ),
            ],
          ),
        );

      default: // Adjust (Brightness, Contrast, Saturation, Warmth, Vignette)
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [
            _AdjustRow('Brightness', _brightness, -0.5, 0.5,
                (v) => setState(() => _brightness = v)),
            _AdjustRow('Contrast', _contrast, 0.5, 1.8,
                (v) => setState(() => _contrast = v)),
            _AdjustRow('Saturation', _saturation, 0.0, 2.0,
                (v) => setState(() => _saturation = v)),
            _AdjustRow('Warmth', _warmth, -0.4, 0.4,
                (v) => setState(() => _warmth = v)),
            _AdjustRow('Vignette', _vignette, 0.0, 0.8,
                (v) => setState(() => _vignette = v)),
          ],
        );
    }
  }
}

class _AdjustRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _AdjustRow(this.label, this.value, this.min, this.max, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(label, style: const TextStyle(fontSize: 12)),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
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
