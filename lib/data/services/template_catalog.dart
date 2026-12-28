import 'package:flutter/material.dart';
import '../models/collage_models.dart';
import 'layout_catalog.dart';

class CollageTemplate {
  final String id;
  final String title;
  final String category;
  final int photoCount;
  final String layoutId;
  final String aspectRatioId;
  final Color backgroundColor;
  final List<Color> cellPalette;
  final double outerMargin;
  final double innerSpacing;
  final double cornerRadius;
  final String frameId;

  const CollageTemplate({
    required this.id,
    required this.title,
    required this.category,
    required this.photoCount,
    required this.layoutId,
    required this.aspectRatioId,
    required this.backgroundColor,
    required this.cellPalette,
    this.outerMargin = 10,
    this.innerSpacing = 6,
    this.cornerRadius = 10,
    this.frameId = 'none',
  });
}

class TemplateCatalog {
  TemplateCatalog._();

  static const List<String> categories = [
    'All',
    'Holiday',
    'Wedding',
    'Baby',
    'IG Carousel',
    'Before & After',
    'Magazine',
    'Neon & Aesthetic',
  ];

  static List<CollageTemplate>? _cached;

  static List<CollageTemplate> get allTemplates {
    if (_cached != null) return _cached!;
    final list = <CollageTemplate>[];

    const palettes = [
      [Color(0xFFEF4444), Color(0xFFF97316), Color(0xFFFBBF24), Color(0xFFFDA4AF)],
      [Color(0xFFEC4899), Color(0xFFF472B6), Color(0xFFFCE7F3), Color(0xFF8B5CF6)],
      [Color(0xFF38BDF8), Color(0xFF60A5FA), Color(0xFFA7F3D0), Color(0xFFFDE68A)],
      [Color(0xFF10B981), Color(0xFF06B6D4), Color(0xFF2563EB), Color(0xFF818CF8)],
      [Color(0xFF8B5CF6), Color(0xFF6366F1), Color(0xFFEC4899), Color(0xFF0EA5E9)],
      [Color(0xFF1E293B), Color(0xFF475569), Color(0xFFF59E0B), Color(0xFFE2E8F0)],
      [Color(0xFFF43F5E), Color(0xFFFB7185), Color(0xFFFB923C), Color(0xFFFACC15)],
    ];

    const ratios = ['ig_1_1', 'ig_4_5', 'story_9_16', '3_4', '4_3', '2_3'];
    const frames = ['none', 'love', 'polaroid', 'film', 'holiday'];
    const bgs = [
      Colors.white,
      Color(0xFF0F1115),
      Color(0xFFFFF1F2),
      Color(0xFFEFF6FF),
      Color(0xFFF5F3FF),
      Color(0xFFFEFCE8),
    ];

    final realCategories = categories.where((c) => c != 'All').toList();

    // Generate 126 rich templates (18 per category across 7 categories)
    int counter = 1;
    for (int catIdx = 0; catIdx < realCategories.length; catIdx++) {
      final cat = realCategories[catIdx];
      for (int v = 0; v < 18; v++) {
        final photoCount = cat == 'Before & After'
            ? (v % 3 == 0 ? 2 : (v % 3 == 1 ? 4 : 6))
            : [2, 3, 4, 5, 6, 8, 9, 12, 16, 20, 25, 30, 36, 40, 50, 64, 100, 12][v];
        final availableLayouts = LayoutCatalog.forPhotoCount(photoCount);
        final chosenLayout = availableLayouts[(v * 3 + catIdx) % availableLayouts.length];

        list.add(CollageTemplate(
          id: 'tmpl_$counter',
          title: '$cat ${_templateSuffix(v)}',
          category: cat,
          photoCount: photoCount,
          layoutId: chosenLayout.id,
          aspectRatioId: ratios[(catIdx + v) % ratios.length],
          backgroundColor: bgs[(catIdx + v) % bgs.length],
          cellPalette: palettes[(catIdx + v) % palettes.length],
          outerMargin: (6 + (v % 4) * 4).toDouble(),
          innerSpacing: (4 + (v % 3) * 3).toDouble(),
          cornerRadius: chosenLayout.category == LayoutCategory.artistic ? 14 : (4 + (v % 5) * 4).toDouble(),
          frameId: frames[(catIdx + v) % frames.length],
        ));
        counter++;
      }
    }

    _cached = list;
    return list;
  }

  static List<CollageTemplate> byCategory(String category, {String query = ''}) {
    final q = query.trim().toLowerCase();
    return allTemplates.where((t) {
      if (category != 'All' && t.category != category) return false;
      if (q.isNotEmpty && !t.title.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  static String _templateSuffix(int v) {
    const names = [
      'Classic',
      'Story',
      'Editorial',
      'Minimal',
      'Mosaic',
      'Polaroid',
      'Heart Cut',
      'Starburst',
      'Film Strip',
      'Grid Pro',
      'Spotlight',
      'Gallery',
      'Vibe',
      'Aura',
      'Prism',
      'Mega Wall',
      'Studio',
      'Showcase',
    ];
    return names[v % names.length];
  }
}
