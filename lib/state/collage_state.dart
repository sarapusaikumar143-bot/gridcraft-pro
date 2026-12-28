import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/models/collage_models.dart';
import '../data/services/layout_catalog.dart';
import '../data/services/template_catalog.dart';

class _CollageSnapshot {
  final String layoutId;
  final List<PhotoSlot> slots;
  final List<CollageCellRect> customCells;
  final double outerMargin;
  final double innerSpacing;
  final double cornerRadius;
  final Color backgroundColor;
  final String aspectRatioId;

  _CollageSnapshot({
    required this.layoutId,
    required this.slots,
    required this.customCells,
    required this.outerMargin,
    required this.innerSpacing,
    required this.cornerRadius,
    required this.backgroundColor,
    required this.aspectRatioId,
  });
}

class CollageState extends ChangeNotifier {
  late CollageLayoutDefinition _layout;
  List<CollageCellRect> _cells = [];
  List<PhotoSlot> _slots = [];
  int? _selectedSlotIndex;

  String _aspectRatioId = 'ig_1_1';
  double _outerMargin = 12;
  double _innerSpacing = 8;
  double _cornerRadius = 12;
  Color _backgroundColor = Colors.white;
  Gradient? _backgroundGradient;
  bool _blurBackground = false;
  String _frameId = 'none';

  final List<TextOverlayItem> _textLayers = [];
  final List<StickerOverlayItem> _stickerLayers = [];
  final List<DoodleStroke> _doodleStrokes = [];

  final List<_CollageSnapshot> _undoStack = [];
  final List<_CollageSnapshot> _redoStack = [];

  CollageState() {
    loadWithSamplePhotos(4);
  }

  CollageLayoutDefinition get layout => _layout;
  List<CollageCellRect> get cells => List.unmodifiable(_cells);
  List<PhotoSlot> get slots => List.unmodifiable(_slots);
  int? get selectedSlotIndex => _selectedSlotIndex;
  String get aspectRatioId => _aspectRatioId;
  double get aspectRatioValue {
    return AppConstants.aspectRatios
        .firstWhere(
          (r) => r.id == _aspectRatioId,
          orElse: () => AppConstants.aspectRatios[1],
        )
        .ratio;
  }

  double get outerMargin => _outerMargin;
  double get innerSpacing => _innerSpacing;
  double get cornerRadius => _cornerRadius;
  Color get backgroundColor => _backgroundColor;
  Gradient? get backgroundGradient => _backgroundGradient;
  bool get blurBackground => _blurBackground;
  String get frameId => _frameId;
  List<TextOverlayItem> get textLayers => List.unmodifiable(_textLayers);
  List<StickerOverlayItem> get stickerLayers => List.unmodifiable(_stickerLayers);
  List<DoodleStroke> get doodleStrokes => List.unmodifiable(_doodleStrokes);
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  static const _palette = [
    Color(0xFF38BDF8),
    Color(0xFF818CF8),
    Color(0xFFF472B6),
    Color(0xFFFB923C),
    Color(0xFF34D399),
    Color(0xFFA78BFA),
    Color(0xFFFBBF24),
    Color(0xFF60A5FA),
  ];

  void loadWithSamplePhotos(int count, {List<String?>? filePaths}) {
    final n = count.clamp(1, AppConstants.maxCollagePhotos);
    final layouts = LayoutCatalog.forPhotoCount(n);
    _layout = layouts.first;
    _cells = List.of(_layout.cells);
    _slots = List.generate(n, (i) {
      final rawPath =
          (filePaths != null && i < filePaths.length) ? filePaths[i] : null;
      final path = (rawPath != null && rawPath.isNotEmpty) ? rawPath : null;
      return PhotoSlot(
        id: 'slot_$i',
        filePath: path,
        fallbackColor: _palette[i % _palette.length],
        label: 'Photo ${i + 1}',
      );
    });
    _selectedSlotIndex = null;
    _aspectRatioId = 'ig_1_1';
    _outerMargin = 12;
    _innerSpacing = 8;
    _cornerRadius = 12;
    _backgroundColor = Colors.white;
    _backgroundGradient = null;
    _blurBackground = false;
    _frameId = 'none';
    _textLayers.clear();
    _stickerLayers.clear();
    _doodleStrokes.clear();
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();
  }

