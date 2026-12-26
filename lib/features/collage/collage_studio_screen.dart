import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pro_badge.dart';
import '../../data/models/collage_models.dart';
import '../../data/services/layout_catalog.dart';
import '../../state/app_state.dart';
import '../../state/collage_state.dart';
import '../editor/photo_editor_screen.dart';
import '../export/export_share_screen.dart';

class CollageStudioScreen extends StatefulWidget {
  final String initialTitle;
  final int initialDockTab;

  const CollageStudioScreen({
    super.key,
    this.initialTitle = 'Untitled Collage',
    this.initialDockTab = 0,
  });

  @override
  State<CollageStudioScreen> createState() => _CollageStudioScreenState();
}

class _CollageStudioScreenState extends State<CollageStudioScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  late int _dockTab;
  LayoutCategory _layoutCategory = LayoutCategory.classic;
  bool _doodleMode = false;
  List<Offset> _currentStroke = [];
  final Color _doodleColor = AppColors.coralRed;

  static const _dockItems = [
    ('Layout', Icons.grid_view_rounded),
    ('Ratio', Icons.aspect_ratio_rounded),
    ('Margin', Icons.space_dashboard_outlined),
    ('Background', Icons.palette_outlined),
    ('Frames', Icons.filter_frames_rounded),
    ('Tools', Icons.auto_fix_high_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _dockTab = widget.initialDockTab;
  }

  Future<bool> _handleBackPrompt() async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Save Draft Before Leaving?'),
        content: const Text(
          'Your collage layout, spacing, and photo edits can be resumed anytime from Drafts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'discard'),
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'save'),
            child: const Text('Save Draft'),
          ),
        ],
      ),
    );

    if (result == 'save' && mounted) {
      final collage = context.read<CollageState>();
      final draft = collage.toDraft(
        id: 'draft_${DateTime.now().millisecondsSinceEpoch}',
        title: widget.initialTitle,
      );
      await context.read<AppState>().saveDraft(draft);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Draft saved locally.')),
        );
      }
      return true;
    }
    return result == 'discard';
  }

  void _showHelpDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Collage Studio Tips'),
        content: const Text(
          '• Tap any photo to zoom, rotate, flip, or open Photo Editor PRO.\n'
          '• Long-press and drag any photo onto another cell to swap positions.\n'
          '• Drag the blue resize handle on a selected cell to adjust grid proportions.\n'
          '• Use Undo/Redo anytime at the top bar.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _addTextDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Collage Text'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter caption or title...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                context.read<CollageState>().addTextLayer(
                      TextOverlayItem(
                        id: 'txt_${DateTime.now().millisecondsSinceEpoch}',
                        text: controller.text.trim(),
                      ),
                    );
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addStickerSheet() {
    const stickers = ['✨', '❤️', '🔥', '🎉', '🌸', '😎', '📸', '⭐', '🦋', '💫'];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            children: stickers
                .map((e) => GestureDetector(
                      onTap: () {
                        context.read<CollageState>().addStickerLayer(
                              StickerOverlayItem(
                                id: 'stk_${DateTime.now().millisecondsSinceEpoch}',
                                emoji: e,
                              ),
                            );
                        Navigator.pop(ctx);
                      },
                      child: Text(e, style: const TextStyle(fontSize: 34)),
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collage = context.watch<CollageState>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _handleBackPrompt();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () async {
              final shouldPop = await _handleBackPrompt();
              if (shouldPop && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          actions: [
            IconButton(
              tooltip: 'Undo',
              onPressed: collage.canUndo ? collage.undo : null,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: 'Redo',
              onPressed: collage.canRedo ? collage.redo : null,
              icon: const Icon(Icons.redo_rounded),
            ),
            IconButton(
              tooltip: 'Help',
              onPressed: _showHelpDialog,
              icon: const Icon(Icons.help_outline_rounded),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExportShareScreen(
                        title: widget.initialTitle,
                        photoCount: collage.slots.length,
                      ),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Interactive Live Canvas
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: AspectRatio(
                    aspectRatio: collage.aspectRatioValue.clamp(0.4, 2.8),
                    child: RepaintBoundary(
                      key: _canvasKey,
                      child: GestureDetector(
                        onPanStart: _doodleMode
                            ? (d) => setState(
                                () => _currentStroke = [d.localPosition])
                            : null,
                        onPanUpdate: _doodleMode
                            ? (d) => setState(
                                () => _currentStroke.add(d.localPosition))
                            : null,
                        onPanEnd: _doodleMode
                            ? (_) {
                                if (_currentStroke.isNotEmpty) {
                                  collage.addDoodleStroke(DoodleStroke(
                                    points: List.of(_currentStroke),
                                    color: _doodleColor,
                                    width: 5,
                                    style: BrushStyle.neon,
                                  ));
                                }
                                setState(() => _currentStroke = []);
                              }
                            : null,
                        child: Container(
                          padding: EdgeInsets.all(collage.outerMargin),
                          decoration: BoxDecoration(
                            color: collage.backgroundGradient == null
                                ? collage.backgroundColor
                                : null,
                            gradient: collage.backgroundGradient,
                            borderRadius: BorderRadius.circular(8),
                            border: _frameBorder(collage.frameId),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final w = constraints.maxWidth;
                              final h = constraints.maxHeight;
                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  // Grid Cells
                                  for (int i = 0;
                                      i < collage.cells.length &&
                                          i < collage.slots.length;
                                      i++)
                                    _buildCell(
                                      context,
                                      collage,
                                      i,
                                      w,
                                      h,
                                    ),

                                  // Doodle Strokes
                                  if (collage.doodleStrokes.isNotEmpty ||
                                      _currentStroke.isNotEmpty)
                                    IgnorePointer(
                                      child: CustomPaint(
                                        size: Size(w, h),
                                        painter: _DoodlePainter(
                                          strokes: collage.doodleStrokes,
                                          activePoints: _currentStroke,
                                          activeColor: _doodleColor,
                                        ),
                                      ),
                                    ),

                                  // Text Overlays
                                  for (final txt in collage.textLayers)
                                    Positioned(
                                      left: txt.position.dx * w - 60,
                                      top: txt.position.dy * h - 18,
                                      child: GestureDetector(
                                        onPanUpdate: (d) {
                                          final nx = ((txt.position.dx * w +
                                                      d.delta.dx) /
                                                  w)
                                              .clamp(0.05, 0.95);
                                          final ny = ((txt.position.dy * h +
                                                      d.delta.dy) /
                                                  h)
                                              .clamp(0.05, 0.95);
                                          collage.updateTextPosition(
                                              txt.id, Offset(nx, ny));
                                        },
                                        child: Text(
                                          txt.text,
                                          style: TextStyle(
                                            color: txt.color,
                                            fontSize: txt.fontSize,
                                            fontWeight: FontWeight.w800,
                                            shadows: txt.hasShadow
                                                ? const [
                                                    Shadow(
                                                      color: Colors.black54,
                                                      blurRadius: 6,
                                                      offset: Offset(1, 2),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                        ),
                                      ),
                                    ),

                                  // Sticker Overlays
                                  for (final stk in collage.stickerLayers)
                                    Positioned(
                                      left: stk.position.dx * w - 22,
                                      top: stk.position.dy * h - 22,
                                      child: GestureDetector(
                                        onPanUpdate: (d) {
                                          final nx = ((stk.position.dx * w +
                                                      d.delta.dx) /
                                                  w)
                                              .clamp(0.05, 0.95);
                                          final ny = ((stk.position.dy * h +
                                                      d.delta.dy) /
                                                  h)
                                              .clamp(0.05, 0.95);
                                          collage.updateStickerPosition(
                                              stk.id, Offset(nx, ny));
                                        },
                                        child: Text(
                                          stk.emoji,
                                          style: TextStyle(fontSize: stk.size),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Selected Cell Quick Toolbar
            if (collage.selectedSlotIndex != null &&
                collage.selectedSlotIndex! < collage.slots.length)
              _SelectedCellToolbar(
                index: collage.selectedSlotIndex!,
                slot: collage.slots[collage.selectedSlotIndex!],
              ),

            // Bottom Editing Sub-panel
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                border: Border(
                  top: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 124,
                      child: _buildDockPanel(context, collage),
                    ),
                    const Divider(height: 1),
                    SizedBox(
                      height: 60,
                      child: Row(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _dockItems.length,
                              itemBuilder: (context, idx) {
                                final (label, icon) = _dockItems[idx];
                                final active = _dockTab == idx;
                                return InkWell(
                                  onTap: () => setState(() {
                                    _dockTab = idx;
                                    _doodleMode = false;
                                  }),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          icon,
                                          size: 20,
                                          color: active
                                              ? AppColors.electricBlue
                                              : null,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: active
                                                ? FontWeight.w800
                                                : FontWeight.w500,
                                            color: active
                                                ? AppColors.electricBlue
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          IconButton(
                            tooltip: 'Confirm',
                            onPressed: () {
                              collage.selectSlot(null);
                              setState(() => _doodleMode = false);
                            },
                            icon: const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.emerald,
                            ),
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
      ),
    );
  }

  Border? _frameBorder(String frameId) {
    switch (frameId) {
      case 'love':
        return Border.all(color: AppColors.proPink, width: 6);
      case 'polaroid':
        return Border.all(color: Colors.white, width: 10);
      case 'film':
        return Border.all(color: Colors.black87, width: 8);
      case 'holiday':
        return Border.all(color: AppColors.coralRed, width: 6);
      default:
        return null;
    }
  }

  Widget _buildCell(
    BuildContext context,
    CollageState collage,
    int i,
    double totalW,
    double totalH,
  ) {
    final cell = collage.cells[i];
    final slot = collage.slots[i];
    final gap = collage.innerSpacing / 2;
    final left = cell.x * totalW + gap;
    final top = cell.y * totalH + gap;
    final width = (cell.w * totalW - gap * 2).clamp(16.0, totalW);
    final height = (cell.h * totalH - gap * 2).clamp(16.0, totalH);
    final isSelected = collage.selectedSlotIndex == i;

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(
        cell.shape == CellShape.circle ? 999 : collage.cornerRadius,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Transform.translate(
            offset: Offset(slot.offsetX, slot.offsetY),
            child: Transform.rotate(
              angle: slot.rotation,
              child: Transform.scale(
                scale: slot.scale * (slot.flipH ? -1 : 1),
                child: slot.filePath != null &&
                        File(slot.filePath!).existsSync()
                    ? Image.file(
                        File(slot.filePath!),
                        fit: BoxFit.cover,
                        cacheWidth: 640,
                      )
                    : Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              slot.fallbackColor,
                              slot.fallbackColor.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            slot.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
          if (isSelected)
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.electricBlue, width: 2.5),
                borderRadius: BorderRadius.circular(collage.cornerRadius),
              ),
            ),
          if (isSelected)
            Positioned(
              right: 2,
              bottom: 2,
              child: GestureDetector(
                onPanUpdate: (d) {
                  collage.resizeCellPair(
                    i,
                    d.delta.dx / totalW,
                    d.delta.dy / totalH,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.electricBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.open_in_full_rounded,
                      color: Colors.white, size: 12),
                ),
              ),
            ),
        ],
      ),
    );

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: DragTarget<int>(
        onAcceptWithDetails: (details) {
          collage.swapSlots(details.data, i);
        },
        builder: (context, candidateData, rejectedData) {
          return LongPressDraggable<int>(
            data: i,
            feedback: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: width * 0.8,
                height: height * 0.8,
                child: Opacity(opacity: 0.85, child: content),
              ),
            ),
            child: GestureDetector(
              onTap: () => collage.selectSlot(i),
              child: content,
            ),
          );
        },
      ),
    );
  }

  Widget _buildDockPanel(BuildContext context, CollageState collage) {
    switch (_dockTab) {
      case 0: // Layout (1000+ categorized)
        final layouts = LayoutCatalog.forPhotoCount(
          collage.slots.length,
          category: _layoutCategory,
        );
        return Column(
          children: [
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: LayoutCategory.values.map((cat) {
                  final active = cat == _layoutCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.label, style: const TextStyle(fontSize: 11)),
                      selected: active,
                      onSelected: (_) => setState(() => _layoutCategory = cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: layouts.length,
                itemBuilder: (context, idx) {
                  final l = layouts[idx];
                  final active = l.id == collage.layout.id;
                  return GestureDetector(
                    onTap: () {
                      if (l.isPro && !context.read<AppState>().isPro) {
                        showProPaywallSheet(context);
                        return;
                      }
                      collage.setLayout(l);
                    },
                    child: Container(
                      width: 66,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active
                              ? AppColors.electricBlue
                              : AppColors.lightBorder,
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.grid_view_rounded,
                                    size: 24,
                                    color: active
                                        ? AppColors.electricBlue
                                        : null),
                                const SizedBox(height: 4),
                                Text(
                                  l.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                          if (l.isPro)
                            const Positioned(
                              top: 0,
                              right: 0,
                              child: ProCrownBadge(mini: true),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );

      case 1: // Ratio
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          itemCount: AppConstants.aspectRatios.length,
          itemBuilder: (context, idx) {
            final r = AppConstants.aspectRatios[idx];
            final active = r.id == collage.aspectRatioId;
            return GestureDetector(
              onTap: () => collage.setAspectRatio(r.id),
              child: Container(
                width: 72,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.electricBlue.withValues(alpha: 0.14)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        active ? AppColors.electricBlue : AppColors.lightBorder,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(r.icon,
                        size: 22,
                        color: active ? AppColors.electricBlue : null),
                    const SizedBox(height: 6),
                    Text(
                      r.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );

      case 2: // Margin & Corner
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _MiniSlider(
                label: 'Outer',
                value: collage.outerMargin,
                max: 32,
                onChanged: (v) => collage.setMargins(outer: v),
              ),
              _MiniSlider(
                label: 'Spacing',
                value: collage.innerSpacing,
                max: 24,
                onChanged: (v) => collage.setMargins(inner: v),
              ),
              _MiniSlider(
                label: 'Corner',
                value: collage.cornerRadius,
                max: 32,
                onChanged: (v) => collage.setMargins(radius: v),
              ),
            ],
          ),
        );

      case 3: // Border & Background
        const colors = [
          Colors.white,
          Color(0xFF0F1115),
          Color(0xFFFEE2E2),
          Color(0xFFDBEAFE),
          Color(0xFFEDE9FE),
          Color(0xFFFEF3C7),
        ];
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          children: [
            ActionChip(
              avatar: const Icon(Icons.blur_on_rounded, size: 18),
              label: const Text('Blur BG'),
              onPressed: () =>
                  collage.setBackground(blur: !collage.blurBackground),
            ),
            const SizedBox(width: 10),
            ActionChip(
              avatar: const Icon(Icons.gradient_rounded, size: 18),
              label: const Text('Neon Grad'),
              onPressed: () =>
                  collage.setBackground(gradient: AppColors.logoGradient),
            ),
            const SizedBox(width: 10),
            ...colors.map((c) => GestureDetector(
                  onTap: () => collage.setBackground(color: c),
                  child: Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.lightBorder, width: 2),
                    ),
                  ),
                )),
          ],
        );

      case 4: // Frames
        const frames = [
          ('none', 'None'),
          ('love', 'Love'),
          ('polaroid', 'Polaroid'),
          ('film', 'Film Strip'),
          ('holiday', 'Holiday'),
        ];
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
          itemCount: frames.length,
          itemBuilder: (context, idx) {
            final (id, label) = frames[idx];
            final active = collage.frameId == id;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ChoiceChip(
                label: Text(label),
                selected: active,
                onSelected: (_) => collage.setFrame(id),
              ),
            );
          },
        );

      default: // Filter, Sticker, Text, Doodle
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ToolActionBtn(
              icon: Icons.text_fields_rounded,
              label: 'Text',
              onTap: _addTextDialog,
            ),
            _ToolActionBtn(
              icon: Icons.emoji_emotions_outlined,
              label: 'Sticker',
              onTap: _addStickerSheet,
            ),
            _ToolActionBtn(
              icon: Icons.brush_rounded,
              label: _doodleMode ? 'Drawing ON' : 'Doodle',
              active: _doodleMode,
              onTap: () => setState(() => _doodleMode = !_doodleMode),
            ),
            _ToolActionBtn(
              icon: Icons.auto_fix_high_rounded,
              label: 'Edit PRO',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PhotoEditorScreen()),
                );
              },
            ),
          ],
        );
    }
  }
}

class _SelectedCellToolbar extends StatelessWidget {
  final int index;
  final PhotoSlot slot;

  const _SelectedCellToolbar({required this.index, required this.slot});

  @override
  Widget build(BuildContext context) {
    final collage = context.read<CollageState>();
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      color: AppColors.electricBlue.withValues(alpha: 0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            tooltip: 'Zoom In',
            icon: const Icon(Icons.zoom_in_rounded, size: 20),
            onPressed: () => collage.updateSlot(
              index,
              slot.copyWith(scale: (slot.scale + 0.15).clamp(0.5, 3.0)),
            ),
          ),
          IconButton(
            tooltip: 'Rotate 90°',
            icon: const Icon(Icons.rotate_right_rounded, size: 20),
            onPressed: () => collage.updateSlot(
              index,
              slot.copyWith(rotation: slot.rotation + 1.5708),
            ),
          ),
          IconButton(
            tooltip: 'Flip Horizontal',
            icon: const Icon(Icons.flip_rounded, size: 20),
            onPressed: () => collage.updateSlot(
              index,
              slot.copyWith(flipH: !slot.flipH),
            ),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PhotoEditorScreen()),
              );
            },
            icon: const Icon(Icons.tune_rounded, size: 16),
            label: const Text('Edit Cell'),
          ),
        ],
      ),
    );
  }
}

class _MiniSlider extends StatelessWidget {
  final String label;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;

  const _MiniSlider({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: value.clamp(0, max),
              min: 0,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 28,
          child: Text('${value.round()}', style: const TextStyle(fontSize: 11)),
        ),
      ],
    );
  }
}

class _ToolActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _ToolActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? AppColors.coralRed : null),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? AppColors.coralRed : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoodlePainter extends CustomPainter {
  final List<DoodleStroke> strokes;
  final List<Offset> activePoints;
  final Color activeColor;

  _DoodlePainter({
    required this.strokes,
    required this.activePoints,
    required this.activeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in strokes) {
      _drawStroke(canvas, s.points, s.color, s.width);
    }
    if (activePoints.isNotEmpty) {
      _drawStroke(canvas, activePoints, activeColor, 5);
    }
  }

  void _drawStroke(Canvas canvas, List<Offset> pts, Color color, double width) {
    if (pts.length < 2) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DoodlePainter oldDelegate) => true;
}
