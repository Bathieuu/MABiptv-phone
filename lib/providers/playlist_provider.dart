import 'package:flutter/foundation.dart';
import '../models/playlist.dart';
import '../models/channel.dart';
import '../services/playlist_service.dart';
import '../services/storage_service.dart';

enum PlaylistLoadStatus {
  idle,
  loading,
  loaded,
  error,
  empty,
}

class PlaylistProvider extends ChangeNotifier {
  final PlaylistService _playlistService = PlaylistService();
  final StorageService _storageService = StorageService();

  Playlist? _currentPlaylist;
  PlaylistLoadStatus _status = PlaylistLoadStatus.idle;
  String? _error;
  double _loadProgress = 0.0;
  
  String _selectedCategory = 'all';
  String _searchQuery = '';
  List<String> _favoriteChannelIds = [];
  List<String> _channelHistory = [];

  // Getters
  Playlist? get currentPlaylist => _currentPlaylist;
  PlaylistLoadStatus get status => _status;
  String? get error => _error;
  double get loadProgress => _loadProgress;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  List<String> get favoriteChannelIds => _favoriteChannelIds;
  List<String> get channelHistory => _channelHistory;

  bool get hasPlaylist => _currentPlaylist != null;
  bool get isLoading => _status == PlaylistLoadStatus.loading;
  bool get hasError => _status == PlaylistLoadStatus.error;
  bool get isEmpty => _status == PlaylistLoadStatus.empty;

  List<String> get categories {
    if (_currentPlaylist == null) return [];
    return ['all', ..._currentPlaylist!.categories];
  }

  List<Channel> get filteredChannels {
    if (_currentPlaylist == null) return [];
    
    List<Channel> channels;
    
    // Filter by category
    if (_selectedCategory == 'all') {
      channels = _currentPlaylist!.channels;
    } else if (_selectedCategory == 'favorites') {
      channels = _currentPlaylist!.channels
          .where((channel) => _favoriteChannelIds.contains(channel.id))
          .toList();
    } else {
      channels = _currentPlaylist!.getChannelsByCategory(_selectedCategory);
    }
    
    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      channels = _currentPlaylist!.searchChannels(_searchQuery);
    }
    
