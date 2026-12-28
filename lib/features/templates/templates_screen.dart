import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/shape_clipper.dart';
import '../../data/services/layout_catalog.dart';
import '../../data/services/template_catalog.dart';
import '../../state/collage_state.dart';
import '../collage/collage_studio_screen.dart';

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final templates = TemplateCatalog.byCategory(
      _selectedCategory,
      query: _searchQuery,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Templates (${TemplateCatalog.allTemplates.length}+)'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search 120+ collage templates...',
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: TemplateCatalog.categories.length,
              itemBuilder: (context, idx) {
                final cat = TemplateCatalog.categories[idx];
                final active = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: active,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: templates.length,
              itemBuilder: (context, idx) {
                final t = templates[idx];
                return GestureDetector(
                  onTap: () {
                    context.read<CollageState>().loadTemplate(t);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CollageStudioScreen(initialTitle: t.title),
                      ),
                    );
                  },
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Live Miniature Visual Grid Preview
                          Expanded(
                            child: _TemplateMiniPreview(template: t),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            t.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 13.5),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.electricBlue
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${t.photoCount} Photos',
                                  style: const TextStyle(
                                    color: AppColors.electricBlue,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  t.category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateMiniPreview extends StatelessWidget {
  final CollageTemplate template;

  const _TemplateMiniPreview({required this.template});

  @override
  Widget build(BuildContext context) {
    final layout = LayoutCatalog.findById(template.layoutId) ??
        LayoutCatalog.forPhotoCount(template.photoCount).first;

    // Limit miniature preview to 25 cells for ultra-smooth 60fps scrolling
    final previewCells = layout.cells.take(25).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: template.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            children: [
              for (int i = 0; i < previewCells.length; i++)
                Positioned(
                  left: previewCells[i].x * w + 1.5,
                  top: previewCells[i].y * h + 1.5,
                  width: (previewCells[i].w * w - 3).clamp(4.0, w),
                  height: (previewCells[i].h * h - 3).clamp(4.0, h),
                  child: ClipPath(
                    clipper: CellShapeClipper(
                      shape: previewCells[i].shape,
                      cornerRadius: 4,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            template.cellPalette[i % template.cellPalette.length],
                            template.cellPalette[(i + 1) % template.cellPalette.length]
                                .withValues(alpha: 0.78),
                          ],
                        ),
                      ),
                      child: previewCells.length <= 9
                          ? const Center(
                              child: Icon(
                                Icons.photo_rounded,
                                color: Colors.white54,
                                size: 14,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
