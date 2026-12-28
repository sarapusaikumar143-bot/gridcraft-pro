import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/ai_engine_service.dart';
import '../../data/services/export_service.dart';
import '../../state/app_state.dart';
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
  final TextEditingController _promptCtrl = TextEditingController();

  double _compareSplit = 0.5;
  int _selectedAiIndex = 0;
  String? _portraitPath;
  Uint8List? _originalBytes;
  Uint8List? _processedBytes;
  bool _processingPixels = false;
  bool _callingGemini = false;
  bool _autoEnhance = false;
  GeminiInsightResult? _geminiInsight;

  // Meme state
  String _topText = 'WHEN YOUR COLLAGE';
  String _bottomText = 'UPSCALES TO 8K';
  int _selectedMemeTemplate = 0;

  static const _featuredStyles = [
    ('Comic Hero', Color(0xFFEF4444), Icons.bolt_rounded),
    ('Dreamy Elf', Color(0xFF10B981), Icons.auto_awesome_rounded),
    ('Retro Pixel', Color(0xFF3B82F6), Icons.grid_on_rounded),
    ('3D Avatar', Color(0xFF8B5CF6), Icons.view_in_ar_rounded),
    ('Anime', Color(0xFFEC4899), Icons.face_retouching_natural_rounded),
    ('Pencil Sketch', Color(0xFF64748B), Icons.draw_rounded),
    ('Cyberpunk Neon', Color(0xFF06B6D4), Icons.electric_bolt_rounded),
    ('HDR Studio', Color(0xFFF59E0B), Icons.hd_rounded),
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
      for (int i = 9; i <= 72; i++)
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
        final bytes = await File(img.path).readAsBytes();
        setState(() {
          _portraitPath = img.path;
          _originalBytes = bytes;
          _processedBytes = null;
        });
        await _runPixelAi();
      }
    } catch (_) {}
  }

  Future<void> _runPixelAi() async {
    if (_originalBytes == null) return;
    final style = _all72Styles[_selectedAiIndex];
    setState(() => _processingPixels = true);
    try {
      final out = await AiEngineService.applyAiStyleToBytes(
        sourceBytes: _originalBytes!,
        styleName: style.$1,
        styleIndex: _selectedAiIndex,
        autoEnhance: _autoEnhance,
      );
      if (!mounted) return;
      setState(() {
        _processedBytes = out;
        _processingPixels = false;
      });
    } catch (_) {
      if (mounted) setState(() => _processingPixels = false);
    }
  }

  Future<void> _runGeminiMagic() async {
    final appState = context.read<AppState>();
    if (!appState.hasGoogleApiKey) {
      await _promptForApiKey(appState);
      if (!appState.hasGoogleApiKey) return;
    }

    setState(() => _callingGemini = true);
    try {
      final insight = await AiEngineService.generateAiInsights(
        apiKey: appState.googleApiKey,
        imageBytes: _originalBytes,
        userPrompt: _promptCtrl.text.trim(),
      );
      if (!mounted) return;

      // Auto-select the recommended style in real time
      final recIdx = _all72Styles.indexWhere(
        (s) => s.$1.toLowerCase() == insight.recommendedStyle.toLowerCase(),
      );
      setState(() {
        _geminiInsight = insight;
        _topText = insight.memeTop;
        _bottomText = insight.memeBottom;
        if (recIdx != -1) _selectedAiIndex = recIdx;
        _callingGemini = false;
      });
      await _runPixelAi();
    } catch (e) {
      if (!mounted) return;
      setState(() => _callingGemini = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gemini AI error: $e')),
      );
    }
  }

  Future<void> _promptForApiKey(AppState appState) async {
    final ctrl = TextEditingController(text: appState.googleApiKey);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Connect Google Gemini AI Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your Google AI Studio (Gemini) API key to enable real-time Vision analysis, smart captions, and AI meme generation.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Google API Key (AIza...)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await appState.setGoogleApiKey(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Key'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportAiResult({String defaultResolution = 'uhd4k'}) async {
    final activeStyle = _all72Styles[_selectedAiIndex];
    final appState = context.read<AppState>();
    await appState.setResolution(defaultResolution);

    Uint8List? bytes = _processedBytes ?? _originalBytes;
    bytes ??= await ExportService.captureBoundary(_aiCanvasKey);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExportShareScreen(
          title: 'AI ${activeStyle.$1}',
          photoCount: 1,
          capturedPngBytes: bytes,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _promptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Studio & Meme'),
        actions: [
          IconButton(
            tooltip: appState.hasGoogleApiKey
                ? 'Gemini Key Connected'
                : 'Set Google API Key',
            onPressed: () => _promptForApiKey(appState),
            icon: Icon(
              Icons.key_rounded,
              color: appState.hasGoogleApiKey ? AppColors.emerald : null,
            ),
          ),
          IconButton(
            tooltip: 'Pick Photo',
            onPressed: _pickPortrait,
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'AI Filters & Upscale'),
            Tab(text: 'Meme Generator'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAiFiltersTab(context, appState),
          _buildMemeTab(context),
        ],
      ),
    );
  }

  Widget _buildAiFiltersTab(BuildContext context, AppState appState) {
    final activeStyle = _all72Styles[_selectedAiIndex];

    return Column(
      children: [
        // Real-time Gemini AI Prompt & Auto-Enhance Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promptCtrl,
                  decoration: InputDecoration(
                    hintText: 'Ask Gemini AI (e.g. "Cinematic sunset mood")...',
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _callingGemini ? null : _runGeminiMagic,
                icon: _callingGemini
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome_rounded, size: 16),
                label: const Text('Gemini'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.proPurple,
                ),
              ),
            ],
          ),
        ),

        if (_geminiInsight != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.proPurple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.proPurple.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gemini Insight • Style: ${_geminiInsight!.recommendedStyle}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: AppColors.proPurple,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _geminiInsight!.caption,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ),

        // Before / After Slider Comparison Preview
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                        // AFTER: Real AI-processed bytes or gradient preview
                        if (_processedBytes != null)
                          Image.memory(_processedBytes!, fit: BoxFit.cover)
                        else if (_originalBytes != null)
                          ColorFiltered(
                            colorFilter: ColorFilter.mode(
                              activeStyle.$2.withValues(alpha: 0.35),
                              BlendMode.color,
                            ),
                            child:
                                Image.memory(_originalBytes!, fit: BoxFit.cover),
                          )
                        else
                          GestureDetector(
                            onTap: _pickPortrait,
                            child: Container(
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
                                      size: 84, color: Colors.white),
                                  const SizedBox(height: 8),
                                  Text(
                                    'AFTER: ${activeStyle.$1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Tap to pick a real photo',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // BEFORE: Original Photo clipped by _compareSplit
                        ClipRect(
                          clipper: _WidthClipper(_compareSplit),
                          child: _originalBytes != null
                              ? Image.memory(_originalBytes!, fit: BoxFit.cover)
                              : Container(
                                  color: const Color(0xFF1E293B),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.person_rounded,
                                          size: 84, color: Colors.white70),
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

                        if (_processingPixels)
                          Container(
                            color: Colors.black38,
                            child: const Center(
                              child: CircularProgressIndicator(
                                  color: Colors.white),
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

        // Quick AI Tools Strip (Auto-Enhance + 4K/8K Upscale Chips)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              FilterChip(
                avatar: const Icon(Icons.auto_fix_high_rounded, size: 16),
                label: const Text('AI Enhance'),
                selected: _autoEnhance,
                onSelected: (v) {
                  setState(() => _autoEnhance = v);
                  _runPixelAi();
                },
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.hd_rounded, size: 16),
                label: const Text('Upscale 4K'),
                onPressed: () => _exportAiResult(defaultResolution: 'uhd4k'),
              ),
              const SizedBox(width: 8),
              ActionChip(
                avatar: const Icon(Icons.four_k_plus_rounded, size: 16),
                label: const Text('Upscale 8K'),
                onPressed: () => _exportAiResult(defaultResolution: 'uhd8k'),
              ),
            ],
          ),
        ),

        // 72 Real-Time AI Styles Selector
        SizedBox(
          height: 98,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _all72Styles.length,
            itemBuilder: (context, idx) {
              final (name, color, icon) = _all72Styles[idx];
              final selected = idx == _selectedAiIndex;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedAiIndex = idx);
                  _runPixelAi();
                },
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 10, bottom: 10),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          selected ? AppColors.proPurple : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color, size: 24),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _exportAiResult(),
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
              image: _portraitPath != null && File(_portraitPath!).existsSync()
                  ? DecorationImage(
                      image: FileImage(File(_portraitPath!)),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _topText.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(color: Colors.black, blurRadius: 8),
                    ],
                  ),
                ),
                if (_portraitPath == null)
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
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(color: Colors.black, blurRadius: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickPortrait,
                icon: const Icon(Icons.photo_rounded, size: 18),
                label: const Text('Use Gallery Photo'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: _callingGemini ? null : _runGeminiMagic,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: const Text('AI Write Meme'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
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
          key: ValueKey('top_$_topText'),
          initialValue: _topText,
          decoration: const InputDecoration(
            labelText: 'Top Impact Text',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _topText = v),
        ),
        const SizedBox(height: 10),
        TextFormField(
          key: ValueKey('bot_$_bottomText'),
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
