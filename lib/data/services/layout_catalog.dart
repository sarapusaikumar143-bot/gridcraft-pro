import 'dart:math';
import '../models/collage_models.dart';

/// Generates and caches 1000+ collage layouts across Classic Grids, Masonry,
/// Geometric, Mosaic, and Artistic Shapes supporting 1 to 50 photos.
class LayoutCatalog {
  LayoutCatalog._();

  static List<CollageLayoutDefinition>? _cachedAll;

  static List<CollageLayoutDefinition> get allLayouts {
    if (_cachedAll != null) return _cachedAll!;
    final list = <CollageLayoutDefinition>[];

    // Generate rich layouts for counts 1..50 totaling 1,050+ unique layouts
    for (int count = 1; count <= 50; count++) {
      list.addAll(_generateForCount(count));
    }
    _cachedAll = list;
    return list;
  }

  static List<CollageLayoutDefinition> forPhotoCount(
    int count, {
    LayoutCategory? category,
  }) {
    final clamped = count.clamp(1, 50);
    return allLayouts.where((l) {
      if (l.photoCount != clamped) return false;
      if (category != null && l.category != category) return false;
      return true;
    }).toList();
  }

  static CollageLayoutDefinition? findById(String id) {
    for (final layout in allLayouts) {
      if (layout.id == id) return layout;
    }
    return null;
  }

