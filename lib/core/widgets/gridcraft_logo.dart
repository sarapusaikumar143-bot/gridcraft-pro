import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Animated adaptive vector logo featuring an asymmetrical multi-grid collage
/// frame with a vibrant cyan-to-electric-purple/blue gradient and crisp white
/// inner grid lines.
class GridCraftLogo extends StatelessWidget {
  final double size;
  final double assemblyProgress; // 0.0 -> 1.0 for splash screen assembly
  final double borderRadius;

  const GridCraftLogo({
    super.key,
    this.size = 48,
    this.assemblyProgress = 1.0,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.logoGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.electricBlue.withValues(alpha: 0.30),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: CustomPaint(
          size: Size(size, size),
          painter: _GridCraftLogoPainter(progress: assemblyProgress),
        ),
      ),
    );
  }
}

class _GridCraftLogoPainter extends CustomPainter {
  final double progress;

  _GridCraftLogoPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.clamp(0.0, 1.0);
    final pad = size.width * 0.18;
    final inner = size.width - pad * 2;
    final strokeW = (size.width * 0.055).clamp(1.6, 5.0);

    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: p)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cellFill1 = Paint()
      ..color = Colors.white.withValues(alpha: 0.24 * p)
      ..style = PaintingStyle.fill;

    final cellFill2 = Paint()
      ..color = Colors.white.withValues(alpha: 0.15 * p)
      ..style = PaintingStyle.fill;

    // Animated offset for assembling grid pieces
    final offsetDelta = (1.0 - p) * size.width * 0.18;

    // Top-left cell
    final tlRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        pad - offsetDelta,
        pad - offsetDelta,
        inner * 0.54,
        inner * 0.56,
      ),
      Radius.circular(size.width * 0.05),
    );
    canvas.drawRRect(tlRect, cellFill1);

    // Bottom-right cell
    final brRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        pad + inner * 0.62 + offsetDelta,
        pad + inner * 0.42 + offsetDelta,
        inner * 0.38,
        inner * 0.58,
      ),
      Radius.circular(size.width * 0.05),
    );
    canvas.drawRRect(brRect, cellFill2);

    // Outer rounded frame
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pad, pad, inner, inner),
      Radius.circular(size.width * 0.1),
    );
    canvas.drawRRect(outerRect, linePaint);

    // Asymmetrical vertical divider
    final splitX = pad + inner * 0.56;
    canvas.drawLine(
      Offset(splitX, pad),
      Offset(splitX, pad + inner * p),
      linePaint,
    );

    // Left horizontal divider
    final leftY = pad + inner * 0.60;
    canvas.drawLine(
      Offset(pad, leftY),
      Offset(pad + (splitX - pad) * p, leftY),
      linePaint,
    );

    // Right horizontal divider
    final rightY = pad + inner * 0.38;
    canvas.drawLine(
      Offset(splitX, rightY),
      Offset(splitX + (pad + inner - splitX) * p, rightY),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GridCraftLogoPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
