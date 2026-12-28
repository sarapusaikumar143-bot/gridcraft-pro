import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gridcraft_pro/data/services/export_service.dart';
import 'package:gridcraft_pro/data/services/layout_catalog.dart';
import 'package:gridcraft_pro/data/services/template_catalog.dart';
import 'package:gridcraft_pro/main.dart';
import 'package:gridcraft_pro/state/app_state.dart';
import 'package:gridcraft_pro/state/collage_state.dart';

void main() {
  test('LayoutCatalog provides 50+ layouts per count supporting 1 to 200 photos', () {
    final layoutsFor4 = LayoutCatalog.forPhotoCount(4);
    expect(layoutsFor4.length, greaterThanOrEqualTo(50));

    final layoutsFor200 = LayoutCatalog.forPhotoCount(200);
    expect(layoutsFor200.length, greaterThanOrEqualTo(50));
    expect(layoutsFor200.first.cells.length, 200);
  });

  test('TemplateCatalog provides 100+ categorized templates', () {
    final all = TemplateCatalog.allTemplates;
    expect(all.length, greaterThanOrEqualTo(100));
    expect(TemplateCatalog.byCategory('Wedding'), isNotEmpty);
    expect(TemplateCatalog.byCategory('Holiday'), isNotEmpty);
  });

  test('ExportService preserves aspect ratio up to 4K and 8K', () {
    final (w4k, h4k) = ExportService.computeAspectDimensions(
      sourceWidth: 800,
      sourceHeight: 1000,
      maxDimension: 3840,
    );
    expect(h4k, 3840);
    expect(w4k, 3072);

    final (w8k, h8k) = ExportService.computeAspectDimensions(
      sourceWidth: 1920,
      sourceHeight: 1080,
      maxDimension: 7680,
    );
    expect(w8k, 7680);
    expect(h8k, 4320);
  });

  test('CollageState supports template loading, swapping, and undo/redo', () {
    final state = CollageState();
    state.loadTemplate(TemplateCatalog.allTemplates.first);
    expect(state.slots.length, TemplateCatalog.allTemplates.first.photoCount);

    state.loadWithSamplePhotos(3);
    final firstLabel = state.slots[0].label;
    final secondLabel = state.slots[1].label;

    state.swapSlots(0, 1);
    expect(state.slots[0].label, secondLabel);
    expect(state.slots[1].label, firstLabel);
    expect(state.canUndo, isTrue);

    state.undo();
    expect(state.slots[0].label, firstLabel);
    expect(state.canRedo, isTrue);

    state.redo();
    expect(state.slots[0].label, secondLabel);
  });

  testWidgets('GridCraftProApp has all features unlocked and renders SplashScreen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();

    expect(appState.isPro, isTrue);
    expect(appState.adsRemoved, isTrue);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: appState),
          ChangeNotifierProvider(create: (_) => CollageState()),
        ],
        child: const GridCraftProApp(),
      ),
    );

    expect(find.text('GridCraft Pro'), findsOneWidget);
    expect(find.text('Transform Moments into Masterpieces'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
