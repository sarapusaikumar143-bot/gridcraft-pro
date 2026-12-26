import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/collage_models.dart';

class CellShapeClipper extends CustomClipper<Path> {
  final CellShape shape;
  final double cornerRadius;

  const CellShapeClipper({
    required this.shape,
    this.cornerRadius = 12,
  });

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    switch (shape) {
      case CellShape.rectangle:
        return Path()
          ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, w, h),
            Radius.circular(cornerRadius),
          ));

      case CellShape.roundedRect:
        return Path()
          ..addRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(0, 0, w, h),
            Radius.circular(min(w, h) * 0.24),
          ));

      case CellShape.circle:
        final d = min(w, h);
        return Path()
          ..addOval(Rect.fromCenter(
            center: Offset(w / 2, h / 2),
            width: d,
            height: d,
          ));

      case CellShape.diamond:
        return Path()
          ..moveTo(w / 2, 0)
          ..lineTo(w, h / 2)
          ..lineTo(w / 2, h)
          ..lineTo(0, h / 2)
          ..close();

      case CellShape.hexagon:
        return _polygon(w, h, 6, -pi / 2);

      case CellShape.octagon:
        return _polygon(w, h, 8, pi / 8);

      case CellShape.star:
        return _star(w, h, 5);

      case CellShape.arch:
        final r = w / 2;
        return Path()
          ..moveTo(0, h)
          ..lineTo(0, r.clamp(0, h))
          ..arcToPoint(
            Offset(w, r.clamp(0, h)),
            radius: Radius.circular(r),
          )
          ..lineTo(w, h)
          ..close();

      case CellShape.heart:
        return Path()
          ..moveTo(w * 0.5, h * 0.88)
          ..cubicTo(w * 0.1, h * 0.62, 0, h * 0.35, w * 0.25, h * 0.2)
          ..cubicTo(w * 0.4, h * 0.1, w * 0.5, h * 0.25, w * 0.5, h * 0.32)
          ..cubicTo(w * 0.5, h * 0.25, w * 0.6, h * 0.1, w * 0.75, h * 0.2)
          ..cubicTo(w, h * 0.35, w * 0.9, h * 0.62, w * 0.5, h * 0.88)
          ..close();
    }
  }

  Path _polygon(double w, double h, int sides, double startAngle) {
    final path = Path();
    final rx = w / 2;
    final ry = h / 2;
    for (int i = 0; i < sides; i++) {
      final angle = startAngle + (2 * pi * i / sides);
      final x = rx + rx * cos(angle);
      final y = ry + ry * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  Path _star(double w, double h, int points) {
    final path = Path();
    final rx = w / 2;
    final ry = h / 2;
    final total = points * 2;
    for (int i = 0; i < total; i++) {
      final angle = -pi / 2 + (pi * i / points);
      final factor = i.isEven ? 1.0 : 0.46;
      final x = rx + rx * factor * cos(angle);
      final y = ry + ry * factor * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CellShapeClipper oldClipper) {
    return oldClipper.shape != shape || oldClipper.cornerRadius != cornerRadius;
  }
}
