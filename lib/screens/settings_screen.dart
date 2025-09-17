import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/settings_provider.dart';
import '../providers/playlist_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/loading_indicator.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  bool _isLoadingPlaylist = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = Provider.of<SettingsProvider>(context, listen: false).settings;
      if (settings.playlistUrl != null) {
        _urlController.text = settings.playlistUrl!;
      }
      _pinController.text = settings.parentalControlPin;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SettingsProvider, PlaylistProvider>(
      builder: (context, settingsProvider, playlistProvider, child) {
        if (_isLoadingPlaylist) {
          return LoadingIndicator(
            message: 'Chargement de la playlist...',
            progress: playlistProvider.loadProgress,
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Playlist Configuration Section
              _buildSection(
                title: 'Configuration de la playlist',
                icon: Icons.playlist_play,
                children: [
                  _buildPlaylistUrlInput(settingsProvider, playlistProvider),
                  const SizedBox(height: 16),
                  _buildFilePickerButton(settingsProvider, playlistProvider),
                  const SizedBox(height: 16),
                  _buildPlaylistInfo(playlistProvider),
                ],
              ),

              const SizedBox(height: 24),

              // Parental Control Section
              _buildSection(
                title: 'Contrôle parental',
                icon: Icons.child_care,
                children: [
                  _buildParentalControlToggle(settingsProvider),
                  if (settingsProvider.settings.parentalControlEnabled) ...[
                    const SizedBox(height: 16),
                    _buildPinConfiguration(settingsProvider),
                    const SizedBox(height: 16),
                    _buildBlockedCategories(settingsProvider, playlistProvider),
                  ],
                ],
              ),

              const SizedBox(height: 24),

              // Player Settings Section
              _buildSection(
                title: 'Paramètres du lecteur',
                icon: Icons.play_circle,
                children: [
                  _buildVolumeSlider(settingsProvider),
                  const SizedBox(height: 16),
                  _buildPlayerToggles(settingsProvider),
                ],
              ),

              const SizedBox(height: 24),

              // General Settings Section
              _buildSection(
                title: 'Paramètres généraux',
                icon: Icons.settings,
                children: [
                  _buildGeneralToggles(settingsProvider),
                ],
              ),

              const SizedBox(height: 24),

              // Actions Section
              _buildSection(
                title: 'Actions',
                icon: Icons.build,
                children: [
                  _buildActionButtons(settingsProvider, playlistProvider),
                ],
              ),

              const SizedBox(height: 100), // Bottom padding for navigation
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryColor, size: 24),
              const SizedBox(width: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPlaylistUrlInput(SettingsProvider settingsProvider, PlaylistProvider playlistProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'URL de la playlist M3U',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _urlController,
          decoration: const InputDecoration(
            hintText: 'https://example.com/playlist.m3u',
            prefixIcon: Icon(Icons.link),
          ),
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _urlController.text.trim().isEmpty 
                    ? null 
                    : () => _loadPlaylistFromUrl(settingsProvider, playlistProvider),
                icon: const Icon(Icons.download),
                label: const Text('Charger la playlist'),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () {
                _urlController.clear();
                settingsProvider.clearPlaylistSource();
                playlistProvider.clearPlaylist();
              },
              child: const Text('Effacer'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilePickerButton(SettingsProvider settingsProvider, PlaylistProvider playlistProvider) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _pickLocalFile(settingsProvider, playlistProvider),
        icon: const Icon(Icons.folder_open),
        label: const Text('Sélectionner un fichier local'),
      ),
    );
  }

  Widget _buildPlaylistInfo(PlaylistProvider playlistProvider) {
    if (!playlistProvider.hasPlaylist) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppTheme.textSecondary.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: AppTheme.textSecondary.withOpacity(0.7),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Aucune playlist chargée',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    final playlist = playlistProvider.currentPlaylist!;
    final stats = playlistProvider.statistics;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  playlist.name,
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Chaînes', stats['total'].toString()),
              _buildStatItem('Catégories', stats['categories'].toString()),
              _buildStatItem('Favoris', stats['favorites'].toString()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.primaryColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.textSecondary.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildParentalControlToggle(SettingsProvider settingsProvider) {
    return SwitchListTile(
      title: const Text('Activer le contrôle parental'),
      subtitle: const Text('Restreindre l\'accès à certaines catégories'),
      value: settingsProvider.settings.parentalControlEnabled,
      onChanged: (value) {
        settingsProvider.toggleParentalControl(value);
      },
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildPinConfiguration(SettingsProvider settingsProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Code PIN (4 chiffres)',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _pinController,
          decoration: const InputDecoration(
            hintText: '4321',
            prefixIcon: Icon(Icons.lock),
          ),
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          onChanged: (value) {
            if (value.length == 4) {
              settingsProvider.setParentalControlPin(value);
            }
          },
        ),
      ],
    );
  }

  Widget _buildBlockedCategories(SettingsProvider settingsProvider, PlaylistProvider playlistProvider) {
    if (!playlistProvider.hasPlaylist) return const SizedBox.shrink();

    final categories = playlistProvider.categories.where((c) => c != 'all' && c != 'favorites').toList();
    final blockedCategories = settingsProvider.blockedCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catégories bloquées',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...categories.map((category) {
          final isBlocked = blockedCategories.contains(category.toLowerCase());
          return CheckboxListTile(
            title: Text(_formatCategoryName(category)),
            value: isBlocked,
            onChanged: (value) {
              if (value == true) {
                settingsProvider.addBlockedCategory(category);
              } else {
                settingsProvider.removeBlockedCategory(category);
              }
            },
            contentPadding: EdgeInsets.zero,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildVolumeSlider(SettingsProvider settingsProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.volume_up, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Text(
              'Volume: ${(settingsProvider.settings.volume * 100).round()}%',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Slider(
          value: settingsProvider.settings.volume,
          onChanged: (value) {
            settingsProvider.setVolume(value);
          },
          min: 0.0,
          max: 1.0,
          divisions: 20,
        ),
      ],
    );
  }

  Widget _buildPlayerToggles(SettingsProvider settingsProvider) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Décodage matériel'),
          subtitle: const Text('Utiliser l\'accélération matérielle'),
          value: settingsProvider.settings.useHardwareDecoding,
          onChanged: (value) {
            settingsProvider.toggleHardwareDecoding(value);
          },
          contentPadding: EdgeInsets.zero,
        ),
        SwitchListTile(
          title: const Text('Lecture en arrière-plan'),
          subtitle: const Text('Continuer la lecture en arrière-plan'),
          value: settingsProvider.settings.enableBackgroundPlay,
          onChanged: (value) {
            settingsProvider.toggleBackgroundPlay(value);
          },
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildGeneralToggles(SettingsProvider settingsProvider) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Chargement automatique'),
          subtitle: const Text('Charger la playlist au démarrage'),
          value: settingsProvider.settings.autoLoadPlaylist,
          onChanged: (value) {
            settingsProvider.toggleAutoLoadPlaylist(value);
          },
          contentPadding: EdgeInsets.zero,
        ),
        SwitchListTile(
          title: const Text('Mémoriser la dernière chaîne'),
          subtitle: const Text('Se souvenir de la dernière chaîne regardée'),
          value: settingsProvider.settings.rememberLastChannel,
          onChanged: (value) {
            settingsProvider.toggleRememberLastChannel(value);
          },
          contentPadding: EdgeInsets.zero,
        ),
        SwitchListTile(
          title: const Text('Afficher les logos'),
          subtitle: const Text('Afficher les logos des chaînes'),
          value: settingsProvider.settings.showChannelLogos,
          onChanged: (value) {
            settingsProvider.toggleShowChannelLogos(value);
          },
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildActionButtons(SettingsProvider settingsProvider, PlaylistProvider playlistProvider) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _resetSettings(settingsProvider),
            icon: const Icon(Icons.restore),
            label: const Text('Réinitialiser les paramètres'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: playlistProvider.hasPlaylist 
                ? () => playlistProvider.refreshPlaylist()
                : null,
            icon: const Icon(Icons.refresh),
            label: const Text('Actualiser la playlist'),
          ),
        ),
      ],
    );
  }

  Future<void> _loadPlaylistFromUrl(SettingsProvider settingsProvider, PlaylistProvider playlistProvider) async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    setState(() {
      _isLoadingPlaylist = true;
    });

    try {
      await settingsProvider.setPlaylistUrl(url);
      await playlistProvider.loadFromUrl(url);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Playlist chargée avec succès'),
            backgroundColor: AppTheme.primaryColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPlaylist = false;
        });
      }
    }
  }

  Future<void> _pickLocalFile(SettingsProvider settingsProvider, PlaylistProvider playlistProvider) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['m3u', 'm3u8', 'txt'],
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        
        setState(() {
          _isLoadingPlaylist = true;
        });

        await settingsProvider.setPlaylistPath(filePath);
        await playlistProvider.loadFromFile(filePath);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fichier chargé avec succès'),
              backgroundColor: AppTheme.primaryColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPlaylist = false;
        });
      }
    }
  }

  Future<void> _resetSettings(SettingsProvider settingsProvider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Réinitialiser les paramètres'),
        content: const Text('Êtes-vous sûr de vouloir réinitialiser tous les paramètres ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await settingsProvider.resetToDefaults();
      _urlController.clear();
      _pinController.text = '4321';
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paramètres réinitialisés'),
            backgroundColor: AppTheme.primaryColor,
          ),
        );
      }
    }
  }

  String _formatCategoryName(String category) {
    return category
        .split('_')
        .map((word) => word.isNotEmpty 
            ? word[0].toUpperCase() + word.substring(1).toLowerCase()
            : '')
        .join(' ');
  }
}