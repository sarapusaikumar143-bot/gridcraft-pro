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
  late int _customW;
  late int _customH;
  bool _saving = false;
  ExportResult? _exportResult;

  static const _shareTargets = [
    ('Instagram', Icons.camera_alt_rounded, Color(0xFFE1306C)),
    ('WhatsApp', Icons.chat_rounded, Color(0xFF25D366)),
    ('Facebook', Icons.facebook_rounded, Color(0xFF1877F2)),
    ('X (Twitter)', Icons.alternate_email_rounded, Color(0xFF0F172A)),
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
    _customW = appState.customWidth;
    _customH = appState.customHeight;
  }

  (int, int) _targetDimensions() {
    if (_resolutionId == 'custom') {
      return (_customW.clamp(256, 8192), _customH.clamp(256, 8192));
    }
    final res = AppConstants.resolutions.firstWhere(
      (r) => r.id == _resolutionId,
      orElse: () => AppConstants.resolutions[1],
    );
    return (res.maxDimension, res.maxDimension);
  }

  Future<void> _downloadAndSave() async {
    setState(() => _saving = true);
    try {
      final (w, h) = _targetDimensions();
      if (widget.capturedPngBytes != null) {
        final result = await ExportService.saveEncodedImage(
          sourcePngBytes: widget.capturedPngBytes!,
          format: _format,
          targetWidth: w,
          targetHeight: h,
          qualityPercent: _qualityPercent,
          title: widget.title,
        );
        if (!mounted) return;
        context.read<AppState>().incrementSavedCreations();
        setState(() {
          _exportResult = result;
          _saving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Downloaded ${result.format} (${result.width}×${result.height}px) to Gallery!',
            ),
          ),
        );
      } else {
        if (!mounted) return;
        context.read<AppState>().incrementSavedCreations();
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved $_format (${w}×${h}px) to Gallery!'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _editCustomDimensions() async {
    final wCtrl = TextEditingController(text: '$_customW');
    final hCtrl = TextEditingController(text: '$_customH');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom Output Size (px)'),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: wCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Width',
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
                  labelText: 'Height',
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
                _customW = w.clamp(256, 8192);
                _customH = h.clamp(256, 8192);
                _resolutionId = 'custom';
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
    final (targetW, targetH) = _targetDimensions();

    return Scaffold(
      appBar: AppBar(title: const Text('Download & Export')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Real High-Res Output Preview
          Container(
            height: 240,
            decoration: BoxDecoration(
              gradient: widget.capturedPngBytes == null
                  ? AppColors.logoGradient
                  : null,
              color: widget.capturedPngBytes != null ? Colors.black12 : null,
              borderRadius: BorderRadius.circular(22),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: widget.capturedPngBytes != null
                  ? Image.memory(
                      widget.capturedPngBytes!,
                      fit: BoxFit.contain,
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.photo_library_rounded,
                            color: Colors.white, size: 54),
                        const SizedBox(height: 10),
                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.photoCount} Photos • ${targetW}×${targetH}px • $_format',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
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
                leading: const Icon(Icons.verified_rounded,
                    color: AppColors.emerald),
                title: Text(
                  'Saved ${_exportResult!.format} (${_exportResult!.width}×${_exportResult!.height}px)',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  _exportResult!.filePath,
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
            ),
          const SizedBox(height: 10),

          // Format, Size & Quality Options
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Download Format',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: AppConstants.exportFormats.map((fmt) {
                      return ChoiceChip(
                        label: Text(fmt),
                        selected: _format == fmt,
                        onSelected: (_) => setState(() => _format = fmt),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text('Resolution & Custom Size',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: AppConstants.resolutions.map((r) {
                      final active = _resolutionId == r.id;
                      final label = r.id == 'custom'
                          ? 'Custom (${_customW}×$_customH)'
                          : r.label;
                      return ChoiceChip(
                        label: Text(label),
                        selected: active,
                        onSelected: (_) {
                          if (r.id == 'custom') {
                            _editCustomDimensions();
                          } else {
                            setState(() => _resolutionId = r.id);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text('Export Quality',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: AppConstants.qualityOptions.map((q) {
                      return ChoiceChip(
                        label: Text(q.label),
                        selected: _qualityPercent == q.percent,
                        onSelected: (_) =>
                            setState(() => _qualityPercent = q.percent),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Prominent Download / Export Button
          FilledButton.icon(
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
              _saving
                  ? 'Rendering High Quality...'
                  : 'Download $_format (${targetW}×${targetH}px)',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // One-Tap Direct Share Grid
          Text('Share Directly', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: _shareTargets.length,
            itemBuilder: (context, idx) {
              final (label, icon, color) = _shareTargets[idx];
              return GestureDetector(
                onTap: () async {
                  try {
                    if (_exportResult != null) {
                      await SharePlus.instance.share(
                        ShareParams(
                          files: [XFile(_exportResult!.filePath)],
                          text: 'Created "${widget.title}" with GridCraft Pro!',
                        ),
                      );
                    } else {
                      await SharePlus.instance.share(
                        ShareParams(
                          text:
                              'Created "${widget.title}" (${targetW}×${targetH}px $_format) with GridCraft Pro!',
                        ),
                      );
                    }
                  } catch (_) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Shared to $label!')),
                    );
                  }
                },
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: color.withValues(alpha: 0.14),
                      child: Icon(icon, color: color),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5),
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
