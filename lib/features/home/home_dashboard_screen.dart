import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ad_banner_placeholder.dart';
import '../../core/widgets/gridcraft_logo.dart';
import '../../core/widgets/pro_badge.dart';
import '../../state/app_state.dart';
import '../../state/collage_state.dart';
import '../ai_studio/ai_studio_screen.dart';
import '../collage/collage_studio_screen.dart';
import '../editor/photo_editor_screen.dart';
import '../picker/multi_photo_picker_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;

  const HomeDashboardScreen({super.key, required this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Profile & Settings',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => onSwitchTab(4),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GridCraftLogo(size: 32, borderRadius: 9),
            const SizedBox(width: 10),
            Text(
              AppConstants.appName,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Asset Store',
            icon: const Icon(Icons.storefront_rounded),
            onPressed: () => showProPaywallSheet(context),
          ),
          if (!appState.isPro)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: AnimatedOfferBadge(
                onTap: () => showProPaywallSheet(context),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: ProCrownBadge(),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                // Hero Pro Banner Card
                _HeroProBanner(
                  isPro: appState.isPro,
                  onTap: () => showProPaywallSheet(context),
                ),
                const SizedBox(height: 16),

                // Primary Action Grid: Collage & Edit
                Row(
                  children: [
                    Expanded(
                      child: _PrimaryActionCard(
                        title: 'Collage',
                        subtitle: '1 to 50 Photos',
                        icon: Icons.grid_view_rounded,
                        gradient: AppColors.collageCtaGradient,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MultiPhotoPickerScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PrimaryActionCard(
                        title: 'Edit',
                        subtitle: 'Photo Editor PRO',
                        icon: Icons.auto_fix_high_rounded,
                        gradient: AppColors.editCtaGradient,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PhotoEditorScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Quick Tool Tiles (4 in a row)
                Row(
                  children: [
                    _QuickToolTile(
                      label: 'Freestyle',
                      icon: Icons.dashboard_customize_rounded,
                      color: AppColors.electricBlue,
                      isDark: isDark,
                      onTap: () {
                        context.read<CollageState>().loadWithSamplePhotos(5);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CollageStudioScreen(
                              initialTitle: 'Freestyle Scrapbook',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _QuickToolTile(
                      label: 'Multi-fit',
                      icon: Icons.blur_on_rounded,
                      color: AppColors.cyanAccent,
                      isDark: isDark,
                      onTap: () {
                        context.read<CollageState>().loadWithSamplePhotos(1);
                        context
                            .read<CollageState>()
                            .setBackground(blur: true);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CollageStudioScreen(
                              initialTitle: 'Multi-fit Insta Square',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _QuickToolTile(
                      label: 'Templates',
                      icon: Icons.style_rounded,
                      color: AppColors.proPurple,
                      isDark: isDark,
                      onTap: () => onSwitchTab(1),
                    ),
                    const SizedBox(width: 8),
                    _QuickToolTile(
                      label: 'Drafts',
                      icon: Icons.folder_copy_rounded,
                      color: AppColors.emerald,
                      isDark: isDark,
                      onTap: () => onSwitchTab(3),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Feature Discovery Strip
                Text(
                  'Creative Studio',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 118,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _DiscoveryCard(
                        title: 'AI Filters',
                        subtitle: '70+ Styles',
                        icon: Icons.face_retouching_natural_rounded,
                        color: AppColors.proPurple,
                        onTap: () => onSwitchTab(2),
                      ),
                      const SizedBox(width: 12),
                      _DiscoveryCard(
                        title: 'Meme Generator',
                        subtitle: 'Trending Layouts',
                        icon: Icons.sentiment_very_satisfied_rounded,
                        color: AppColors.coralRed,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const AiStudioScreen(initialTab: 1),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      _DiscoveryCard(
                        title: 'Photo Frames',
                        subtitle: 'Polaroid & Film',
                        icon: Icons.filter_frames_rounded,
                        color: AppColors.warmAmber,
                        onTap: () {
                          context.read<CollageState>().loadWithSamplePhotos(4);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const CollageStudioScreen(initialDockTab: 4),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Recap Highlight Card
                GestureDetector(
                  onTap: () {
                    context.read<CollageState>().loadWithSamplePhotos(9);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CollageStudioScreen(
                          initialTitle: '2026 Year Recap',
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0EA5E9), Color(0xFF6366F1)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_motion_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your Year Recap ✨',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Relive your favorite moments of the year',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const AdBannerPlaceholder(),
        ],
      ),
    );
  }
}

class _HeroProBanner extends StatelessWidget {
  final bool isPro;
  final VoidCallback onTap;

  const _HeroProBanner({required this.isPro, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: AppColors.heroBannerGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.proPurple.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ProCrownBadge(),
                  const SizedBox(height: 10),
                  Text(
                    isPro
                        ? 'Pro Active — All Features Unlocked'
                        : 'Pro — Access to All Features',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '1000+ layouts • 70+ AI filters • Ultra HD 6144px',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.proGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                isPro ? 'Active ✓' : 'Unlock >>',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _PrimaryActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 124,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withValues(alpha: 0.30),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickToolTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickToolTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 11.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoveryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _DiscoveryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 156,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontSize: 14),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