  void loadFromDraft(CollageDraft draft) {
    final found = LayoutCatalog.findById(draft.layoutId) ??
        LayoutCatalog.forPhotoCount(draft.photoCount).first;
    _layout = found;
    _cells = List.of(found.cells);
    _slots = draft.decodeSlots();
    _aspectRatioId = draft.aspectRatioId;
    _outerMargin = draft.outerMargin;
    _innerSpacing = draft.innerSpacing;
    _cornerRadius = draft.cornerRadius;
    _backgroundColor = Color(draft.backgroundColorValue);
    _backgroundGradient = null;
    _blurBackground = false;
    _frameId = 'none';
    _textLayers.clear();
    _stickerLayers.clear();
    _doodleStrokes.clear();
    _selectedSlotIndex = null;
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();
  }

  CollageDraft toDraft({required String id, required String title}) {
    return CollageDraft(
      id: id,
      title: title,
      updatedAt: DateTime.now(),
      photoCount: _slots.length,
      layoutId: _layout.id,
      aspectRatioId: _aspectRatioId,
      outerMargin: _outerMargin,
      innerSpacing: _innerSpacing,
      cornerRadius: _cornerRadius,
      backgroundColorValue: _backgroundColor.toARGB32(),
      slotsJson: jsonEncode(_slots.map((s) => s.toJson()).toList()),
    );
  }

