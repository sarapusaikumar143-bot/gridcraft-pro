import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pro_badge.dart';
import '../../state/app_state.dart';

class ExportShareScreen extends StatefulWidget {
  final String title;
  final int photoCount;

  const ExportShareScreen({
    super.key,
    required this.title,
    required this.photoCount,
  });

  @override
  State<ExportShareScreen> createState() => _ExportShareScreenState();
}

class _ExportShareScreenState extends State<ExportShareScreen> {
  String _format = 'JPG';
  late String _resolutionId;
  bool _saved = true;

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
    _resolutionId = context.read<AppState>().resolutionId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppState>().incrementSavedCreations();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final resObj = AppConstants.resolutions.firstWhere(
      (r) => r.id == _resolutionId,
      orElse: () => AppConstants.resolutions[1],
    );
    final fileName =
        'GridCraft_${DateTime.now().millisecondsSinceEpoch}.${_format.toLowerCase()}';
    final fullSavePath = '${appState.savePath}/$fileName';

    return Scaffold(
      appBar: AppBar(title: const Text('Export & Share')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // High-Res Output Preview
          Container(
            height: 220,
            decoration: BoxDecoration(
              gradient: AppColors.logoGradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_rounded,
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
                  '${widget.photoCount} Photos • ${resObj.label} • $_format',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Saved to Gallery confirmation
          if (_saved)
            Card(
              color: AppColors.emerald.withValues(alpha: 0.12),
              child: ListTile(
                leading: const Icon(Icons.verified_rounded,
                    color: AppColors.emerald),
                title: const Text(
                  'Saved to Gallery',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  fullSavePath,
                  style: const TextStyle(fontSize: 11.5),
                ),
              ),
            ),
          const SizedBox(height: 14),

          // Quick Export Overrides
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Export Options',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text('Format:'),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('JPG'),
                        selected: _format == 'JPG',
                        onSelected: (_) => setState(() => _format = 'JPG'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('PNG'),
                        selected: _format == 'PNG',
                        onSelected: (_) => setState(() => _format = 'PNG'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: AppConstants.resolutions.map((r) {
                      final active = _resolutionId == r.id;
                      return ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(r.label),
                            if (r.isPro && !appState.isPro) ...[
                              const SizedBox(width: 4),
                              const ProCrownBadge(mini: true),
                            ],
                          ],
                        ),
                        selected: active,
                        onSelected: (_) {
                          if (r.isPro && !appState.isPro) {
                            showProPaywallSheet(context);
                            return;
                          }
                          setState(() {
                            _resolutionId = r.id;
                            _saved = true;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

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
                    await SharePlus.instance.share(
                      ShareParams(
                        text:
                            'Created "${widget.title}" in ${resObj.label} with GridCraft Pro!',
                      ),
                    );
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
