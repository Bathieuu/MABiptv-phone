import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/playlist_provider.dart';
import '../providers/settings_provider.dart';
import '../models/channel.dart';
import '../theme/app_theme.dart';
import '../widgets/channel_tile.dart';
import '../widgets/category_selector.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/empty_state.dart';
import '../widgets/parental_control_dialog.dart';
import '../screens/video_player_screen.dart';

class ChannelsScreen extends StatefulWidget {
  const ChannelsScreen({super.key});

  @override
  State<ChannelsScreen> createState() => _ChannelsScreenState();
}

class _ChannelsScreenState extends State<ChannelsScreen> {
  final ScrollController _scrollController = ScrollController();
  
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlaylistProvider, SettingsProvider>(
      builder: (context, playlistProvider, settingsProvider, child) {
        return Column(
          children: [
            // Category Selector
            if (playlistProvider.hasPlaylist && playlistProvider.categories.length > 1)
              CategorySelector(
                categories: playlistProvider.categories,
                selectedCategory: playlistProvider.selectedCategory,
                onCategorySelected: (category) {
                  playlistProvider.setSelectedCategory(category);
                },
              ),
            
            // Search Bar
            if (playlistProvider.hasPlaylist)
              Container(
                margin: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher des chaînes...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: playlistProvider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              playlistProvider.clearSearch();
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    playlistProvider.setSearchQuery(value);
                  },
                ),
              ),
            
            // Content
            Expanded(
              child: _buildContent(playlistProvider, settingsProvider),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(PlaylistProvider playlistProvider, SettingsProvider settingsProvider) {
    if (playlistProvider.isLoading) {
      return LoadingIndicator(
        message: 'Chargement de la playlist...',
        progress: playlistProvider.loadProgress,
      );
    }

    if (playlistProvider.hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Erreur de chargement',
        message: playlistProvider.error ?? 'Une erreur est survenue',
        actionText: 'Réessayer',
        onAction: () {
          playlistProvider.clearError();
        },
      );
    }

    if (!playlistProvider.hasPlaylist) {
      return const EmptyState(
        icon: Icons.playlist_add,
        title: 'Aucune playlist chargée',
        message: 'Allez dans Configuration pour charger une playlist M3U',
        actionText: 'Configuration',
        // onAction: () => navigate to settings tab
      );
    }

    if (playlistProvider.isEmpty) {
      return const EmptyState(
        icon: Icons.tv_off,
        title: 'Playlist vide',
        message: 'La playlist ne contient aucune chaîne valide',
      );
    }

    final channels = playlistProvider.filteredChannels;
    
    if (channels.isEmpty && playlistProvider.searchQuery.isNotEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'Aucun résultat',
        message: 'Aucune chaîne trouvée pour "${playlistProvider.searchQuery}"',
        actionText: 'Effacer la recherche',
        onAction: () {
          playlistProvider.clearSearch();
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () => playlistProvider.refreshPlaylist(),
      color: AppTheme.primaryColor,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 80), // Space for FAB
        itemCount: channels.length,
        itemBuilder: (context, index) {
          final channel = channels[index];
          return ChannelTile(
            channel: channel,
            isFavorite: playlistProvider.isFavorite(channel.id),
            showLogo: settingsProvider.settings.showChannelLogos,
            onTap: () => _onChannelTap(context, channel, settingsProvider),
            onFavoriteTap: () => playlistProvider.toggleFavorite(channel.id),
          );
        },
      ),
    );
  }

  Future<void> _onChannelTap(BuildContext context, Channel channel, SettingsProvider settingsProvider) async {
    // Check parental control
    if (settingsProvider.requiresParentalControl(channel.category)) {
      final verified = await _showParentalControlDialog(context, settingsProvider);
      if (!verified) return;
    }

    // Add to history
    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    await playlistProvider.addToHistory(channel.id);

    // Update last channel
    await settingsProvider.setLastChannel(channel.id);

    // Navigate to video player
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayerScreen(channel: channel),
        ),
      );
    }
  }

  Future<bool> _showParentalControlDialog(BuildContext context, SettingsProvider settingsProvider) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ParentalControlDialog(
        onPinEntered: (pin) {
          return settingsProvider.verifyPin(pin);
        },
      ),
    );
    
    return result ?? false;
  }
}