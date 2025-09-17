class Channel {
  final String id;
  final String name;
  final String url;
  final String? logoUrl;
  final String? group;
  final String? category;
  final Map<String, String> attributes;
  final int? duration;
  final bool isLive;

  Channel({
    required this.id,
    required this.name,
    required this.url,
    this.logoUrl,
    this.group,
    this.category,
    this.attributes = const {},
    this.duration,
    this.isLive = true,
  });

  factory Channel.fromM3ULine(String info, String url, {int index = 0}) {
    final attributes = <String, String>{};
    String name = '';
    String? logoUrl;
    String? group;
    String? category;
    int? duration;

    // Parse EXTINF line: #EXTINF:duration,name
    final extinfMatch = RegExp(r'#EXTINF:(-?\d+(?:\.\d+)?),(.*)').firstMatch(info);
    if (extinfMatch != null) {
      duration = int.tryParse(extinfMatch.group(1) ?? '0');
      name = extinfMatch.group(2) ?? '';
    }

    // Parse attributes like tvg-logo, group-title, etc.
    final attributeRegex = RegExp(r'(\w+(?:-\w+)*)="([^"]*)"');
    final matches = attributeRegex.allMatches(info);
    
    for (final match in matches) {
      final key = match.group(1);
      final value = match.group(2);
      if (key != null && value != null) {
        attributes[key] = value;
        
        switch (key.toLowerCase()) {
          case 'tvg-logo':
            logoUrl = value;
            break;
          case 'group-title':
            group = value;
            break;
          case 'tvg-name':
            if (name.isEmpty) name = value;
            break;
        }
      }
    }

    // Extract name from the end of EXTINF line if not found in attributes
    if (name.isNotEmpty && name.contains(',')) {
      final parts = name.split(',');
      if (parts.length > 1) {
        name = parts.sublist(1).join(',').trim();
      }
    }

    // Generate category from group or use default
    category = group?.toLowerCase().replaceAll(' ', '_') ?? 'general';

    return Channel(
      id: 'channel_$index',
      name: name.trim(),
      url: url.trim(),
      logoUrl: logoUrl,
      group: group,
      category: category,
      attributes: attributes,
      duration: duration,
      isLive: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'url': url,
      'logoUrl': logoUrl,
      'group': group,
      'category': category,
      'attributes': attributes,
      'duration': duration,
      'isLive': isLive,
    };
  }

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      url: json['url'] ?? '',
      logoUrl: json['logoUrl'],
      group: json['group'],
      category: json['category'],
      attributes: Map<String, String>.from(json['attributes'] ?? {}),
      duration: json['duration'],
      isLive: json['isLive'] ?? true,
    );
  }

  Channel copyWith({
    String? id,
    String? name,
    String? url,
    String? logoUrl,
    String? group,
    String? category,
    Map<String, String>? attributes,
    int? duration,
    bool? isLive,
  }) {
    return Channel(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      logoUrl: logoUrl ?? this.logoUrl,
      group: group ?? this.group,
      category: category ?? this.category,
      attributes: attributes ?? this.attributes,
      duration: duration ?? this.duration,
      isLive: isLive ?? this.isLive,
    );
  }

  @override
  String toString() {
    return 'Channel(id: $id, name: $name, url: $url, group: $group)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Channel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}