class AppSettings {
  final String? playlistUrl;
  final String? playlistPath;
  final bool parentalControlEnabled;
  final String parentalControlPin;
  final List<String> blockedCategories;
  final bool autoLoadPlaylist;
  final double volume;
  final bool rememberLastChannel;
  final String? lastChannelId;
  final String selectedCategory;
  final bool showChannelLogos;
  final bool enableBackgroundPlay;
  final int bufferSize;
  final bool useHardwareDecoding;
  final String defaultPlaylistUrl;
  final Map<String, dynamic> customSettings;

  const AppSettings({
    this.playlistUrl,
    this.playlistPath,
    this.parentalControlEnabled = false,
    this.parentalControlPin = '4321',
    this.blockedCategories = const [],
    this.autoLoadPlaylist = true,
    this.volume = 0.8,
    this.rememberLastChannel = true,
    this.lastChannelId,
    this.selectedCategory = 'all',
    this.showChannelLogos = true,
    this.enableBackgroundPlay = false,
    this.bufferSize = 1024,
    this.useHardwareDecoding = true,
    this.defaultPlaylistUrl = 'https://le-daron-dans-lbon.netlify.app/list.m3u',
    this.customSettings = const {},
  });

  bool get hasPlaylistSource => 
      (playlistUrl != null && playlistUrl!.isNotEmpty) ||
      (playlistPath != null && playlistPath!.isNotEmpty);

  String? get activePlaylistSource => playlistUrl ?? playlistPath;

  bool get isOnlinePlaylist => 
      playlistUrl != null && playlistUrl!.startsWith('http');

  factory AppSettings.defaultSettings() {
    return const AppSettings(
      playlistUrl: 'https://le-daron-dans-lbon.netlify.app/list.m3u',
      parentalControlPin: '4321',
      autoLoadPlaylist: true,
      volume: 0.8,
      rememberLastChannel: true,
      selectedCategory: 'all',
      showChannelLogos: true,
      enableBackgroundPlay: false,
      bufferSize: 1024,
      useHardwareDecoding: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playlistUrl': playlistUrl,
      'playlistPath': playlistPath,
      'parentalControlEnabled': parentalControlEnabled,
      'parentalControlPin': parentalControlPin,
      'blockedCategories': blockedCategories,
      'autoLoadPlaylist': autoLoadPlaylist,
      'volume': volume,
      'rememberLastChannel': rememberLastChannel,
      'lastChannelId': lastChannelId,
      'selectedCategory': selectedCategory,
      'showChannelLogos': showChannelLogos,
      'enableBackgroundPlay': enableBackgroundPlay,
      'bufferSize': bufferSize,
      'useHardwareDecoding': useHardwareDecoding,
      'defaultPlaylistUrl': defaultPlaylistUrl,
      'customSettings': customSettings,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      playlistUrl: json['playlistUrl'],
      playlistPath: json['playlistPath'],
      parentalControlEnabled: json['parentalControlEnabled'] ?? false,
      parentalControlPin: json['parentalControlPin'] ?? '4321',
      blockedCategories: List<String>.from(json['blockedCategories'] ?? []),
      autoLoadPlaylist: json['autoLoadPlaylist'] ?? true,
      volume: (json['volume'] as num?)?.toDouble() ?? 0.8,
      rememberLastChannel: json['rememberLastChannel'] ?? true,
      lastChannelId: json['lastChannelId'],
      selectedCategory: json['selectedCategory'] ?? 'all',
      showChannelLogos: json['showChannelLogos'] ?? true,
      enableBackgroundPlay: json['enableBackgroundPlay'] ?? false,
      bufferSize: json['bufferSize'] ?? 1024,
      useHardwareDecoding: json['useHardwareDecoding'] ?? true,
      defaultPlaylistUrl: json['defaultPlaylistUrl'] ?? '',
      customSettings: Map<String, dynamic>.from(json['customSettings'] ?? {}),
    );
  }

  AppSettings copyWith({
    String? playlistUrl,
    String? playlistPath,
    bool? parentalControlEnabled,
    String? parentalControlPin,
    List<String>? blockedCategories,
    bool? autoLoadPlaylist,
    double? volume,
    bool? rememberLastChannel,
    String? lastChannelId,
    String? selectedCategory,
    bool? showChannelLogos,
    bool? enableBackgroundPlay,
    int? bufferSize,
    bool? useHardwareDecoding,
    String? defaultPlaylistUrl,
    Map<String, dynamic>? customSettings,
  }) {
    return AppSettings(
      playlistUrl: playlistUrl ?? this.playlistUrl,
      playlistPath: playlistPath ?? this.playlistPath,
      parentalControlEnabled: parentalControlEnabled ?? this.parentalControlEnabled,
      parentalControlPin: parentalControlPin ?? this.parentalControlPin,
      blockedCategories: blockedCategories ?? this.blockedCategories,
      autoLoadPlaylist: autoLoadPlaylist ?? this.autoLoadPlaylist,
      volume: volume ?? this.volume,
      rememberLastChannel: rememberLastChannel ?? this.rememberLastChannel,
      lastChannelId: lastChannelId ?? this.lastChannelId,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      showChannelLogos: showChannelLogos ?? this.showChannelLogos,
      enableBackgroundPlay: enableBackgroundPlay ?? this.enableBackgroundPlay,
      bufferSize: bufferSize ?? this.bufferSize,
      useHardwareDecoding: useHardwareDecoding ?? this.useHardwareDecoding,
      defaultPlaylistUrl: defaultPlaylistUrl ?? this.defaultPlaylistUrl,
      customSettings: customSettings ?? this.customSettings,
    );
  }

  AppSettings clearPlaylistSource() {
    return copyWith(
      playlistUrl: null,
      playlistPath: null,
    );
  }

  AppSettings setPlaylistUrl(String url) {
    return copyWith(
      playlistUrl: url,
      playlistPath: null, // Clear local path when setting URL
    );
  }

  AppSettings setPlaylistPath(String path) {
    return copyWith(
      playlistPath: path,
      playlistUrl: null, // Clear URL when setting local path
    );
  }

  bool isCategoryBlocked(String? category) {
    if (!parentalControlEnabled || category == null) return false;
    return blockedCategories.contains(category.toLowerCase());
  }

  AppSettings addBlockedCategory(String category) {
    if (blockedCategories.contains(category.toLowerCase())) return this;
    
    return copyWith(
      blockedCategories: [...blockedCategories, category.toLowerCase()],
    );
  }

  AppSettings removeBlockedCategory(String category) {
    final newBlockedCategories = blockedCategories
        .where((c) => c != category.toLowerCase())
        .toList();
    
    return copyWith(blockedCategories: newBlockedCategories);
  }

  @override
  String toString() {
    return 'AppSettings(playlistSource: $activePlaylistSource, parentalControl: $parentalControlEnabled)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
        other.playlistUrl == playlistUrl &&
        other.playlistPath == playlistPath &&
        other.parentalControlEnabled == parentalControlEnabled &&
        other.parentalControlPin == parentalControlPin;
  }

  @override
  int get hashCode {
    return Object.hash(
      playlistUrl,
      playlistPath,
      parentalControlEnabled,
      parentalControlPin,
    );
  }
}