import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/pro_badge.dart';
import '../../state/app_state.dart';
import '../drafts/drafts_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    final currentResLabel = AppConstants.resolutions
        .firstWhere(
          (r) => r.id == appState.resolutionId,
          orElse: () => AppConstants.resolutions[1],
        )
        .label;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // User Profile Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.electricBlue,
                        child: Text(
                          appState.userName.substring(0, 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(appState.userName,
                                style: theme.textTheme.titleLarge),
                            const SizedBox(height: 2),
                            Text(
                              appState.isSignedIn
                                  ? 'Synced with Google Account'
                                  : 'Guest Mode • Tap to sync',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: appState.toggleGoogleSignIn,
                        child: Text(
                          appState.isSignedIn ? 'Sign Out' : 'Google Sign-In',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Quick Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatPill(
                        label: 'Saved',
                        value: '${appState.savedCreationsCount}',
                      ),
                      _StatPill(
                        label: 'Drafts',
                        value: '${appState.drafts.length}',
                      ),
                      _StatPill(
                        label: 'Fonts',
                        value: '${appState.importedFonts.length}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Pro Membership Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.heroBannerGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ProCrownBadge(),
                      const SizedBox(height: 8),
                      Text(
                        appState.isPro
                            ? 'GridCraft Pro Active'
                            : 'Upgrade to Pro (50% OFF)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: appState.restorePurchases,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 28),
                          foregroundColor: Colors.white70,
                        ),
                        child: const Text('Restore Purchases'),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => showProPaywallSheet(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.proPurple,
                  ),
                  child: Text(appState.isPro ? 'Manage' : 'Upgrade'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // General Settings
          Text('General Settings', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.hd_outlined),
                  title: const Text('Resolution'),
                  subtitle: Text(currentResLabel),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickResolution(context, appState),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.high_quality_outlined),
                  title: const Text('Quality'),
                  subtitle: Text(
                    appState.highQuality
                        ? 'High — Best Detail'
                        : 'Normal — Faster Save',
                  ),
                  trailing: Switch(
                    value: appState.highQuality,
                    onChanged: appState.setHighQuality,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('Language'),
                  subtitle: Text(appState.language),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickLanguage(context, appState),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: const Text('App Theme'),
                  subtitle: Text(_themeLabel(appState.themeMode)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickTheme(context, appState),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.folder_copy_outlined),
                  title: const Text('Drafts'),
                  subtitle: Text('${appState.drafts.length} saved projects'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DraftsScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cleaning_services_outlined),
                  title: const Text('Clear Cache'),
                  subtitle: Text('Current cache: ${appState.formattedCacheSize}'),
                  trailing: TextButton(
                    onPressed: () {
                      appState.clearCache();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Cache cleared.')),
                      );
                    },
                    child: const Text('Clear'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.folder_open_rounded),
                  title: const Text('Save Path'),
                  subtitle: Text(appState.savePath),
                  onTap: () => _editSavePath(context, appState),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.block_rounded),
                  title: const Text('Remove Ads'),
                  subtitle: Text(
                    appState.isPro ? 'Included in Pro' : 'Requires Pro Upgrade',
                  ),
                  value: appState.adsRemoved,
                  onChanged: (v) {
                    if (!appState.isPro) {
                      showProPaywallSheet(context);
                    } else {
                      appState.toggleRemoveAds(v);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Support & Feedback
          Text('Support & Feedback', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: const Text('Q&A / Help Center'),
                  onTap: () => _showInfoDialog(
                    context,
                    'Help Center',
                    '1. Combine up to 50 photos from the Collage picker.\n'
                    '2. Long-press and drag any cell to swap photos.\n'
                    '3. Import custom .ttf/.otf fonts inside Photo Editor PRO.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('Report Bugs & Win Pro'),
                  subtitle: const Text('Attach a screenshot & earn Pro rewards'),
                  onTap: () => _showBugReportSheet(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_outline_rounded),
                  title: const Text('Rate Us'),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Thank you for rating GridCraft Pro!')),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text('Share App'),
                  onTap: () => SharePlus.instance.share(
                    ShareParams(
                      text:
                          'Try GridCraft Pro — 1000+ Collages & 70+ AI Filters!',
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  onTap: () => _showInfoDialog(
                    context,
                    'Privacy Policy',
                    'All photo editing and collage rendering happens locally on your device. Gallery permissions are used strictly to read and save your creations.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms of Service'),
                  onTap: () => _showInfoDialog(
                    context,
                    'Terms of Service',
                    'GridCraft Pro is licensed for personal and creative use. Pro subscriptions can be managed anytime via Google Play.',
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text('App Version'),
                  trailing: Text(AppConstants.appVersion),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  void _pickResolution(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.resolutions.map((r) {
            return ListTile(
              title: Text(r.label),
              trailing: r.isPro && !appState.isPro
                  ? const ProCrownBadge(mini: true)
                  : (appState.resolutionId == r.id
                      ? const Icon(Icons.check_rounded)
                      : null),
              onTap: () {
                Navigator.pop(ctx);
                if (r.isPro && !appState.isPro) {
                  showProPaywallSheet(context);
                } else {
                  appState.setResolution(r.id);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _pickLanguage(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: AppConstants.supportedLanguages.map((lang) {
            return ListTile(
              title: Text(lang),
              trailing: appState.language == lang
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () {
                appState.setLanguage(lang);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _pickTheme(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((m) {
            return ListTile(
              title: Text(_themeLabel(m)),
              trailing: appState.themeMode == m
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () {
                appState.setThemeMode(m);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _editSavePath(BuildContext context, AppState appState) {
    final ctrl = TextEditingController(text: appState.savePath);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Customize Save Path'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                appState.setSavePath(ctrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBugReportSheet(BuildContext context) {
    final descCtrl = TextEditingController();
    String? attachedName;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Report Bugs & Win Pro',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Describe the issue you encountered...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  try {
                    final img = await ImagePicker()
                        .pickImage(source: ImageSource.gallery);
                    if (img != null) {
                      setSheetState(() => attachedName = img.name);
                    }
                  } catch (_) {
                    setSheetState(() => attachedName = 'screenshot_attached.png');
                  }
                },
                icon: const Icon(Icons.attach_file_rounded),
                label: Text(attachedName ?? 'Attach Screenshot'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Bug report submitted! Thank you.'),
                    ),
                  );
                },
                child: const Text('Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(color: AppColors.electricBlue),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
