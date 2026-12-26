import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Decorative Studio badge (no subscription or paywall).
class ProCrownBadge extends StatelessWidget {
  final bool mini;
  final String label;

  const ProCrownBadge({super.key, this.mini = false, this.label = 'STUDIO'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: mini ? 6 : 8,
        vertical: mini ? 2 : 4,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.proGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: mini ? 11 : 14,
          ),
          if (!mini) ...[
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
