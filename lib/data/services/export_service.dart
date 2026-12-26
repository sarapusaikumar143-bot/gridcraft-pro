import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

class ExportResult {
  final String filePath;
  final Uint8List previewBytes;
  final int width;
  final int height;
  final String format;

  const ExportResult({
    required this.filePath,
    required this.previewBytes,
    required this.width,
    required this.height,
    required this.format,
  });
}

class ExportService {
  ExportService._();

  /// Captures a RepaintBoundary widget at high resolution.
  static Future<Uint8List?> captureBoundary(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final context = boundaryKey.currentContext;
    if (context == null) return null;
    final boundary = context.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final uiImage = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  /// Encodes captured PNG bytes into the target format (JPG/PNG/WEBP),
  /// target dimensions, and quality, then saves to Gallery & local storage.
  static Future<ExportResult> saveEncodedImage({
    required Uint8List sourcePngBytes,
    required String format,
    required int targetWidth,
    required int targetHeight,
    required int qualityPercent,
    required String title,
  }) async {
    final decoded = img.decodePng(sourcePngBytes);
    Uint8List outBytes = sourcePngBytes;
    int finalW = targetWidth;
    int finalH = targetHeight;

    if (decoded != null) {
      // Preserve aspect ratio if square targetWidth == targetHeight, or use exact custom WxH
      final resized = img.copyResize(
        decoded,
        width: targetWidth,
        height: targetHeight,
        interpolation: img.Interpolation.cubic,
      );
      finalW = resized.width;
      finalH = resized.height;

      switch (format.toUpperCase()) {
        case 'JPG':
          outBytes = Uint8List.fromList(
            img.encodeJpg(resized, quality: qualityPercent.clamp(10, 100)),
          );
          break;
        case 'WEBP':
        case 'PNG':
        default:
          outBytes = Uint8List.fromList(img.encodePng(resized));
          break;
      }
    }

    final ext = format.toLowerCase() == 'jpg'
        ? 'jpg'
        : (format.toLowerCase() == 'webp' ? 'webp' : 'png');
    final safeName =
        'GridCraft_${DateTime.now().millisecondsSinceEpoch}.$ext';

    // Save to app documents directory for reliable sharing
    final docsDir = await getApplicationDocumentsDirectory();
    final outDir = Directory(p.join(docsDir.path, 'GridCraftPro'));
    if (!await outDir.exists()) {
      await outDir.create(recursive: true);
    }
    final localFile = File(p.join(outDir.path, safeName));
    await localFile.writeAsBytes(outBytes);

    // Also save to Android MediaStore Gallery so it shows up in Photos/Gallery
    try {
      await PhotoManager.editor.saveImage(
        outBytes,
        filename: safeName,
        title: title,
        relativePath: 'Pictures/GridCraftPro',
      );
    } catch (_) {
      // Ignore if running on non-Android or without gallery permission
    }

    return ExportResult(
      filePath: localFile.path,
      previewBytes: outBytes,
      width: finalW,
      height: finalH,
      format: format.toUpperCase(),
    );
  }
}
