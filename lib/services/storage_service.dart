import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/playlist.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _settingsKey = 'app_settings';
  static const String _playlistKey = 'current_playlist';
  static const String _channelHistoryKey = 'channel_history';
  static const String _favoritesKey = 'favorite_channels';

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Settings management
  Future<AppSettings> loadSettings() async {
    await initialize();
    final settingsJson = _prefs!.getString(_settingsKey);
    
    if (settingsJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(settingsJson);
        return AppSettings.fromJson(data);
      } catch (e) {
        // Return default settings if parsing fails
        return AppSettings.defaultSettings();
      }
    }
    
    return AppSettings.defaultSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    await initialize();
    final settingsJson = jsonEncode(settings.toJson());
    await _prefs!.setString(_settingsKey, settingsJson);
  }

  /// Playlist management
  Future<void> saveCurrentPlaylist(Playlist playlist) async {
    await initialize();
    final playlistJson = jsonEncode(playlist.toJson());
    await _prefs!.setString(_playlistKey, playlistJson);
  }

  Future<Playlist?> loadCurrentPlaylist() async {
    await initialize();
    final playlistJson = _prefs!.getString(_playlistKey);
    
    if (playlistJson != null) {
      try {
        final Map<String, dynamic> data = jsonDecode(playlistJson);
        return Playlist.fromJson(data);
      } catch (e) {
        return null;
      }
    }
    
    return null;
  }

  Future<void> clearCurrentPlaylist() async {
    await initialize();
    await _prefs!.remove(_playlistKey);
  }

  /// Channel history management
  Future<void> addToChannelHistory(String channelId) async {
    await initialize();
    final history = await getChannelHistory();
    
    // Remove if already exists to avoid duplicates
    history.removeWhere((id) => id == channelId);
    
    // Add to beginning
    history.insert(0, channelId);
    
    // Keep only last 50 channels
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }
    
    await _prefs!.setStringList(_channelHistoryKey, history);
  }

  Future<List<String>> getChannelHistory() async {
    await initialize();
    return _prefs!.getStringList(_channelHistoryKey) ?? [];
  }

  Future<void> clearChannelHistory() async {
    await initialize();
    await _prefs!.remove(_channelHistoryKey);
  }

  /// Favorites management
  Future<void> addToFavorites(String channelId) async {
    await initialize();
    final favorites = await getFavorites();
    
    if (!favorites.contains(channelId)) {
      favorites.add(channelId);
      await _prefs!.setStringList(_favoritesKey, favorites);
    }
  }

  Future<void> removeFromFavorites(String channelId) async {
    await initialize();
    final favorites = await getFavorites();
    
    if (favorites.contains(channelId)) {
      favorites.remove(channelId);
      await _prefs!.setStringList(_favoritesKey, favorites);
    }
  }

  Future<List<String>> getFavorites() async {
    await initialize();
    return _prefs!.getStringList(_favoritesKey) ?? [];
  }

  Future<bool> isFavorite(String channelId) async {
    final favorites = await getFavorites();
    return favorites.contains(channelId);
  }

  Future<void> clearFavorites() async {
    await initialize();
    await _prefs!.remove(_favoritesKey);
  }

  /// Generic preference methods
  Future<void> setString(String key, String value) async {
    await initialize();
    await _prefs!.setString(key, value);
  }

  Future<String?> getString(String key) async {
    await initialize();
    return _prefs!.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await initialize();
    await _prefs!.setBool(key, value);
  }

  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    await initialize();
    return _prefs!.getBool(key) ?? defaultValue;
  }

  Future<void> setInt(String key, int value) async {
    await initialize();
    await _prefs!.setInt(key, value);
  }

  Future<int> getInt(String key, {int defaultValue = 0}) async {
    await initialize();
    return _prefs!.getInt(key) ?? defaultValue;
  }

  Future<void> setDouble(String key, double value) async {
    await initialize();
    await _prefs!.setDouble(key, value);
  }

  Future<double> getDouble(String key, {double defaultValue = 0.0}) async {
    await initialize();
    return _prefs!.getDouble(key) ?? defaultValue;
  }

  Future<void> remove(String key) async {
    await initialize();
    await _prefs!.remove(key);
  }

  Future<void> clear() async {
    await initialize();
    await _prefs!.clear();
  }

  /// Backup and restore
  Future<Map<String, dynamic>> exportSettings() async {
    await initialize();
    final keys = _prefs!.getKeys();
    final export = <String, dynamic>{};
    
    for (final key in keys) {
      final value = _prefs!.get(key);
      export[key] = value;
    }
    
    return export;
  }

  Future<void> importSettings(Map<String, dynamic> settings) async {
    await initialize();
    
    for (final entry in settings.entries) {
      final key = entry.key;
      final value = entry.value;
      
      if (value is String) {
        await _prefs!.setString(key, value);
      } else if (value is bool) {
        await _prefs!.setBool(key, value);
      } else if (value is int) {
        await _prefs!.setInt(key, value);
      } else if (value is double) {
        await _prefs!.setDouble(key, value);
      } else if (value is List<String>) {
        await _prefs!.setStringList(key, value);
      }
    }
  }

  /// Cache management
  Future<int> getCacheSize() async {
    // This would typically calculate actual cache size
    // For now, return a placeholder
    return 0;
  }

  Future<void> clearCache() async {
    await initialize();
    final keysToRemove = _prefs!.getKeys()
        .where((key) => key.startsWith('cache_'))
        .toList();
    
    for (final key in keysToRemove) {
      await _prefs!.remove(key);
    }
  }
}