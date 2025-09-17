import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  
  AppSettings _settings = AppSettings.defaultSettings();
  bool _isLoading = false;
  String? _error;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize settings from storage
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _settings = await _storageService.loadSettings();
      _error = null;
    } catch (e) {
      _error = 'Erreur lors du chargement des paramètres: $e';
      _settings = AppSettings.defaultSettings();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update settings
  Future<void> updateSettings(AppSettings newSettings) async {
    try {
      await _storageService.saveSettings(newSettings);
      _settings = newSettings;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Erreur lors de la sauvegarde: $e';
      notifyListeners();
    }
  }

  /// Update playlist URL
  Future<void> setPlaylistUrl(String url) async {
    final newSettings = _settings.setPlaylistUrl(url);
    await updateSettings(newSettings);
  }

  /// Update playlist local path
  Future<void> setPlaylistPath(String path) async {
    final newSettings = _settings.setPlaylistPath(path);
    await updateSettings(newSettings);
  }

  /// Clear playlist source
  Future<void> clearPlaylistSource() async {
    final newSettings = _settings.clearPlaylistSource();
    await updateSettings(newSettings);
  }

  /// Toggle parental control
  Future<void> toggleParentalControl(bool enabled) async {
    final newSettings = _settings.copyWith(parentalControlEnabled: enabled);
    await updateSettings(newSettings);
  }

  /// Update parental control PIN
  Future<void> setParentalControlPin(String pin) async {
    final newSettings = _settings.copyWith(parentalControlPin: pin);
    await updateSettings(newSettings);
  }

  /// Verify parental control PIN
  bool verifyPin(String pin) {
    return _settings.parentalControlPin == pin;
  }

  /// Add blocked category
  Future<void> addBlockedCategory(String category) async {
    final newSettings = _settings.addBlockedCategory(category);
    await updateSettings(newSettings);
  }

  /// Remove blocked category
  Future<void> removeBlockedCategory(String category) async {
    final newSettings = _settings.removeBlockedCategory(category);
    await updateSettings(newSettings);
  }

  /// Update volume
  Future<void> setVolume(double volume) async {
    final newSettings = _settings.copyWith(volume: volume.clamp(0.0, 1.0));
    await updateSettings(newSettings);
  }

  /// Update last channel
  Future<void> setLastChannel(String channelId) async {
    if (!_settings.rememberLastChannel) return;
    
    final newSettings = _settings.copyWith(lastChannelId: channelId);
    await updateSettings(newSettings);
  }

  /// Update selected category
  Future<void> setSelectedCategory(String category) async {
    final newSettings = _settings.copyWith(selectedCategory: category);
    await updateSettings(newSettings);
  }

  /// Toggle auto load playlist
  Future<void> toggleAutoLoadPlaylist(bool enabled) async {
    final newSettings = _settings.copyWith(autoLoadPlaylist: enabled);
    await updateSettings(newSettings);
  }

  /// Toggle remember last channel
  Future<void> toggleRememberLastChannel(bool enabled) async {
    final newSettings = _settings.copyWith(rememberLastChannel: enabled);
    await updateSettings(newSettings);
  }

  /// Toggle show channel logos
  Future<void> toggleShowChannelLogos(bool enabled) async {
    final newSettings = _settings.copyWith(showChannelLogos: enabled);
    await updateSettings(newSettings);
  }

  /// Toggle background play
  Future<void> toggleBackgroundPlay(bool enabled) async {
    final newSettings = _settings.copyWith(enableBackgroundPlay: enabled);
    await updateSettings(newSettings);
  }

  /// Toggle hardware decoding
  Future<void> toggleHardwareDecoding(bool enabled) async {
    final newSettings = _settings.copyWith(useHardwareDecoding: enabled);
    await updateSettings(newSettings);
  }

  /// Update buffer size
  Future<void> setBufferSize(int size) async {
    final newSettings = _settings.copyWith(bufferSize: size.clamp(512, 4096));
    await updateSettings(newSettings);
  }

  /// Reset to default settings
  Future<void> resetToDefaults() async {
    await updateSettings(AppSettings.defaultSettings());
  }

  /// Export settings
  Future<Map<String, dynamic>> exportSettings() async {
    return await _storageService.exportSettings();
  }

  /// Import settings
  Future<void> importSettings(Map<String, dynamic> settingsData) async {
    try {
      await _storageService.importSettings(settingsData);
      await initialize(); // Reload settings
    } catch (e) {
      _error = 'Erreur lors de l\'importation: $e';
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Check if category is blocked
  bool isCategoryBlocked(String? category) {
    return _settings.isCategoryBlocked(category);
  }

  /// Get blocked categories list
  List<String> get blockedCategories => _settings.blockedCategories;

  /// Check if parental control is active for category
  bool requiresParentalControl(String? category) {
    return _settings.parentalControlEnabled && isCategoryBlocked(category);
  }
}