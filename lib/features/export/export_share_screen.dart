import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/export_service.dart';
import '../../state/app_state.dart';

class ExportShareScreen extends StatefulWidget {
  final String title;
  final int photoCount;
  final Uint8List? capturedPngBytes;

  const ExportShareScreen({
    super.key,
    required this.title,
    required this.photoCount,
    this.capturedPngBytes,
  });

  @override
  State<ExportShareScreen> createState() => _ExportShareScreenState();
}

class _ExportShareScreenState extends State<ExportShareScreen> {
  late String _format;
  late String _resolutionId;
  late int _qualityPercent;
  late bool _aiUpscale;
  late int _customW;
  late int _customH;

  int _sourceW = 2048;
  int _sourceH = 2048;
  bool _saving = false;
  ExportResult? _exportResult;

  static const _shareTargets = [
    ('Instagram', Icons.camera_alt_rounded, Color(0xFFE1306C)),
    ('WhatsApp', Icons.chat_rounded, Color(0xFF25D366)),
    ('Facebook', Icons.facebook_rounded, Color(0xFF1877F2)),
    ('X', Icons.alternate_email_rounded, Color(0xFF0F172A)),
    ('Snapchat', Icons.bolt_rounded, Color(0xFFFACC15)),
    ('Messenger', Icons.send_rounded, Color(0xFF0084FF)),
    ('More', Icons.more_horiz_rounded, Color(0xFF64748B)),
  ];

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    _format = appState.exportFormat;
    _resolutionId = appState.resolutionId;
    _qualityPercent = appState.qualityPercent;
    _aiUpscale = appState.aiUpscaleDefault;
    _customW = appState.customWidth;
    _customH = appState.customHeight;
    _detectSourceDimensions();
  }

  Future<void> _detectSourceDimensions() async {
    if (widget.capturedPngBytes == null) return;
    try {
      final (w, h) =
          await ExportService.readImageDimensions(widget.capturedPngBytes!);
      if (mounted) {
        setState(() {
          _sourceW = w;
          _sourceH = h;
        });
      }
    } catch (_) {}
  }

  (int, int) _targetDimensions() {
    if (_resolutionId == 'custom') {
      return (_customW.clamp(256, 7680), _customH.clamp(256, 7680));
    }
    final res = AppConstants.resolutions.firstWhere(
      (r) => r.id == _resolutionId,
      orElse: () => AppConstants.resolutions[2],
    );
    return ExportService.computeAspectDimensions(
      sourceWidth: _sourceW,
      sourceHeight: _sourceH,
      maxDimension: res.maxDimension,
    );
  }

  Future<void> _downloadAndSave() async {
    if (widget.capturedPngBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please open a collage or photo first to export.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final (w, h) = _targetDimensions();
      final result = await ExportService.saveEncodedImage(
        sourceBytes: widget.capturedPngBytes!,
        format: _format,
        targetWidth: w,
        targetHeight: h,
        qualityPercent: _qualityPercent,
        aiUpscale: _aiUpscale,
        title: widget.title,
      );
      if (!mounted) return;
      await context.read<AppState>().incrementSavedCreations();
      if (!mounted) return;
      setState(() {
        _exportResult = result;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved ${result.format} (${result.width}×${result.height}px • ${result.formattedSize}) to Gallery!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _shareExported() async {
    final (w, h) = _targetDimensions();
    if (_exportResult == null && widget.capturedPngBytes != null) {
      await _downloadAndSave();
    }
    try {
      if (_exportResult != null) {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(_exportResult!.shareFilePath)],
            text:
                '${widget.title} (${_exportResult!.width}×${_exportResult!.height}px ${_exportResult!.format})',
          ),
        );
      } else {
        await SharePlus.instance.share(
          ShareParams(
            text:
                'Created "${widget.title}" (${w}×${h}px $_format) with GridCraft Pro!',
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _editCustomDimensions() async {
    final wCtrl = TextEditingController(text: '$_customW');
    final hCtrl = TextEditingController(text: '$_customH');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom Size (Max 7680px / 8K)'),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: wCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Width (px)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text('×'),
            ),
            Expanded(
              child: TextField(
                controller: hCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Height (px)',
                  border: OutlineInputBorder(),
                ),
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
            onPressed: () {
              final w = int.tryParse(wCtrl.text) ?? _customW;
              final h = int.tryParse(hCtrl.text) ?? _customH;
              setState(() {
                _customW = w.clamp(256, 7680);
                _customH = h.clamp(256, 7680);
                _resolutionId = 'custom';
                _exportResult = null;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (targetW, targetH) = _targetDimensions();

    return Scaffold(
      appBar: AppBar(title: const Text('Export & Download')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Clean Image Preview + Live Specs Header
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark
                  ? AppColors.darkCard
                  : AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(20),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (widget.capturedPngBytes != null)
                    Image.memory(widget.capturedPngBytes!, fit: BoxFit.contain)
                  else
                    const Center(
                      child: Icon(Icons.photo_library_rounded, size: 56),
                    ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$targetW × $targetH px • $_format',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (_exportResult != null)
            Card(
              color: AppColors.emerald.withValues(alpha: 0.12),
              child: ListTile(
                leading: const Icon(Icons.check_circle_rounded,
                    color: AppColors.emerald),
                title: Text(
                  'Saved ${_exportResult!.format} • ${_exportResult!.width}×${_exportResult!.height}px (${_exportResult!.formattedSize})',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  'Gallery: Pictures/GridCraftPro',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          const SizedBox(height: 8),

          // 1. Clean Format Cards
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('File Format', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: AppConstants.exportFormats.map((f) {
                      final active = _format == f.id;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _format = f.id;
                            _exportResult = null;
                          }),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 8),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.electricBlue.withValues(alpha: 0.14)
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active
                                    ? AppColors.electricBlue
                                    : AppColors.lightBorder,
                                width: active ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  f.label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color:
                                        active ? AppColors.electricBlue : null,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  f.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 9.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // 2. Resolution / 4K / 8K / Custom Size
                  Text('Resolution (1080p → 8K UHD)',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.resolutions.map((r) {
                      final active = _resolutionId == r.id;
                      final label = r.id == 'custom'
                          ? 'Custom (${_customW}×$_customH)'
                          : r.shortLabel;
                      return ChoiceChip(
                        label: Text(label),
                        selected: active,
                        onSelected: (_) {
                          if (r.id == 'custom') {
                            _editCustomDimensions();
                          } else {
                            setState(() {
                              _resolutionId = r.id;
                              _exportResult = null;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // 3. Quality & AI Upscale
                  Text('Compression Quality',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: AppConstants.qualityOptions.map((q) {
                      return ChoiceChip(
                        label: Text(q.label),
                        selected: _qualityPercent == q.percent,
                        onSelected: (_) => setState(() {
                          _qualityPercent = q.percent;
                          _exportResult = null;
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('AI 4K / 8K Clarity Upscale'),
                    subtitle: const Text(
                        'Enhances sharpness & contrast on high-res export'),
                    value: _aiUpscale,
                    onChanged: (v) => setState(() {
                      _aiUpscale = v;
                      _exportResult = null;
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Primary Download + Share Row
          Row(
            children: [
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _downloadAndSave,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.download_rounded),
                  label: Text(
                    _saving ? 'Saving...' : 'Download to Gallery',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _shareExported,
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('Share'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Quick Share Platforms
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.0,
            ),
            itemCount: _shareTargets.length,
            itemBuilder: (context, idx) {
              final (label, icon, color) = _shareTargets[idx];
              return GestureDetector(
                onTap: _shareExported,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: color.withValues(alpha: 0.14),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
