import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../models/playlist.dart';

enum PlaylistLoadStatus {
  loading,
  loaded,
  error,
  empty,
}

class PlaylistService {
  static final PlaylistService _instance = PlaylistService._internal();
  factory PlaylistService() => _instance;
  PlaylistService._internal();

  final Dio _dio = Dio();
  
  /// Load playlist from URL
  Future<Playlist> loadFromUrl(String url, {String? name}) async {
    try {
      _dio.options.connectTimeout = const Duration(seconds: 30);
      _dio.options.receiveTimeout = const Duration(seconds: 60);
      
      final response = await _dio.get(url);
      
      if (response.statusCode == 200 && response.data != null) {
        final content = response.data.toString();
        return Playlist.fromM3U(content, url, name: name);
      } else {
        throw Exception('Erreur HTTP: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Erreur lors du chargement de la playlist: $e');
    }
  }

  /// Load playlist from local file
  Future<Playlist> loadFromFile(String filePath, {String? name}) async {
    try {
      final file = File(filePath);
      
      if (!await file.exists()) {
        throw Exception('Le fichier n\'existe pas: $filePath');
      }
      
      final content = await file.readAsString();
      return Playlist.fromM3U(content, filePath, name: name);
    } catch (e) {
      throw Exception('Erreur lors de la lecture du fichier: $e');
    }
  }

  /// Validate M3U content
  bool validateM3UContent(String content) {
    if (content.trim().isEmpty) return false;
    
    // Check for M3U header
    final lines = content.split('\n');
    final hasHeader = lines.any((line) => 
        line.trim().toUpperCase().startsWith('#EXTM3U'));
    
    // Check for at least one EXTINF entry
    final hasChannels = lines.any((line) => 
        line.trim().startsWith('#EXTINF:'));
    
    return hasHeader && hasChannels;
  }

  /// Parse M3U content and return channel count
  int getChannelCount(String content) {
    if (!validateM3UContent(content)) return 0;
    
    final lines = content.split('\n');
    int count = 0;
    
    for (final line in lines) {
      if (line.trim().startsWith('#EXTINF:')) {
        count++;
      }
    }
    
    return count;
  }

  /// Extract playlist info without full parsing
  Map<String, dynamic> getPlaylistInfo(String content, String source) {
    final info = <String, dynamic>{
      'source': source,
      'isValid': false,
      'channelCount': 0,
      'categories': <String>[],
      'hasLogos': false,
    };

    if (!validateM3UContent(content)) {
      return info;
    }

    info['isValid'] = true;
    
    final lines = content.split('\n');
    final categories = <String>{};
    bool hasLogos = false;
    int channelCount = 0;

    for (final line in lines) {
      if (line.trim().startsWith('#EXTINF:')) {
        channelCount++;
        
        // Check for logo
        if (line.contains('tvg-logo=') && !hasLogos) {
          hasLogos = true;
        }
        
        // Extract group/category
        final groupMatch = RegExp(r'group-title="([^"]*)"').firstMatch(line);
        if (groupMatch != null) {
          final group = groupMatch.group(1);
          if (group != null && group.isNotEmpty) {
            categories.add(group);
          }
        }
      }
    }

    info['channelCount'] = channelCount;
    info['categories'] = categories.toList()..sort();
    info['hasLogos'] = hasLogos;

    return info;
  }

  /// Download and cache playlist locally
  Future<String> cachePlaylist(String url) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${appDir.path}/playlists');
      
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }
      
      // Create filename from URL
      final uri = Uri.parse(url);
      final filename = '${uri.host}_${DateTime.now().millisecondsSinceEpoch}.m3u';
      final cacheFile = File('${cacheDir.path}/$filename');
      
      // Download content
      final response = await _dio.get(url);
      await cacheFile.writeAsString(response.data.toString());
      
      return cacheFile.path;
    } catch (e) {
      throw Exception('Erreur lors de la mise en cache: $e');
    }
  }

  /// Clear cached playlists
  Future<void> clearCache() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${appDir.path}/playlists');
      
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
      }
    } catch (e) {
      // Ignore cache clear errors
    }
  }

  /// Get cached playlists
  Future<List<String>> getCachedPlaylists() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final cacheDir = Directory('${appDir.path}/playlists');
      
      if (!await cacheDir.exists()) {
        return [];
      }
      
      final files = await cacheDir.list().toList();
      return files
          .whereType<File>()
          .where((file) => file.path.endsWith('.m3u'))
          .map((file) => file.path)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Convert Playlist to M3U format
  String playlistToM3U(Playlist playlist) {
    final buffer = StringBuffer();
    buffer.writeln('#EXTM3U');
    
    for (final channel in playlist.channels) {
      buffer.write('#EXTINF:${channel.duration ?? -1}');
      
      // Add attributes
      if (channel.logoUrl != null) {
        buffer.write(' tvg-logo="${channel.logoUrl}"');
      }
      if (channel.group != null) {
        buffer.write(' group-title="${channel.group}"');
      }
      
      // Add other attributes
      for (final entry in channel.attributes.entries) {
        if (!['tvg-logo', 'group-title'].contains(entry.key)) {
          buffer.write(' ${entry.key}="${entry.value}"');
        }
      }
      
      buffer.writeln(',${channel.name}');
      buffer.writeln(channel.url);
    }
    
    return buffer.toString();
  }

  /// Save playlist to local file
  Future<String> savePlaylistToFile(Playlist playlist, {String? filename}) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final playlistsDir = Directory('${appDir.path}/saved_playlists');
      
      if (!await playlistsDir.exists()) {
        await playlistsDir.create(recursive: true);
      }
      
      final name = filename ?? '${playlist.name}_${DateTime.now().millisecondsSinceEpoch}.m3u';
      final file = File('${playlistsDir.path}/$name');
      
      final m3uContent = playlistToM3U(playlist);
      await file.writeAsString(m3uContent);
      
      return file.path;
    } catch (e) {
      throw Exception('Erreur lors de la sauvegarde: $e');
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Timeout de connexion');
      case DioExceptionType.sendTimeout:
        return Exception('Timeout d\'envoi');
      case DioExceptionType.receiveTimeout:
        return Exception('Timeout de réception');
      case DioExceptionType.badResponse:
        return Exception('Réponse invalide: ${e.response?.statusCode}');
      case DioExceptionType.cancel:
        return Exception('Requête annulée');
      case DioExceptionType.connectionError:
        return Exception('Erreur de connexion');
      default:
        return Exception('Erreur réseau: ${e.message}');
    }
  }
}