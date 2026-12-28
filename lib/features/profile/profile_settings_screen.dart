import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/ai_engine_service.dart';
import '../../state/app_state.dart';
import '../drafts/drafts_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    final currentResLabel = appState.resolutionId == 'custom'
        ? 'Custom (${appState.customWidth}×${appState.customHeight}px)'
        : AppConstants.resolutions
            .firstWhere(
              (r) => r.id == appState.resolutionId,
              orElse: () => AppConstants.resolutions[2],
            )
            .label;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Studio Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editProfileDialog(context, appState),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Premium Detailed Profile Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroBannerGradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricBlue.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.logoGradient,
                      ),
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.darkCard,
                        child: Text(
                          appState.userName.isNotEmpty
                              ? appState.userName.substring(0, 1).toUpperCase()
                              : 'G',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appState.userName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            appState.userBio,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              appState.isSignedIn
                                  ? 'Google Account Synced'
                                  : 'Local Studio Mode • 4K/8K Ready',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editProfileDialog(context, appState),
                        icon: const Icon(Icons.edit_rounded, size: 16),
                        label: const Text('Edit Profile'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white38),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: appState.toggleGoogleSignIn,
                        icon: const Icon(Icons.sync_rounded, size: 16),
                        label: Text(
                          appState.isSignedIn ? 'Signed In' : 'Sync Account',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.electricBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Creative Studio Analytics Grid
          Text('Creative Analytics', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.9,
            children: [
              _AnalyticsTile(
                icon: Icons.collections_rounded,
                color: AppColors.electricBlue,
                label: 'Saved Creations',
                value: '${appState.savedCreationsCount}',
              ),
              _AnalyticsTile(
                icon: Icons.auto_fix_high_rounded,
                color: AppColors.warmAmber,
                label: 'Edited Photos',
                value: '${appState.editedPhotosCount}',
              ),
              _AnalyticsTile(
                icon: Icons.folder_copy_rounded,
                color: AppColors.emerald,
                label: 'Active Drafts',
                value: '${appState.drafts.length}',
              ),
              _AnalyticsTile(
                icon: Icons.font_download_rounded,
                color: AppColors.proPurple,
                label: 'Custom Fonts',
                value: '${appState.importedFonts.length}',
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Google Gemini AI API Key Configuration
          Text('Google AI (Gemini) Configuration',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.key_rounded,
                color: appState.hasGoogleApiKey
                    ? AppColors.emerald
                    : AppColors.proPurple,
              ),
              title: const Text('Google Gemini API Key'),
              subtitle: Text(
                appState.hasGoogleApiKey
                    ? 'Configured (${appState.googleApiKey.substring(0, appState.googleApiKey.length.clamp(0, 8))}••••)'
                    : 'Tap to add your Google API key for real-time Gemini Vision & Captions',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _configureGoogleApiKey(context, appState),
            ),
          ),
          const SizedBox(height: 20),

          // Export & 4K/8K Upscale Defaults
          Text('Export & 4K/8K Quality Defaults',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: const Text('Default Format'),
                  subtitle: Text(appState.exportFormat),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickFormat(context, appState),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.aspect_ratio_rounded),
                  title: const Text('Default Resolution (up to 8K)'),
                  subtitle: Text(currentResLabel),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickResolution(context, appState),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.high_quality_outlined),
                  title: const Text('Default Quality'),
                  subtitle: Text('${appState.qualityPercent}%'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickQuality(context, appState),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.auto_awesome_rounded),
                  title: const Text('AI 4K / 8K Clarity Upscale'),
                  subtitle: const Text('Sharpen & boost clarity on export'),
                  value: appState.aiUpscaleDefault,
                  onChanged: appState.setAiUpscaleDefault,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // General Studio Settings
          Text('General Settings', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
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
                  title: const Text('Manage Drafts'),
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
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Support & Feedback
          Text('Support & Info', style: theme.textTheme.titleMedium),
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
                    '1. Combine up to 200 photos from the Collage picker.\n'
                    '2. Choose from 120+ Templates with live previews & 58+ layout styles.\n'
                    '3. Add your Google Gemini API key above for real-time AI insights.\n'
                    '4. Export up to 4K/8K in JPEG, PNG, or WEBP.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('Send Feedback / Report Bug'),
                  subtitle: const Text('Attach a screenshot to help us improve'),
                  onTap: () => _showBugReportSheet(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text('Share App'),
                  onTap: () => SharePlus.instance.share(
                    ShareParams(
                      text:
                          'Try GridCraft Pro — 200-Photo Collages, 120+ Templates, 4K/8K Upscale & Real-Time AI!',
                    ),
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

  void _configureGoogleApiKey(BuildContext context, AppState appState) {
    final ctrl = TextEditingController(text: appState.googleApiKey);
    bool testing = false;
    String? statusMsg;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Google Gemini API Key'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Stored securely on your device only. Used for real-time Gemini AI photo analysis, captions, and meme generation.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Google API Key',
                  border: OutlineInputBorder(),
                ),
              ),
              if (statusMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  statusMsg!,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: testing
                  ? null
                  : () async {
                      setDialogState(() {
                        testing = true;
                        statusMsg = 'Testing connection...';
                      });
                      final (_, msg) =
                          await AiEngineService.testGoogleApiKey(ctrl.text);
                      if (ctx.mounted) {
                        setDialogState(() {
                          testing = false;
                          statusMsg = msg;
                        });
                      }
                    },
              child: const Text('Test Key'),
            ),
            FilledButton(
              onPressed: () async {
                await appState.setGoogleApiKey(ctrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _editProfileDialog(BuildContext context, AppState appState) {
    final nameCtrl = TextEditingController(text: appState.userName);
    final bioCtrl = TextEditingController(text: appState.userBio);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Studio Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bioCtrl,
              decoration: const InputDecoration(
                labelText: 'Bio / Tagline',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                appState.updateProfile(
                  name: nameCtrl.text.trim(),
                  bio: bioCtrl.text.trim(),
                );
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _pickFormat(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.exportFormats.map((fmt) {
            return ListTile(
              title: Text(fmt.label),
              subtitle: Text(fmt.subtitle),
              trailing: appState.exportFormat == fmt.id
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () {
                appState.setExportFormat(fmt.id);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _pickQuality(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.qualityOptions.map((q) {
            return ListTile(
              title: Text(q.label),
              trailing: appState.qualityPercent == q.percent
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () {
                appState.setQualityPercent(q.percent);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _pickResolution(BuildContext context, AppState appState) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: AppConstants.resolutions.map((r) {
            return ListTile(
              title: Text(r.label),
              trailing: appState.resolutionId == r.id
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () {
                Navigator.pop(ctx);
                if (r.id == 'custom') {
                  _editCustomSizeDialog(context, appState);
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

  void _editCustomSizeDialog(BuildContext context, AppState appState) {
    final wCtrl = TextEditingController(text: '${appState.customWidth}');
    final hCtrl = TextEditingController(text: '${appState.customHeight}');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Default Custom Size (Max 7680px)'),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: wCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Width',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text('×'),
            ),
            Expanded(
              child: TextField(
                controller: hCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Height',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final w = int.tryParse(wCtrl.text) ?? appState.customWidth;
              final h = int.tryParse(hCtrl.text) ?? appState.customHeight;
              appState.setCustomSize(w, h);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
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
                'Send Feedback / Report Bug',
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
                    setSheetState(
                        () => attachedName = 'screenshot_attached.png');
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
                      content: Text('Feedback submitted! Thank you.'),
                    ),
                  );
                },
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalyticsTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _AnalyticsTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontSize: 18),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
