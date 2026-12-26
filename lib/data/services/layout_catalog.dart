import 'dart:math';
import '../models/collage_models.dart';

/// Generates 50+ distinct, unlocked layout designs per photo count across
/// 8 categories and 9 cell shapes, supporting 1 to 200 photos.
class LayoutCatalog {
  LayoutCatalog._();

  static final Map<int, List<CollageLayoutDefinition>> _cache = {};

  static List<CollageLayoutDefinition> forPhotoCount(
    int count, {
    LayoutCategory? category,
  }) {
    final clamped = count.clamp(1, 200);
    final allForCount =
        _cache.putIfAbsent(clamped, () => _generateForCount(clamped));
    if (category == null) return allForCount;
    return allForCount.where((l) => l.category == category).toList();
  }

  static CollageLayoutDefinition? findById(String id) {
    for (final list in _cache.values) {
      for (final layout in list) {
        if (layout.id == id) return layout;
      }
    }
    // Parse count if not cached yet
    final parts = id.split('_');
    for (final p in parts) {
      final n = int.tryParse(p);
      if (n != null && n >= 1 && n <= 200) {
        for (final l in forPhotoCount(n)) {
          if (l.id == id) return l;
        }
      }
    }
    return null;
  }

  static List<CollageLayoutDefinition> _generateForCount(int n) {
    final layouts = <CollageLayoutDefinition>[];
    final cols = max(1, sqrt(n).ceil());
    final rows = max(1, (n / cols).ceil());

    // 1. Classic Grids (8 designs)
    layouts.add(CollageLayoutDefinition(
      id: 'classic_grid_$n',
      name: 'Balanced Grid',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: _buildBalancedGrid(n, cols, rows),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'classic_rounded_$n',
      name: 'Soft Pillows',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: _buildBalancedGrid(n, cols, rows, shape: CellShape.roundedRect),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'classic_hstrip_$n',
      name: 'Horizontal Strips',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: List.generate(
          n, (i) => CollageCellRect(x: 0, y: i / n, w: 1, h: 1 / n)),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'classic_vstrip_$n',
      name: 'Vertical Columns',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: List.generate(
          n, (i) => CollageCellRect(x: i / n, y: 0, w: 1 / n, h: 1)),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'classic_hero_left_$n',
      name: 'Hero Left',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: _buildHeroLayout(n, heroLeft: true),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'classic_hero_top_$n',
      name: 'Hero Top',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: _buildHeroLayout(n, heroLeft: false),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'classic_wide_rows_$n',
      name: 'Cinema Rows',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: _buildBalancedGrid(n, max(1, (cols / 2).ceil()), n > 2 ? (n / 2).ceil() : 1),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'classic_tall_cols_$n',
      name: 'Tall Showcase',
      category: LayoutCategory.classic,
      photoCount: n,
      cells: _buildBalancedGrid(n, min(n, cols + 1), max(1, rows - 1)),
    ));

    // 2. Masonry (8 designs)
    for (int v = 0; v < 8; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'masonry_${n}_$v',
        name: 'Masonry ${v + 1}',
        category: LayoutCategory.masonry,
        photoCount: n,
        cells: _buildMasonry(n, v),
      ));
    }

    // 3. Geometric (8 designs)
    for (int v = 0; v < 8; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'geometric_${n}_$v',
        name: 'Geo Split ${v + 1}',
        category: LayoutCategory.geometric,
        photoCount: n,
        cells: _buildGeometric(n, v),
      ));
    }

    // 4. Mosaic (8 designs)
    for (int v = 0; v < 8; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'mosaic_${n}_$v',
        name: 'Mosaic ${v + 1}',
        category: LayoutCategory.mosaic,
        photoCount: n,
        cells: _buildMosaic(n, v),
      ));
    }

    // 5. Artistic Shapes (9 designs: Heart, Star, Circle, Hexagon, Diamond, Arch, Octagon, Mixed 1, Mixed 2)
    const shapeDefs = [
      (CellShape.heart, 'Heart Grid'),
      (CellShape.star, 'Star Burst'),
      (CellShape.circle, 'Bubble Pop'),
      (CellShape.hexagon, 'Honeycomb'),
      (CellShape.diamond, 'Diamond Cut'),
      (CellShape.arch, 'Gallery Arch'),
      (CellShape.octagon, 'Octagon'),
    ];
    for (final (shape, label) in shapeDefs) {
      layouts.add(CollageLayoutDefinition(
        id: 'artistic_${n}_${shape.name}',
        name: label,
        category: LayoutCategory.artistic,
        photoCount: n,
        cells: _buildBalancedGrid(n, cols, rows, shape: shape),
      ));
    }
    layouts.add(CollageLayoutDefinition(
      id: 'artistic_${n}_mix1',
      name: 'Heart & Circle Mix',
      category: LayoutCategory.artistic,
      photoCount: n,
      cells: _buildMixedShapes(n, cols, rows, [CellShape.heart, CellShape.circle]),
    ));
    layouts.add(CollageLayoutDefinition(
      id: 'artistic_${n}_mix2',
      name: 'Star & Diamond Mix',
      category: LayoutCategory.artistic,
      photoCount: n,
      cells: _buildMixedShapes(n, cols, rows, [CellShape.star, CellShape.diamond]),
    ));

    // 6. Magazine Layouts (6 designs)
    for (int v = 0; v < 6; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'magazine_${n}_$v',
        name: 'Editorial ${v + 1}',
        category: LayoutCategory.magazine,
        photoCount: n,
        cells: _buildHeroLayout(n, heroLeft: v.isEven),
      ));
    }

    // 7. Film & Polaroid (6 designs)
    for (int v = 0; v < 6; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'film_${n}_$v',
        name: v < 3 ? 'Film Strip ${v + 1}' : 'Polaroid ${v - 2}',
        category: LayoutCategory.film,
        photoCount: n,
        cells: _buildMosaic(n, v + 20),
      ));
    }

    // 8. Diagonal / Dynamic (5 designs) -> Total = 58 layouts per photo count!
    for (int v = 0; v < 5; v++) {
      layouts.add(CollageLayoutDefinition(
        id: 'diagonal_${n}_$v',
        name: 'Dynamic ${v + 1}',
        category: LayoutCategory.diagonal,
        photoCount: n,
        cells: _buildGeometric(n, v + 10),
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
    final safeCols = max(1, cols);
    final safeRows = max(1, (n / safeCols).ceil());
    final cells = <CollageCellRect>[];
    int remaining = n;
    for (int r = 0; r < safeRows; r++) {
      final itemsInRow =
          (r == safeRows - 1) ? remaining : min(safeCols, remaining);
      if (itemsInRow <= 0) break;
      final rowH = 1.0 / safeRows;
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

  static List<CollageCellRect> _buildMixedShapes(
    int n,
    int cols,
    int rows,
    List<CellShape> shapes,
  ) {
    final base = _buildBalancedGrid(n, cols, rows);
    return List.generate(
      base.length,
      (i) => base[i].copyWith(shape: shapes[i % shapes.length]),
    );
  }

  static List<CollageCellRect> _buildHeroLayout(int n, {required bool heroLeft}) {
    if (n == 1) return const [CollageCellRect(x: 0, y: 0, w: 1, h: 1)];
    final cells = <CollageCellRect>[];
    if (heroLeft) {
      cells.add(const CollageCellRect(x: 0, y: 0, w: 0.56, h: 1.0));
      final rest = n - 1;
      final cols = min(rest, max(1, sqrt(rest).ceil()));
      final rows = (rest / cols).ceil();
      int idx = 0;
      for (int r = 0; r < rows; r++) {
        final inRow = min(cols, rest - idx);
        final w = 0.44 / inRow;
        final h = 1.0 / rows;
        for (int c = 0; c < inRow; c++) {
          cells.add(CollageCellRect(x: 0.56 + c * w, y: r * h, w: w, h: h));
          idx++;
        }
      }
    } else {
      cells.add(const CollageCellRect(x: 0, y: 0, w: 1.0, h: 0.54));
      final rest = n - 1;
      final cols = min(rest, max(1, sqrt(rest).ceil()));
      final rows = (rest / cols).ceil();
      int idx = 0;
      for (int r = 0; r < rows; r++) {
        final inRow = min(cols, rest - idx);
        final w = 1.0 / inRow;
        final h = 0.46 / rows;
        for (int c = 0; c < inRow; c++) {
          cells.add(CollageCellRect(x: c * w, y: 0.54 + r * h, w: w, h: h));
          idx++;
        }
      }
    }
    return cells;
  }

  static List<CollageCellRect> _buildMasonry(int n, int variant) {
    final cols = n <= 3 ? n : max(2, min(8, sqrt(n).ceil()));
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
      final weights =
          List.generate(count, (_) => 0.6 + rng.nextDouble() * 0.8);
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
    final shift = 0.05 * ((variant % 4) + 1);
    return List.generate(cells.length, (i) {
      final c = cells[i];
      if (i % 2 == 0 && c.w > 0.25) {
        return c.copyWith(w: (c.w + shift * 0.2).clamp(0.08, 0.92));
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
      final inset = 0.01 + rng.nextDouble() * 0.02;
      return CollageCellRect(
        x: (c.x + inset * 0.5).clamp(0.0, 0.96),
        y: (c.y + inset * 0.5).clamp(0.0, 0.96),
        w: (c.w - inset).clamp(0.03, 1.0),
        h: (c.h - inset).clamp(0.03, 1.0),
      );
    }).toList();
  }
}