  void _pushUndo() {
    _undoStack.add(_CollageSnapshot(
      layoutId: _layout.id,
      slots: List.of(_slots),
      customCells: List.of(_cells),
      outerMargin: _outerMargin,
      innerSpacing: _innerSpacing,
      cornerRadius: _cornerRadius,
      backgroundColor: _backgroundColor,
      aspectRatioId: _aspectRatioId,
    ));
    if (_undoStack.length > 30) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_CollageSnapshot(
      layoutId: _layout.id,
      slots: List.of(_slots),
      customCells: List.of(_cells),
      outerMargin: _outerMargin,
      innerSpacing: _innerSpacing,
      cornerRadius: _cornerRadius,
      backgroundColor: _backgroundColor,
      aspectRatioId: _aspectRatioId,
    ));
    final snap = _undoStack.removeLast();
    _layout = LayoutCatalog.findById(snap.layoutId) ?? _layout;
    _slots = snap.slots;
    _cells = snap.customCells;
    _outerMargin = snap.outerMargin;
    _innerSpacing = snap.innerSpacing;
    _cornerRadius = snap.cornerRadius;
    _backgroundColor = snap.backgroundColor;
    _aspectRatioId = snap.aspectRatioId;
    notifyListeners();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_CollageSnapshot(
      layoutId: _layout.id,
      slots: List.of(_slots),
      customCells: List.of(_cells),
      outerMargin: _outerMargin,
      innerSpacing: _innerSpacing,
      cornerRadius: _cornerRadius,
      backgroundColor: _backgroundColor,
      aspectRatioId: _aspectRatioId,
    ));
    final snap = _redoStack.removeLast();
    _layout = LayoutCatalog.findById(snap.layoutId) ?? _layout;
    _slots = snap.slots;
    _cells = snap.customCells;
    _outerMargin = snap.outerMargin;
    _innerSpacing = snap.innerSpacing;
    _cornerRadius = snap.cornerRadius;
    _backgroundColor = snap.backgroundColor;
    _aspectRatioId = snap.aspectRatioId;
    notifyListeners();
  }

  void selectSlot(int? index) {
    _selectedSlotIndex = index;
    notifyListeners();
  }

  void setLayout(CollageLayoutDefinition newLayout) {
    _pushUndo();
    _layout = newLayout;
    _cells = List.of(newLayout.cells);
    notifyListeners();
  }

  void setAspectRatio(String id) {
    _pushUndo();
    _aspectRatioId = id;
    notifyListeners();
  }

  void setMargins({double? outer, double? inner, double? radius}) {
    _outerMargin = outer ?? _outerMargin;
    _innerSpacing = inner ?? _innerSpacing;
    _cornerRadius = radius ?? _cornerRadius;
    notifyListeners();
  }

  void setBackground({Color? color, Gradient? gradient, bool? blur}) {
    _pushUndo();
    if (color != null) {
      _backgroundColor = color;
      _backgroundGradient = null;
    }
    if (gradient != null) {
      _backgroundGradient = gradient;
    }
    if (blur != null) {
      _blurBackground = blur;
    }
    notifyListeners();
  }

  void setFrame(String frameId) {
    _frameId = frameId;
    notifyListeners();
  }

  void swapSlots(int fromIndex, int toIndex) {
    if (fromIndex == toIndex) return;
    if (fromIndex < 0 || toIndex < 0) return;
    if (fromIndex >= _slots.length || toIndex >= _slots.length) return;
    _pushUndo();
    final temp = _slots[fromIndex];
    _slots[fromIndex] = _slots[toIndex];
    _slots[toIndex] = temp;
    _selectedSlotIndex = toIndex;
    notifyListeners();
  }

  void updateSlot(int index, PhotoSlot updated) {
    if (index < 0 || index >= _slots.length) return;
    _slots[index] = updated;
    notifyListeners();
  }

  void resizeCellPair(int index, double dxNormalized, double dyNormalized) {
    if (index < 0 || index >= _cells.length) return;
    final cell = _cells[index];
    final newW = (cell.w + dxNormalized).clamp(0.15, 0.90);
    final newH = (cell.h + dyNormalized).clamp(0.15, 0.90);
    _cells[index] = cell.copyWith(w: newW, h: newH);
    notifyListeners();
  }

  void addTextLayer(TextOverlayItem item) {
    _textLayers.add(item);
    notifyListeners();
  }

  void updateTextPosition(String id, Offset position) {
    final idx = _textLayers.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _textLayers[idx] = _textLayers[idx].copyWith(position: position);
      notifyListeners();
    }
  }

  void addStickerLayer(StickerOverlayItem item) {
    _stickerLayers.add(item);
    notifyListeners();
  }

  void updateStickerPosition(String id, Offset position) {
    final idx = _stickerLayers.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _stickerLayers[idx] = _stickerLayers[idx].copyWith(position: position);
      notifyListeners();
    }
  }

  void loadTemplate(CollageTemplate template) {
    final found = LayoutCatalog.findById(template.layoutId) ??
        LayoutCatalog.forPhotoCount(template.photoCount).first;
    _layout = found;
    _cells = List.of(found.cells);
    _slots = List.generate(template.photoCount, (i) {
      return PhotoSlot(
        id: 'slot_$i',
        fallbackColor:
            template.cellPalette[i % template.cellPalette.length],
        label: 'Photo ${i + 1}',
      );
    });
    _aspectRatioId = template.aspectRatioId;
    _outerMargin = template.outerMargin;
    _innerSpacing = template.innerSpacing;
    _cornerRadius = template.cornerRadius;
    _backgroundColor = template.backgroundColor;
    _backgroundGradient = null;
    _blurBackground = false;
    _frameId = template.frameId;
    _textLayers.clear();
    _stickerLayers.clear();
    _doodleStrokes.clear();
    _selectedSlotIndex = null;
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();
  }

  void shuffleSlots() {
    if (_slots.length < 2) return;
    _pushUndo();
    _slots.shuffle();
    notifyListeners();
  }

  void removeTextLayer(String id) {
    _textLayers.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void removeStickerLayer(String id) {
    _stickerLayers.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void addDoodleStroke(DoodleStroke stroke) {
    _doodleStrokes.add(stroke);
    notifyListeners();
  }

  void clearDoodles() {
    _doodleStrokes.clear();
    notifyListeners();
  }
}
