import 'dart:convert';
import 'package:flutter/material.dart';

enum LayoutCategory {
  classic('Classic'),
  masonry('Masonry'),
  geometric('Geometric'),
  mosaic('Mosaic'),
  artistic('Shapes'),
  magazine('Magazine'),
  film('Film & Polaroid'),
  diagonal('Diagonal');

  final String label;
  const LayoutCategory(this.label);
}

enum CellShape {
  rectangle,
  roundedRect,
  circle,
  heart,
  star,
  hexagon,
  diamond,
  arch,
  octagon,
}

class CollageCellRect {
  final double x;
  final double y;
  final double w;
  final double h;
  final CellShape shape;

  const CollageCellRect({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.shape = CellShape.rectangle,
  });

  CollageCellRect copyWith({
    double? x,
    double? y,
    double? w,
    double? h,
    CellShape? shape,
  }) {
    return CollageCellRect(
      x: x ?? this.x,
      y: y ?? this.y,
      w: w ?? this.w,
      h: h ?? this.h,
      shape: shape ?? this.shape,
    );
  }
}

class CollageLayoutDefinition {
  final String id;
  final String name;
  final LayoutCategory category;
  final int photoCount;
  final List<CollageCellRect> cells;

  const CollageLayoutDefinition({
    required this.id,
    required this.name,
    required this.category,
    required this.photoCount,
    required this.cells,
  });
}

class PhotoSlot {
  final String id;
  final String? filePath;
  final Color fallbackColor;
  final String label;
  final double scale;
  final double offsetX;
  final double offsetY;
  final double rotation;
  final bool flipH;
  final bool flipV;
  final String filterId;
  final double brightness;
  final double contrast;
  final double saturation;

  const PhotoSlot({
    required this.id,
    this.filePath,
    required this.fallbackColor,
    required this.label,
    this.scale = 1.0,
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.rotation = 0.0,
    this.flipH = false,
    this.flipV = false,
    this.filterId = 'none',
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
  });

  PhotoSlot copyWith({
    String? id,
    String? filePath,
    Color? fallbackColor,
    String? label,
    double? scale,
    double? offsetX,
    double? offsetY,
    double? rotation,
    bool? flipH,
    bool? flipV,
    String? filterId,
    double? brightness,
    double? contrast,
    double? saturation,
  }) {
    return PhotoSlot(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      fallbackColor: fallbackColor ?? this.fallbackColor,
      label: label ?? this.label,
      scale: scale ?? this.scale,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
      rotation: rotation ?? this.rotation,
      flipH: flipH ?? this.flipH,
      flipV: flipV ?? this.flipV,
      filterId: filterId ?? this.filterId,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'filePath': filePath,
        'fallbackColor': fallbackColor.toARGB32(),
        'label': label,
        'scale': scale,
        'offsetX': offsetX,
        'offsetY': offsetY,
        'rotation': rotation,
        'flipH': flipH,
        'flipV': flipV,
        'filterId': filterId,
        'brightness': brightness,
        'contrast': contrast,
        'saturation': saturation,
      };

  factory PhotoSlot.fromJson(Map<String, dynamic> json) {
    return PhotoSlot(
      id: json['id'] as String,
      filePath: json['filePath'] as String?,
      fallbackColor: Color(json['fallbackColor'] as int),
      label: json['label'] as String? ?? '',
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      offsetX: (json['offsetX'] as num?)?.toDouble() ?? 0.0,
      offsetY: (json['offsetY'] as num?)?.toDouble() ?? 0.0,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      flipH: json['flipH'] as bool? ?? false,
      flipV: json['flipV'] as bool? ?? false,
      filterId: json['filterId'] as String? ?? 'none',
      brightness: (json['brightness'] as num?)?.toDouble() ?? 0.0,
      contrast: (json['contrast'] as num?)?.toDouble() ?? 1.0,
      saturation: (json['saturation'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class TextOverlayItem {
  final String id;
  final String text;
  final String fontFamily;
  final Color color;
  final Color? backgroundColor;
  final bool hasShadow;
  final bool hasStroke;
  final bool isCurved;
  final Offset position;
  final double fontSize;

  const TextOverlayItem({
    required this.id,
    required this.text,
    this.fontFamily = 'PlusJakartaSans',
    this.color = Colors.white,
    this.backgroundColor,
    this.hasShadow = true,
    this.hasStroke = false,
    this.isCurved = false,
    this.position = const Offset(0.5, 0.5),
    this.fontSize = 24,
  });

  TextOverlayItem copyWith({
    String? text,
    String? fontFamily,
    Color? color,
    Color? backgroundColor,
    bool? hasShadow,
    bool? hasStroke,
    bool? isCurved,
    Offset? position,
    double? fontSize,
  }) {
    return TextOverlayItem(
      id: id,
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      color: color ?? this.color,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      hasShadow: hasShadow ?? this.hasShadow,
      hasStroke: hasStroke ?? this.hasStroke,
      isCurved: isCurved ?? this.isCurved,
      position: position ?? this.position,
      fontSize: fontSize ?? this.fontSize,
    );
  }
}

class StickerOverlayItem {
  final String id;
  final String emoji;
  final Offset position;
  final double size;

  const StickerOverlayItem({
    required this.id,
    required this.emoji,
    this.position = const Offset(0.5, 0.5),
    this.size = 44,
  });

  StickerOverlayItem copyWith({Offset? position, double? size}) {
    return StickerOverlayItem(
      id: id,
      emoji: emoji,
      position: position ?? this.position,
      size: size ?? this.size,
    );
  }
}

enum BrushStyle { solid, neon, mosaic, eraser }

class DoodleStroke {
  final List<Offset> points;
  final Color color;
  final double width;
  final BrushStyle style;

  const DoodleStroke({
    required this.points,
    required this.color,
    required this.width,
    required this.style,
  });
}

class CollageDraft {
  final String id;
  final String title;
  final DateTime updatedAt;
  final int photoCount;
  final String layoutId;
  final String aspectRatioId;
  final double outerMargin;
  final double innerSpacing;
  final double cornerRadius;
  final int backgroundColorValue;
  final String slotsJson;

  const CollageDraft({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.photoCount,
    required this.layoutId,
    required this.aspectRatioId,
    required this.outerMargin,
    required this.innerSpacing,
    required this.cornerRadius,
    required this.backgroundColorValue,
    required this.slotsJson,
  });

  List<PhotoSlot> decodeSlots() {
    final raw = jsonDecode(slotsJson) as List<dynamic>;
    return raw
        .map((e) => PhotoSlot.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
        'photoCount': photoCount,
        'layoutId': layoutId,
        'aspectRatioId': aspectRatioId,
        'outerMargin': outerMargin,
        'innerSpacing': innerSpacing,
        'cornerRadius': cornerRadius,
        'backgroundColorValue': backgroundColorValue,
        'slotsJson': slotsJson,
      };

  factory CollageDraft.fromMap(Map<String, dynamic> map) {
    return CollageDraft(
      id: map['id'] as String,
      title: map['title'] as String,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
      photoCount: map['photoCount'] as int,
      layoutId: map['layoutId'] as String,
      aspectRatioId: map['aspectRatioId'] as String,
      outerMargin: (map['outerMargin'] as num).toDouble(),
      innerSpacing: (map['innerSpacing'] as num).toDouble(),
      cornerRadius: (map['cornerRadius'] as num).toDouble(),
      backgroundColorValue: map['backgroundColorValue'] as int,
      slotsJson: map['slotsJson'] as String,
    );
  }
}