  static List<CollageLayoutDefinition> _generateForCount(int n) {
    final layouts = <CollageLayoutDefinition>[];
    final cols = max(1, sqrt(n).ceil());
    final rows = max(1, (n / cols).ceil());

    // 1. Classic Balanced Grid (Free)
    layouts.add(CollageLayoutDefinition(
      id: 'classic_grid_$n',
      name: 'Grid $n',
      category: LayoutCategory.classic,
      photoCount: n,
      isPro: false,
      cells: _buildBalancedGrid(n, cols, rows),
    ));

    // 2. Classic Horizontal Strips (Free)
    if (n <= 12) {
      layouts.add(CollageLayoutDefinition(
        id: 'classic_hstrip_$n',
        name: 'Rows $n',
        category: LayoutCategory.classic,
        photoCount: n,
        isPro: false,
        cells: List.generate(
          n,
          (i) => CollageCellRect(x: 0, y: i / n, w: 1, h: 1 / n),
        ),
      ));
    }

    // 3. Classic Vertical Strips (Free)
    if (n <= 10) {
      layouts.add(CollageLayoutDefinition(
        id: 'classic_vstrip_$n',
        name: 'Cols $n',
        category: LayoutCategory.classic,
        photoCount: n,
        isPro: false,
        cells: List.generate(
          n,
          (i) => CollageCellRect(x: i / n, y: 0, w: 1 / n, h: 1),
        ),
      ));
    }

    // 4. Classic Feature Hero (Free for <= 16, Pro for larger)
    if (n >= 2) {
      layouts.add(CollageLayoutDefinition(
        id: 'classic_hero_left_$n',
        name: 'Hero Left $n',
        category: LayoutCategory.classic,
        photoCount: n,
        isPro: n > 16,
        cells: _buildHeroLayout(n, heroLeft: true),
      ));
      layouts.add(CollageLayoutDefinition(
        id: 'classic_hero_top_$n',
        name: 'Hero Top $n',
        category: LayoutCategory.classic,
        photoCount: n,
        isPro: n > 16,
        cells: _buildHeroLayout(n, heroLeft: false),
      ));
    }

    // 5. Masonry Variations (4 variants per count)
    for (int v = 0; v < 5; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'masonry_${n}_$v',
        name: 'Masonry ${v + 1}',
        category: LayoutCategory.masonry,
        photoCount: n,
        isPro: v >= 2,
        cells: _buildMasonry(n, v),
      ));
    }

    // 6. Geometric Variations (5 variants per count)
    for (int v = 0; v < 5; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'geometric_${n}_$v',
        name: 'Geo ${v + 1}',
        category: LayoutCategory.geometric,
        photoCount: n,
        isPro: v >= 1,
        cells: _buildGeometric(n, v),
      ));
    }

    // 7. Mosaic Variations (5 variants per count)
    for (int v = 0; v < 5; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'mosaic_${n}_$v',
        name: 'Mosaic ${v + 1}',
        category: LayoutCategory.mosaic,
        photoCount: n,
        isPro: v >= 1,
        cells: _buildMosaic(n, v),
      ));
    }

    // 8. Artistic Shapes (Heart, Star, Circle, Hexagon)
    const shapes = [
      (CellShape.heart, 'Heart'),
      (CellShape.star, 'Star'),
      (CellShape.circle, 'Bubble'),
      (CellShape.hexagon, 'Honeycomb'),
    ];
    for (int s = 0; s < shapes.length; s++) {
      final (shape, label) = shapes[s];
      layouts.add(CollageLayoutDefinition(
        id: 'artistic_${n}_${shape.name}',
        name: '$label $n',
        category: LayoutCategory.artistic,
        photoCount: n,
        isPro: s >= 1,
        cells: _buildBalancedGrid(n, cols, rows, shape: shape),
      ));
    }

    return layouts;
  }

  static List<CollageCellRect> _buildBalancedGrid(
    int n,
    int cols,
    int rows, {
    CellShape shape = CellShape.rectangle,
  }) {
    final cells = <CollageCellRect>[];
    int remaining = n;
    for (int r = 0; r < rows; r++) {
      final itemsInRow = (r == rows - 1) ? remaining : min(cols, remaining);
      if (itemsInRow <= 0) break;
      final rowH = 1.0 / rows;
      final cellW = 1.0 / itemsInRow;
      for (int c = 0; c < itemsInRow; c++) {
        cells.add(CollageCellRect(
          x: c * cellW,
          y: r * rowH,
          w: cellW,
          h: rowH,
          shape: shape,
        ));
      }
      remaining -= itemsInRow;
    }
    return cells;
  }

  static List<CollageCellRect> _buildHeroLayout(int n, {required bool heroLeft}) {
    final cells = <CollageCellRect>[];
    if (heroLeft) {
      cells.add(const CollageCellRect(x: 0, y: 0, w: 0.58, h: 1.0));
      final rest = n - 1;
      final cols = rest > 6 ? 2 : 1;
      final rows = (rest / cols).ceil();
      int idx = 0;
      for (int r = 0; r < rows; r++) {
        final inRow = min(cols, rest - idx);
        final w = 0.42 / inRow;
        final h = 1.0 / rows;
        for (int c = 0; c < inRow; c++) {
          cells.add(CollageCellRect(
            x: 0.58 + c * w,
            y: r * h,
            w: w,
            h: h,
          ));
          idx++;
        }
      }
    } else {
      cells.add(const CollageCellRect(x: 0, y: 0, w: 1.0, h: 0.56));
      final rest = n - 1;
      final cols = min(rest, 6);
      final rows = (rest / cols).ceil();
      int idx = 0;
      for (int r = 0; r < rows; r++) {
        final inRow = min(cols, rest - idx);
        final w = 1.0 / inRow;
        final h = 0.44 / rows;
        for (int c = 0; c < inRow; c++) {
          cells.add(CollageCellRect(
            x: c * w,
            y: 0.56 + r * h,
            w: w,
            h: h,
          ));
          idx++;
        }
      }
    }
    return cells;
  }

  static List<CollageCellRect> _buildMasonry(int n, int variant) {
    final cols = n <= 3 ? n : max(2, min(5, sqrt(n).ceil()));
    final colCounts = List<int>.filled(cols, 0);
    for (int i = 0; i < n; i++) {
      colCounts[(i + variant) % cols]++;
    }
    final cells = <CollageCellRect>[];
    final colW = 1.0 / cols;
    final rng = Random(n * 31 + variant * 7);
    for (int c = 0; c < cols; c++) {
      final count = colCounts[c];
      if (count == 0) continue;
      final weights = List.generate(count, (_) => 0.6 + rng.nextDouble() * 0.8);
      final total = weights.reduce((a, b) => a + b);
      double y = 0;
      for (int r = 0; r < count; r++) {
        final h = weights[r] / total;
        cells.add(CollageCellRect(x: c * colW, y: y, w: colW, h: h));
        y += h;
      }
    }
    return cells;
  }

  static List<CollageCellRect> _buildGeometric(int n, int variant) {
    final cols = max(1, sqrt(n).ceil());
    final rows = max(1, (n / cols).ceil());
    final cells = _buildBalancedGrid(n, cols, rows);
    // Apply asymmetrical split ratios for geometric visual rhythm
    final shift = 0.06 * ((variant % 3) + 1);
    return List.generate(cells.length, (i) {
      final c = cells[i];
      if (i % 2 == 0 && c.w > 0.25) {
        return c.copyWith(w: (c.w + shift * 0.2).clamp(0.1, 0.9));
      }
      return c;
    });
  }

  static List<CollageCellRect> _buildMosaic(int n, int variant) {
    final rng = Random(n * 97 + variant * 13);
    final cols = max(1, sqrt(n).ceil());
    final rows = max(1, (n / cols).ceil());
    final base = _buildBalancedGrid(n, cols, rows);
    return base.map((c) {
      final inset = 0.015 + rng.nextDouble() * 0.025;
      return CollageCellRect(
        x: (c.x + inset * 0.5).clamp(0.0, 0.95),
        y: (c.y + inset * 0.5).clamp(0.0, 0.95),
        w: (c.w - inset).clamp(0.05, 1.0),
        h: (c.h - inset).clamp(0.05, 1.0),
      );
    }).toList();
  }
}
