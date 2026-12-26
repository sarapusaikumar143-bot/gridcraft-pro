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
  final int maxDimension;

  const ExportResolution({
    required this.id,
    required this.label,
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

class AppConstants {
  AppConstants._();

  static const String appName = 'GridCraft Pro';
  static const String tagline = 'Transform Moments into Masterpieces';
  static const String appVersion = '3.0.0 (Build 300)';
  static const int maxCollagePhotos = 200;
  static const String defaultSavePath =
      '/storage/emulated/0/Pictures/GridCraftPro';

  static const List<String> exportFormats = ['JPG', 'PNG', 'WEBP'];

  static const List<ExportQualityOption> qualityOptions = [
    ExportQualityOption(id: 'standard', label: 'Standard (75%)', percent: 75),
    ExportQualityOption(id: 'high', label: 'High Detail (90%)', percent: 90),
    ExportQualityOption(id: 'lossless', label: 'Ultra (100%)', percent: 100),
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
        id: 'standard', label: 'Standard 1080px', maxDimension: 1080),
    ExportResolution(id: 'hd', label: 'HD 2048px', maxDimension: 2048),
    ExportResolution(id: 'uhd4k', label: '4K 4096px', maxDimension: 4096),
    ExportResolution(id: 'uhd6k', label: 'Ultra HD 6144px', maxDimension: 6144),
    ExportResolution(id: 'custom', label: 'Custom Size', maxDimension: 2048),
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
