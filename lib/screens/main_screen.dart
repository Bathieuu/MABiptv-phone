import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/playlist_provider.dart';
import '../screens/channels_screen.dart';
import '../screens/settings_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/background_wrapper.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
    });
    
    // Auto-load playlist if enabled
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoLoadPlaylist();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _autoLoadPlaylist() async {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    
    if (settingsProvider.settings.autoLoadPlaylist && 
        settingsProvider.settings.hasPlaylistSource &&
        !playlistProvider.hasPlaylist) {
      
      final source = settingsProvider.settings.activePlaylistSource!;
      
      if (source.startsWith('http')) {
        await playlistProvider.loadFromUrl(source);
      } else {
        await playlistProvider.loadFromFile(source);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainBackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo MABiptv (remplace l'émoji)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.live_tv,
                  color: Colors.black,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'ABPlayer IPTV',
                style: AppTheme.logoTextStyle,
              ),
            ],
          ),
          actions: [
            Consumer<PlaylistProvider>(
              builder: (context, playlistProvider, child) {
                if (playlistProvider.hasPlaylist) {
                  return Container(
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.5),
                      ),
                    ),
                    child: Text(
                      '${playlistProvider.filteredChannelCount} chaînes',
                      style: AppTheme.channelCountStyle,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: const [
            ChannelsScreen(),
            SettingsScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppTheme.tertiaryColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
                _tabController.animateTo(index);
              });
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppTheme.primaryColor,
            unselectedItemColor: AppTheme.textSecondary,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 12,
            ),
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: _currentIndex == 0
                      ? BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        )
                      : null,
                  child: const Icon(Icons.live_tv),
                ),
                label: 'Chaînes',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: _currentIndex == 1
                      ? BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        )
                      : null,
                  child: const Icon(Icons.settings),
                ),
                label: 'Configuration',
              ),
            ],
          ),
        ),
        floatingActionButton: Consumer<PlaylistProvider>(
          builder: (context, playlistProvider, child) {
            if (_currentIndex == 0 && playlistProvider.hasPlaylist) {
              return FloatingActionButton(
                onPressed: () => _showQuickActions(context),
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.black,
                child: const Icon(Icons.more_vert),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Actions rapides',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Actualiser la playlist'),
              onTap: () {
                Navigator.pop(context);
                playlistProvider.refreshPlaylist();
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Rechercher'),
              onTap: () {
                Navigator.pop(context);
                _showSearchDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favoris'),
              onTap: () {
                Navigator.pop(context);
                playlistProvider.setSelectedCategory('favorites');
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Récents'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${playlistProvider.recentChannels.length}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _showRecentChannels(context);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    final searchController = TextEditingController(text: playlistProvider.searchQuery);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Rechercher des chaînes'),
        content: TextField(
          controller: searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Nom de la chaîne, catégorie...',
            prefixIcon: Icon(Icons.search),
            suffixIcon: Icon(Icons.clear),
          ),
          onChanged: (value) {
            playlistProvider.setSearchQuery(value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              playlistProvider.clearSearch();
              Navigator.pop(context);
            },
            child: const Text('Effacer'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showRecentChannels(BuildContext context) {
    final playlistProvider = Provider.of<PlaylistProvider>(context, listen: false);
    final recentChannels = playlistProvider.recentChannels;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Chaînes récentes',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: recentChannels.isEmpty
                  ? const Center(
                      child: Text('Aucune chaîne récente'),
                    )
                  : ListView.builder(
                      itemCount: recentChannels.length,
                      itemBuilder: (context, index) {
                        final channel = recentChannels[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                            child: Text(
                              channel.name.isNotEmpty ? channel.name[0].toUpperCase() : '?',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          title: Text(channel.name),
                          subtitle: Text(channel.group ?? 'Général'),
                          trailing: Icon(
                            playlistProvider.isFavorite(channel.id)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: AppTheme.primaryColor,
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            // TODO: Navigate to video player
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}