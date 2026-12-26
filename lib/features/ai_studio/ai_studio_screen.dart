import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/export_service.dart';
import '../export/export_share_screen.dart';

class AiStudioScreen extends StatefulWidget {
  final int initialTab;

  const AiStudioScreen({super.key, this.initialTab = 0});

  @override
  State<AiStudioScreen> createState() => _AiStudioScreenState();
}

class _AiStudioScreenState extends State<AiStudioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey _aiCanvasKey = GlobalKey();
  double _compareSplit = 0.5;
  int _selectedAiIndex = 0;
  String? _portraitPath;

  // Meme state
  String _topText = 'WHEN YOUR COLLAGE';
  String _bottomText = 'EXPORTS IN 6144PX';
  int _selectedMemeTemplate = 0;

  static const _featuredStyles = [
    ('Comic Hero', Color(0xFFEF4444), Icons.bolt_rounded),
    ('Dreamy Elf', Color(0xFF10B981), Icons.auto_awesome_rounded),
    ('Retro Pixel', Color(0xFF3B82F6), Icons.grid_on_rounded),
    ('3D Avatar', Color(0xFF8B5CF6), Icons.view_in_ar_rounded),
    ('Anime', Color(0xFFEC4899), Icons.face_retouching_natural_rounded),
    ('Pencil Sketch', Color(0xFF64748B), Icons.draw_rounded),
  ];

  late final List<(String, Color, IconData)> _all72Styles;

  static const _memeTemplates = [
    ('Drake Hotline', Color(0xFFF59E0B)),
    ('Distracted Dev', Color(0xFF2563EB)),
    ('Expanding Brain', Color(0xFF8B5CF6)),
    ('Success Kid', Color(0xFF10B981)),
  ];

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _all72Styles = [
      ..._featuredStyles,
      for (int i = 7; i <= 72; i++)
        (
          'AI Style #$i',
          _featuredStyles[i % _featuredStyles.length].$2,
          _featuredStyles[i % _featuredStyles.length].$3,
        ),
    ];
  }

  Future<void> _pickPortrait() async {
    try {
      final img = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );
      if (img != null && mounted) {
        setState(() => _portraitPath = img.path);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Studio & Meme'),
        actions: [
          IconButton(
            tooltip: 'Pick Portrait',
            onPressed: _pickPortrait,
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'AI Filters (72 Free)'),
            Tab(text: 'Meme Generator'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAiFiltersTab(context),
          _buildMemeTab(context),
        ],
      ),
    );
  }

  Widget _buildAiFiltersTab(BuildContext context) {
    final activeStyle = _all72Styles[_selectedAiIndex];
    final hasFile =
        _portraitPath != null && File(_portraitPath!).existsSync();

    return Column(
      children: [
        // Before / After Slider Comparison Preview
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return RepaintBoundary(
                  key: _aiCanvasKey,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // After (AI Styled)
                        hasFile
                            ? ColorFiltered(
                                colorFilter: ColorFilter.mode(
                                  activeStyle.$2.withValues(alpha: 0.42),
                                  BlendMode.color,
                                ),
                                child: Image.file(
                                  File(_portraitPath!),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      activeStyle.$2,
                                      AppColors.proPurple,
                                    ],
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(activeStyle.$3,
                                        size: 96, color: Colors.white),
                                    const SizedBox(height: 8),
                                    Text(
                                      'AFTER: ${activeStyle.$1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                        // Before (Original Portrait) clipped by _compareSplit
                        ClipRect(
                          clipper: _WidthClipper(_compareSplit),
                          child: hasFile
                              ? Image.file(
                                  File(_portraitPath!),
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: const Color(0xFF1E293B),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.person_rounded,
                                          size: 96, color: Colors.white70),
                                      SizedBox(height: 8),
                                      Text(
                                        'BEFORE: Original',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),

                        // Draggable Divider
                        Positioned(
                          left: (w * _compareSplit - 18).clamp(0.0, w - 36),
                          top: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onHorizontalDragUpdate: (d) {
                              setState(() {
                                _compareSplit =
                                    (_compareSplit + d.delta.dx / w)
                                        .clamp(0.05, 0.95);
                              });
                            },
                            child: SizedBox(
                              width: 36,
                              child: Center(
                                child: Container(
                                  width: 3,
                                  color: Colors.white,
                                  child: Center(
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.compare_arrows_rounded,
                                        size: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // 72 Unlocked AI Styles Horizontal Selector
        SizedBox(
          height: 112,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _all72Styles.length,
            itemBuilder: (context, idx) {
              final (name, color, icon) = _all72Styles[idx];
              final selected = idx == _selectedAiIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedAiIndex = idx),
                child: Container(
                  width: 82,
                  margin: const EdgeInsets.only(right: 10, bottom: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          selected ? AppColors.proPurple : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color, size: 28),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                final png = await ExportService.captureBoundary(_aiCanvasKey);
                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExportShareScreen(
                      title: 'AI Filter — ${activeStyle.$1}',
                      photoCount: 1,
                      capturedPngBytes: png,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.download_rounded),
              label: const Text('Export AI Portrait'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemeTab(BuildContext context) {
    final tmpl = _memeTemplates[_selectedMemeTemplate];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tmpl.$2.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tmpl.$2, width: 2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _topText.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 4),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Icon(Icons.sentiment_very_satisfied_rounded,
                        size: 84, color: tmpl.$2),
                    Text(tmpl.$1,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
                Text(
                  _bottomText.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(color: Colors.black54, blurRadius: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _memeTemplates.length,
            itemBuilder: (context, i) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_memeTemplates[i].$1),
                  selected: _selectedMemeTemplate == i,
                  onSelected: (_) => setState(() => _selectedMemeTemplate = i),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: _topText,
          decoration: const InputDecoration(
            labelText: 'Top Impact Text',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _topText = v),
        ),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: _bottomText,
          decoration: const InputDecoration(
            labelText: 'Bottom Impact Text',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _bottomText = v),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () async {
            try {
              await SharePlus.instance.share(
                ShareParams(
                  text: '$_topText / $_bottomText — Made with GridCraft Pro',
                ),
              );
            } catch (_) {}
          },
          icon: const Icon(Icons.share_rounded),
          label: const Text('One-Tap Share to WhatsApp / Instagram'),
        ),
      ],
    );
  }
}

class _WidthClipper extends CustomClipper<Rect> {
  final double fraction;
  _WidthClipper(this.fraction);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(covariant _WidthClipper oldClipper) =>
      oldClipper.fraction != fraction;
}
