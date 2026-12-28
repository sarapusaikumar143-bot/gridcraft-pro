import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../data/models/collage_models.dart';
import '../data/services/draft_database.dart';

class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _onboardingDone = false;

  // All studio features are unlocked (no subscriptions/ads)
  final bool isPro = true;
  final bool adsRemoved = true;

  String _resolutionId = 'uhd4k';
  String _exportFormat = 'JPG';
  int _qualityPercent = 90;
  int _customWidth = 3840;
  int _customHeight = 3840;
  bool _aiUpscaleDefault = true;
  String _googleApiKey = '';
  String _language = 'English';
  String _savePath = AppConstants.defaultSavePath;
  int _cacheBytes = 48128;
  String _userName = 'Creative Studio';
  String _userBio = 'Collage Artist • 4K/8K AI Studio';
  bool _isSignedIn = false;
  int _savedCreationsCount = 12;
  int _editedPhotosCount = 8;
  final List<String> _importedFonts = [];
  List<CollageDraft> _drafts = [];

  ThemeMode get themeMode => _themeMode;
  bool get onboardingDone => _onboardingDone;
  String get resolutionId => _resolutionId;
  String get exportFormat => _exportFormat;
  int get qualityPercent => _qualityPercent;
  int get customWidth => _customWidth;
  int get customHeight => _customHeight;
  bool get aiUpscaleDefault => _aiUpscaleDefault;
  String get googleApiKey => _googleApiKey;
  bool get hasGoogleApiKey => _googleApiKey.trim().isNotEmpty;
  bool get highQuality => _qualityPercent >= 90;
  String get language => _language;
  String get savePath => _savePath;
  int get cacheBytes => _cacheBytes;
  String get userName => _userName;
  String get userBio => _userBio;
  bool get isSignedIn => _isSignedIn;
  int get savedCreationsCount => _savedCreationsCount;
  int get editedPhotosCount => _editedPhotosCount;
  List<String> get importedFonts => List.unmodifiable(_importedFonts);
  List<CollageDraft> get drafts => List.unmodifiable(_drafts);

  String get formattedCacheSize {
    if (_cacheBytes == 0) return '0 B';
    if (_cacheBytes < 1024) return '$_cacheBytes B';
    final kb = (_cacheBytes / 1024).round();
    if (kb < 1024) return '$kb KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool('onboardingDone') ?? false;
    _resolutionId = prefs.getString('resolutionId') ?? 'uhd4k';
    _exportFormat = prefs.getString('exportFormat') ?? 'JPG';
    _qualityPercent = prefs.getInt('qualityPercent') ?? 90;
    _customWidth = prefs.getInt('customWidth') ?? 3840;
    _customHeight = prefs.getInt('customHeight') ?? 3840;
    _aiUpscaleDefault = prefs.getBool('aiUpscaleDefault') ?? true;
    _googleApiKey = prefs.getString('googleApiKey') ?? '';
    _language = prefs.getString('language') ?? 'English';
    _savePath = prefs.getString('savePath') ?? AppConstants.defaultSavePath;
    _userName = prefs.getString('userName') ?? 'Creative Studio';
    _userBio = prefs.getString('userBio') ?? 'Collage Artist • 4K/8K AI Studio';
    _savedCreationsCount = prefs.getInt('savedCreationsCount') ?? 12;
    _editedPhotosCount = prefs.getInt('editedPhotosCount') ?? 8;
    final themeIndex = prefs.getInt('themeMode') ?? 0;
    _themeMode = ThemeMode.values[themeIndex.clamp(0, 2)];
    await loadDrafts();
    notifyListeners();
  }

  Future<void> loadDrafts() async {
    try {
      _drafts = await DraftDatabase.instance.getAllDrafts();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> saveDraft(CollageDraft draft) async {
    try {
      await DraftDatabase.instance.saveDraft(draft);
      await loadDrafts();
    } catch (_) {
      _drafts.removeWhere((d) => d.id == draft.id);
      _drafts.insert(0, draft);
      notifyListeners();
    }
  }

  Future<void> deleteDraft(String id) async {
    try {
      await DraftDatabase.instance.deleteDraft(id);
      await loadDrafts();
    } catch (_) {
      _drafts.removeWhere((d) => d.id == id);
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingDone', true);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', mode.index);
    notifyListeners();
  }

  Future<void> setResolution(String id) async {
    _resolutionId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('resolutionId', id);
    notifyListeners();
  }

  Future<void> setExportFormat(String format) async {
    _exportFormat = format;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('exportFormat', format);
    notifyListeners();
  }

  Future<void> setQualityPercent(int percent) async {
    _qualityPercent = percent;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('qualityPercent', percent);
    notifyListeners();
  }

  Future<void> setAiUpscaleDefault(bool enabled) async {
    _aiUpscaleDefault = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('aiUpscaleDefault', enabled);
    notifyListeners();
  }

  Future<void> setGoogleApiKey(String key) async {
    _googleApiKey = key.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('googleApiKey', _googleApiKey);
    notifyListeners();
  }

  Future<void> setCustomSize(int width, int height) async {
    _customWidth = width.clamp(256, 7680);
    _customHeight = height.clamp(256, 7680);
    _resolutionId = 'custom';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('customWidth', _customWidth);
    await prefs.setInt('customHeight', _customHeight);
    await prefs.setString('resolutionId', 'custom');
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    notifyListeners();
  }

  Future<void> setSavePath(String path) async {
    _savePath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('savePath', path);
    notifyListeners();
  }

  Future<void> updateProfile({required String name, required String bio}) async {
    _userName = name;
    _userBio = bio;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    await prefs.setString('userBio', bio);
    notifyListeners();
  }

  void clearCache() {
    _cacheBytes = 0;
    notifyListeners();
  }

  Future<void> incrementSavedCreations() async {
    _savedCreationsCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('savedCreationsCount', _savedCreationsCount);
    notifyListeners();
  }

  Future<void> incrementEditedPhotos() async {
    _editedPhotosCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('editedPhotosCount', _editedPhotosCount);
    notifyListeners();
  }

  void toggleGoogleSignIn() {
    _isSignedIn = !_isSignedIn;
    if (_isSignedIn && _userName == 'Creative Studio') {
      _userName = 'Alex Rivera';
    }
    notifyListeners();
  }

  void addImportedFont(String fontName) {
    if (!_importedFonts.contains(fontName)) {
      _importedFonts.add(fontName);
      notifyListeners();
    }
  }
}