    return channels;
  }

  int get totalChannels => _currentPlaylist?.totalChannels ?? 0;
  int get filteredChannelCount => filteredChannels.length;

  /// Initialize provider
  Future<void> initialize() async {
    await _loadFavorites();
    await _loadChannelHistory();
    await _loadCachedPlaylist();
    
    // Load default playlist if no playlist is loaded
    if (!hasPlaylist) {
      await loadFromUrl('https://le-daron-dans-lbon.netlify.app/list.m3u', name: 'Playlist par défaut');
    }
  }

  /// Load playlist from URL
  Future<void> loadFromUrl(String url, {String? name}) async {
    _setStatus(PlaylistLoadStatus.loading);
    _setProgress(0.0);
    
    try {
      _setProgress(0.3);
      final playlist = await _playlistService.loadFromUrl(url, name: name);
      
      _setProgress(0.8);
      await _setCurrentPlaylist(playlist);
      
      _setProgress(1.0);
      _setStatus(PlaylistLoadStatus.loaded);
    } catch (e) {
      _setError('Erreur lors du chargement de l\'URL: $e');
    }
  }

  /// Load playlist from local file
  Future<void> loadFromFile(String filePath, {String? name}) async {
    _setStatus(PlaylistLoadStatus.loading);
    _setProgress(0.0);
    
    try {
      _setProgress(0.3);
      final playlist = await _playlistService.loadFromFile(filePath, name: name);
      
      _setProgress(0.8);
      await _setCurrentPlaylist(playlist);
      
      _setProgress(1.0);
      _setStatus(PlaylistLoadStatus.loaded);
    } catch (e) {
      _setError('Erreur lors du chargement du fichier: $e');
    }
  }

  /// Set current playlist
  Future<void> _setCurrentPlaylist(Playlist playlist) async {
    _currentPlaylist = playlist;
    
    // Save to storage
    await _storageService.saveCurrentPlaylist(playlist);
    
    // Reset filters
    _selectedCategory = 'all';
    _searchQuery = '';
    
    // Check if playlist is empty
    if (playlist.channels.isEmpty) {
      _setStatus(PlaylistLoadStatus.empty);
    }
  }

  /// Load cached playlist
  Future<void> _loadCachedPlaylist() async {
    try {
      final cachedPlaylist = await _storageService.loadCurrentPlaylist();
      if (cachedPlaylist != null) {
        _currentPlaylist = cachedPlaylist;
        _setStatus(PlaylistLoadStatus.loaded);
      }
    } catch (e) {
      // Ignore cache loading errors
    }
  }

  /// Clear current playlist
  Future<void> clearPlaylist() async {
    _currentPlaylist = null;
    _selectedCategory = 'all';
    _searchQuery = '';
    _setStatus(PlaylistLoadStatus.idle);
    
    await _storageService.clearCurrentPlaylist();
    notifyListeners();
  }

  /// Set selected category
  void setSelectedCategory(String category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      notifyListeners();
    }
  }

  /// Set search query
  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      notifyListeners();
    }
  }

  /// Clear search
  void clearSearch() {
    setSearchQuery('');
  }

  /// Get channel by ID
  Channel? getChannelById(String id) {
    return _currentPlaylist?.findChannelById(id);
  }

  /// Refresh playlist
  Future<void> refreshPlaylist() async {
    if (_currentPlaylist == null) return;
    
    final source = _currentPlaylist!.source;
    
    if (source.startsWith('http')) {
      await loadFromUrl(source, name: _currentPlaylist!.name);
    } else {
      await loadFromFile(source, name: _currentPlaylist!.name);
    }
  }

  /// Favorites management
  Future<void> _loadFavorites() async {
    _favoriteChannelIds = await _storageService.getFavorites();
  }

  Future<void> toggleFavorite(String channelId) async {
    if (_favoriteChannelIds.contains(channelId)) {
      await _storageService.removeFromFavorites(channelId);
      _favoriteChannelIds.remove(channelId);
    } else {
      await _storageService.addToFavorites(channelId);
      _favoriteChannelIds.add(channelId);
    }
    notifyListeners();
  }

  bool isFavorite(String channelId) {
    return _favoriteChannelIds.contains(channelId);
  }

  List<Channel> get favoriteChannels {
    if (_currentPlaylist == null) return [];
    return _currentPlaylist!.channels
        .where((channel) => _favoriteChannelIds.contains(channel.id))
        .toList();
  }

  /// Channel history management
  Future<void> _loadChannelHistory() async {
    _channelHistory = await _storageService.getChannelHistory();
  }

  Future<void> addToHistory(String channelId) async {
    await _storageService.addToChannelHistory(channelId);
    await _loadChannelHistory();
    notifyListeners();
  }

  List<Channel> get recentChannels {
    if (_currentPlaylist == null) return [];
    return _channelHistory
        .map((id) => _currentPlaylist!.findChannelById(id))
        .where((channel) => channel != null)
        .cast<Channel>()
        .toList();
  }

  /// Utility methods
  void _setStatus(PlaylistLoadStatus status) {
    _status = status;
    if (status != PlaylistLoadStatus.loading) {
      _setProgress(0.0);
    }
    notifyListeners();
  }

  void _setProgress(double progress) {
    _loadProgress = progress.clamp(0.0, 1.0);
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    _setStatus(PlaylistLoadStatus.error);
  }

  void clearError() {
    _error = null;
    if (_status == PlaylistLoadStatus.error) {
      _setStatus(PlaylistLoadStatus.idle);
    }
  }

  /// Get channels by group
  Map<String, List<Channel>> get channelsByGroup {
    if (_currentPlaylist == null) return {};
    return _currentPlaylist!.categorizedChannels;
  }

  /// Get statistics
  Map<String, int> get statistics {
    if (_currentPlaylist == null) {
      return {
        'total': 0,
        'categories': 0,
        'favorites': 0,
        'recent': 0,
      };
    }
    
    return {
      'total': _currentPlaylist!.totalChannels,
      'categories': _currentPlaylist!.categories.length,
      'favorites': _favoriteChannelIds.length,
      'recent': _channelHistory.length,
    };
  }
}