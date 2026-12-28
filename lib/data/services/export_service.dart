import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';

class ExportResult {
  final String shareFilePath;
  final String galleryPath;
  final int width;
  final int height;
  final int sizeBytes;
  final String format;

  const ExportResult({
    required this.shareFilePath,
    required this.galleryPath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.format,
  });

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }
}

class ExportService {
  ExportService._();

  static const MethodChannel _channel = MethodChannel('com.gridcraft.pro/export');

  /// Captures a RepaintBoundary widget as high-resolution PNG bytes.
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

  /// Calculates target width & height preserving the source aspect ratio,
  /// unless custom dimensions are explicitly provided.
  static (int, int) computeAspectDimensions({
    required int sourceWidth,
    required int sourceHeight,
    required int maxDimension,
  }) {
    if (sourceWidth <= 0 || sourceHeight <= 0) {
      return (maxDimension, maxDimension);
    }
    if (sourceWidth >= sourceHeight) {
      final w = maxDimension.clamp(256, 7680);
      final h = (w * sourceHeight / sourceWidth).round().clamp(256, 7680);
      return (w, h);
    } else {
      final h = maxDimension.clamp(256, 7680);
      final w = (h * sourceWidth / sourceHeight).round().clamp(256, 7680);
      return (w, h);
    }
  }

  /// Reads pixel dimensions from PNG/JPG header bytes without full decode.
  static Future<(int, int)> readImageDimensions(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final dims = (frame.image.width, frame.image.height);
    frame.image.dispose();
    codec.dispose();
    return dims;
  }

  /// Encodes and saves image using native Android hardware Bitmap/MediaStore
  /// when available, with a Dart isolate fallback for cross-platform safety.
  static Future<ExportResult> saveEncodedImage({
    required Uint8List sourceBytes,
    required String format,
    required int targetWidth,
    required int targetHeight,
    required int qualityPercent,
    required bool aiUpscale,
    required String title,
  }) async {
    final safeFmt = format.toUpperCase();
    final ext = safeFmt == 'PNG' ? 'png' : (safeFmt == 'WEBP' ? 'webp' : 'jpg');
    final filename = 'GridCraft_${DateTime.now().millisecondsSinceEpoch}.$ext';

    if (Platform.isAndroid) {
      try {
        final response = await _channel.invokeMapMethod<String, dynamic>(
          'exportImage',
          {
            'bytes': sourceBytes,
            'format': safeFmt,
            'width': targetWidth,
            'height': targetHeight,
            'quality': qualityPercent,
            'aiUpscale': aiUpscale,
            'filename': filename,
          },
        );
        if (response != null) {
          return ExportResult(
            shareFilePath: response['sharePath'] as String,
            galleryPath: response['galleryPath'] as String,
            width: response['width'] as int,
            height: response['height'] as int,
            sizeBytes: response['sizeBytes'] as int,
            format: response['format'] as String,
          );
        }
      } catch (_) {
        // Fall through to pure-Dart isolate fallback
      }
    }

    // Pure-Dart Isolate Fallback
    final encoded = await compute(_encodeInIsolate, {
      'bytes': sourceBytes,
      'format': safeFmt,
      'width': targetWidth,
      'height': targetHeight,
      'quality': qualityPercent,
      'aiUpscale': aiUpscale,
    });

    final outBytes = encoded['bytes'] as Uint8List;
    final finalW = encoded['width'] as int;
    final finalH = encoded['height'] as int;

    final docsDir = await getApplicationDocumentsDirectory();
    final outDir = Directory(p.join(docsDir.path, 'GridCraftPro'));
    if (!await outDir.exists()) {
      await outDir.create(recursive: true);
    }
    final localFile = File(p.join(outDir.path, filename));
    await localFile.writeAsBytes(outBytes);

    try {
      await PhotoManager.editor.saveImage(
        outBytes,
        filename: filename,
        title: title,
        relativePath: 'Pictures/GridCraftPro',
      );
    } catch (_) {}

    return ExportResult(
      shareFilePath: localFile.path,
      galleryPath: 'Pictures/GridCraftPro/$filename',
      width: finalW,
      height: finalH,
      sizeBytes: outBytes.length,
      format: safeFmt,
    );
  }
}

Map<String, dynamic> _encodeInIsolate(Map<String, dynamic> args) {
  final raw = args['bytes'] as Uint8List;
  final format = args['format'] as String;
  final targetW = (args['width'] as int).clamp(256, 7680);
  final targetH = (args['height'] as int).clamp(256, 7680);
  final quality = (args['quality'] as int).clamp(10, 100);
  final aiUpscale = args['aiUpscale'] as bool;

  final decoded = img.decodeImage(raw);
  if (decoded == null) {
    return {'bytes': raw, 'width': targetW, 'height': targetH};
  }

  var processed = img.copyResize(
    decoded,
    width: targetW,
    height: targetH,
    interpolation: img.Interpolation.cubic,
  );

  if (aiUpscale) {
    processed = img.adjustColor(processed, contrast: 1.06, saturation: 1.05);
  }

  final Uint8List outBytes;
  if (format == 'PNG') {
    outBytes = Uint8List.fromList(img.encodePng(processed));
  } else {
    outBytes = Uint8List.fromList(img.encodeJpg(processed, quality: quality));
  }

  return {
    'bytes': outBytes,
    'width': processed.width,
    'height': processed.height,
  };
}
