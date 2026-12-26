import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../data/models/collage_models.dart';
import '../data/services/draft_database.dart';

class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _onboardingDone = false;
  bool _isPro = false;
  bool _adsRemoved = false;
  String _resolutionId = 'hd';
  bool _highQuality = true;
  String _language = 'English';
  String _savePath = AppConstants.defaultSavePath;
  int _cacheBytes = 48128; // ~47 KB initial cache
  String _userName = 'Guest Creator';
  bool _isSignedIn = false;
  int _savedCreationsCount = 12;
  final List<String> _importedFonts = [];
  List<CollageDraft> _drafts = [];

  ThemeMode get themeMode => _themeMode;
  bool get onboardingDone => _onboardingDone;
  bool get isPro => _isPro;
  bool get adsRemoved => _adsRemoved;
  String get resolutionId => _resolutionId;
  bool get highQuality => _highQuality;
  String get language => _language;
  String get savePath => _savePath;
  int get cacheBytes => _cacheBytes;
  String get userName => _userName;
  bool get isSignedIn => _isSignedIn;
  int get savedCreationsCount => _savedCreationsCount;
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
    _isPro = prefs.getBool('isPro') ?? false;
    _adsRemoved = prefs.getBool('adsRemoved') ?? _isPro;
    _resolutionId = prefs.getString('resolutionId') ?? 'hd';
    _highQuality = prefs.getBool('highQuality') ?? true;
    _language = prefs.getString('language') ?? 'English';
    _savePath = prefs.getString('savePath') ?? AppConstants.defaultSavePath;
    _savedCreationsCount = prefs.getInt('savedCreationsCount') ?? 12;
    final themeIndex = prefs.getInt('themeMode') ?? 0;
    _themeMode = ThemeMode.values[themeIndex.clamp(0, 2)];
    await loadDrafts();
    notifyListeners();
  }

  Future<void> loadDrafts() async {
    try {
      _drafts = await DraftDatabase.instance.getAllDrafts();
      notifyListeners();
    } catch (_) {
      // Ignore if running in widget tests without sqflite platform channel
    }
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

  Future<void> upgradeToPro() async {
    _isPro = true;
    _adsRemoved = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPro', true);
    await prefs.setBool('adsRemoved', true);
    notifyListeners();
  }

  Future<void> restorePurchases() async {
    // Simulated restore hook for Google Play Billing
    notifyListeners();
  }

  Future<void> setResolution(String id) async {
    _resolutionId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('resolutionId', id);
    notifyListeners();
  }

  Future<void> setHighQuality(bool value) async {
    _highQuality = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('highQuality', value);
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

  void toggleRemoveAds(bool value) {
    if (_isPro) {
      _adsRemoved = true;
    } else {
      _adsRemoved = value;
    }
    notifyListeners();
  }

  void clearCache() {
    _cacheBytes = 0;
    notifyListeners();
  }

  void incrementSavedCreations() async {
    _savedCreationsCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('savedCreationsCount', _savedCreationsCount);
    notifyListeners();
  }

  void toggleGoogleSignIn() {
    _isSignedIn = !_isSignedIn;
    _userName = _isSignedIn ? 'Alex Rivera' : 'Guest Creator';
    notifyListeners();
  }

  void addImportedFont(String fontName) {
    if (!_importedFonts.contains(fontName)) {
      _importedFonts.add(fontName);
      notifyListeners();
    }
  }
}
