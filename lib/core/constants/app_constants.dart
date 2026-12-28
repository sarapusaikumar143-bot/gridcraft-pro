import 'package:flutter/material.dart';

class AspectRatioOption {
  final String id;
  final String label;
  final double ratio;
  final IconData icon;

  const AspectRatioOption({
    required this.id,
    required this.label,
    required this.ratio,
    required this.icon,
  });
}

class ExportResolution {
  final String id;
  final String label;
  final String shortLabel;
  final int maxDimension;

  const ExportResolution({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.maxDimension,
  });
}

class ExportQualityOption {
  final String id;
  final String label;
  final int percent;

  const ExportQualityOption({
    required this.id,
    required this.label,
    required this.percent,
  });
}

class ExportFormatOption {
  final String id;
  final String label;
  final String extension;
  final String subtitle;

  const ExportFormatOption({
    required this.id,
    required this.label,
    required this.extension,
    required this.subtitle,
  });
}

class AppConstants {
  AppConstants._();

  static const String appName = 'GridCraft Pro';
  static const String tagline = 'Transform Moments into Masterpieces';
  static const String appVersion = '4.0.0 (Build 400)';
  static const int maxCollagePhotos = 200;
  static const String defaultSavePath =
      '/storage/emulated/0/Pictures/GridCraftPro';

  static const List<ExportFormatOption> exportFormats = [
    ExportFormatOption(
      id: 'JPG',
      label: 'JPEG',
      extension: 'jpg',
      subtitle: 'Universal • Best size',
    ),
    ExportFormatOption(
      id: 'PNG',
      label: 'PNG',
      extension: 'png',
      subtitle: 'Lossless • Crisp edges',
    ),
    ExportFormatOption(
      id: 'WEBP',
      label: 'WEBP',
      extension: 'webp',
      subtitle: 'Modern • High clarity',
    ),
  ];

  static const List<ExportQualityOption> qualityOptions = [
    ExportQualityOption(id: 'standard', label: 'Standard (75%)', percent: 75),
    ExportQualityOption(id: 'high', label: 'High (90%)', percent: 90),
    ExportQualityOption(id: 'lossless', label: 'Master (100%)', percent: 100),
  ];

  static const List<AspectRatioOption> aspectRatios = [
    AspectRatioOption(
        id: 'custom', label: 'Custom', ratio: 1.0, icon: Icons.crop_free_rounded),
    AspectRatioOption(
        id: 'ig_1_1',
        label: 'IG 1:1',
        ratio: 1.0,
        icon: Icons.crop_square_rounded),
    AspectRatioOption(
        id: 'ig_4_5',
        label: 'IG 4:5',
        ratio: 4 / 5,
        icon: Icons.crop_portrait_rounded),
    AspectRatioOption(
        id: 'story_9_16',
        label: 'Story 9:16',
        ratio: 9 / 16,
        icon: Icons.smartphone_rounded),
    AspectRatioOption(
        id: '25x35',
        label: '25×35mm',
        ratio: 25 / 35,
        icon: Icons.badge_outlined),
    AspectRatioOption(
        id: '35x45',
        label: '35×45mm',
        ratio: 35 / 45,
        icon: Icons.portrait_outlined),
    AspectRatioOption(
        id: '5_4', label: '5:4', ratio: 5 / 4, icon: Icons.crop_5_4_rounded),
    AspectRatioOption(
        id: '3_4', label: '3:4', ratio: 3 / 4, icon: Icons.crop_3_2_rounded),
    AspectRatioOption(
        id: '4_3',
        label: '4:3',
        ratio: 4 / 3,
        icon: Icons.crop_landscape_rounded),
    AspectRatioOption(
        id: 'fb_cover',
        label: 'FB Cover',
        ratio: 820 / 312,
        icon: Icons.panorama_wide_angle_rounded),
    AspectRatioOption(
        id: 'wallpaper',
        label: 'Wallpaper',
        ratio: 9 / 19.5,
        icon: Icons.wallpaper_rounded),
    AspectRatioOption(
        id: '2_3',
        label: '2:3',
        ratio: 2 / 3,
        icon: Icons.photo_size_select_large_rounded),
    AspectRatioOption(
        id: '3_2', label: '3:2', ratio: 3 / 2, icon: Icons.crop_3_2_rounded),
  ];

  static const List<ExportResolution> resolutions = [
    ExportResolution(
        id: 'standard',
        label: 'Full HD 1080px',
        shortLabel: '1080p',
        maxDimension: 1080),
    ExportResolution(
        id: 'hd', label: '2K QHD 2048px', shortLabel: '2K', maxDimension: 2048),
    ExportResolution(
        id: 'uhd4k',
        label: '4K UHD 3840px',
        shortLabel: '4K',
        maxDimension: 3840),
    ExportResolution(
        id: 'uhd6k',
        label: '6K Studio 6144px',
        shortLabel: '6K',
        maxDimension: 6144),
    ExportResolution(
        id: 'uhd8k',
        label: '8K Ultra 7680px',
        shortLabel: '8K',
        maxDimension: 7680),
    ExportResolution(
        id: 'custom',
        label: 'Custom Size',
        shortLabel: 'Custom',
        maxDimension: 2048),
  ];

  static const List<String> supportedLanguages = [
    'English',
    'Hindi (हिन्दी)',
    'Telugu (తెలుగు)',
    'Spanish (Español)',
    'French (Français)',
    'German (Deutsch)',
    'Japanese (日本語)',
  ];
}
