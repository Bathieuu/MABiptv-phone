import 'channel.dart';

class Playlist {
  final String id;
  final String name;
  final String source; // URL or file path
  final DateTime createdAt;
  final DateTime lastUpdated;
  final List<Channel> channels;
  final Map<String, List<Channel>> categorizedChannels;
  final int totalChannels;
  final bool isLocal;
  final String? description;

  Playlist({
    required this.id,
    required this.name,
    required this.source,
    required this.createdAt,
    required this.lastUpdated,
    required this.channels,
    this.description,
    this.isLocal = false,
  }) : categorizedChannels = _categorizeChannels(channels),
       totalChannels = channels.length;

  static Map<String, List<Channel>> _categorizeChannels(List<Channel> channels) {
    final Map<String, List<Channel>> categorized = {};
    
    for (final channel in channels) {
      final category = channel.category ?? 'Général';
      final categoryKey = category.toLowerCase();
      
      if (!categorized.containsKey(categoryKey)) {
        categorized[categoryKey] = [];
      }
      categorized[categoryKey]!.add(channel);
    }
    
    // Sort categories alphabetically
    final sortedCategories = Map.fromEntries(
      categorized.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
    );
    
    return sortedCategories;
  }

  List<String> get categories {
    return categorizedChannels.keys.toList();
  }

  List<Channel> getChannelsByCategory(String category) {
    return categorizedChannels[category.toLowerCase()] ?? [];
  }

  Channel? findChannelById(String id) {
    return channels.where((channel) => channel.id == id).firstOrNull;
  }

  List<Channel> searchChannels(String query) {
    if (query.isEmpty) return channels;
    
    final lowerQuery = query.toLowerCase();
    return channels.where((channel) {
      return channel.name.toLowerCase().contains(lowerQuery) ||
             (channel.group?.toLowerCase().contains(lowerQuery) ?? false) ||
             (channel.category?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  factory Playlist.fromM3U(String content, String source, {String? name}) {
    final lines = content.split('\n').map((line) => line.trim()).toList();
    final channels = <Channel>[];
    
    String? currentExtinf;
    int channelIndex = 0;
    
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      
      if (line.startsWith('#EXTINF:')) {
        currentExtinf = line;
      } else if (line.isNotEmpty && 
                 !line.startsWith('#') && 
                 currentExtinf != null) {
        // This is a URL line following an EXTINF
        final channel = Channel.fromM3ULine(currentExtinf, line, index: channelIndex);
        channels.add(channel);
        channelIndex++;
        currentExtinf = null;
      }
    }
    
    final now = DateTime.now();
    final playlistName = name ?? _extractPlaylistName(source);
    
    return Playlist(
      id: 'playlist_${now.millisecondsSinceEpoch}',
      name: playlistName,
      source: source,
      createdAt: now,
      lastUpdated: now,
      channels: channels,
      isLocal: !source.startsWith('http'),
    );
  }

  static String _extractPlaylistName(String source) {
    if (source.startsWith('http')) {
      final uri = Uri.tryParse(source);
      return uri?.pathSegments.isNotEmpty == true 
          ? uri!.pathSegments.last.split('.').first
          : 'Playlist en ligne';
    } else {
      return source.split('/').last.split('.').first;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'source': source,
      'createdAt': createdAt.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
      'channels': channels.map((c) => c.toJson()).toList(),
      'description': description,
      'isLocal': isLocal,
    };
  }

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final channelsJson = json['channels'] as List<dynamic>? ?? [];
    final channels = channelsJson
        .map((c) => Channel.fromJson(c as Map<String, dynamic>))
        .toList();
    
    return Playlist(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      source: json['source'] ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      lastUpdated: DateTime.tryParse(json['lastUpdated'] ?? '') ?? DateTime.now(),
      channels: channels,
      description: json['description'],
      isLocal: json['isLocal'] ?? false,
    );
  }

  Playlist copyWith({
    String? id,
    String? name,
    String? source,
    DateTime? createdAt,
    DateTime? lastUpdated,
    List<Channel>? channels,
    String? description,
    bool? isLocal,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      channels: channels ?? this.channels,
      description: description ?? this.description,
      isLocal: isLocal ?? this.isLocal,
    );
  }

  @override
  String toString() {
    return 'Playlist(name: $name, channels: ${channels.length}, source: $source)';
  }
}