import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import '../models/channel.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

class VideoPlayerScreen extends StatefulWidget {
  final Channel channel;

  const VideoPlayerScreen({
    super.key,
    required this.channel,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> 
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  double _currentVolume = 0.8;
  
  late AnimationController _controlsAnimationController;
  late Animation<double> _controlsAnimation;
  
  // Focus nodes for TV navigation
  final FocusNode _playPauseFocusNode = FocusNode();
  final FocusNode _backFocusNode = FocusNode();
  final FocusNode _volumeUpFocusNode = FocusNode();
  final FocusNode _volumeDownFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializePlayer();
    
    // Hide system UI for fullscreen experience
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    
    // Set preferred orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controlsAnimationController.dispose();
    _playPauseFocusNode.dispose();
    _backFocusNode.dispose();
    _volumeUpFocusNode.dispose();
    _volumeDownFocusNode.dispose();
    
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    super.dispose();
  }

  void _setupAnimations() {
    _controlsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _controlsAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controlsAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _controlsAnimationController.forward();
  }

  Future<void> _initializePlayer() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
        _errorMessage = null;
      });

      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.channel.url),
      );

      await _controller!.initialize();
      
      // Get volume from settings
      final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
      _currentVolume = settingsProvider.settings.volume;
      await _controller!.setVolume(_currentVolume);

      // Start playing
      await _controller!.play();

      setState(() {
        _isPlaying = true;
        _isLoading = false;
      });

      // Listen to player state changes
      _controller!.addListener(_playerListener);
      
      // Auto-hide controls after 3 seconds
      _startControlsTimer();

    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Erreur de lecture: ${e.toString()}';
      });
    }
  }

  void _playerListener() {
    if (_controller != null && mounted) {
      setState(() {
        _isPlaying = _controller!.value.isPlaying;
      });
    }
  }

  void _startControlsTimer() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _showControls) {
        _hideControls();
      }
    });
  }

  void _showControlsTemporarily() {
    if (!_showControls) {
      _showControlsMethod();
    }
    _startControlsTimer();
  }

  void _showControlsMethod() {
    setState(() {
      _showControls = true;
    });
    _controlsAnimationController.forward();
  }

  void _hideControls() {
    _controlsAnimationController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _togglePlayPause() {
    if (_controller != null) {
      if (_isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
      _showControlsTemporarily();
    }
  }

  void _adjustVolume(double delta) {
    final newVolume = (_currentVolume + delta).clamp(0.0, 1.0);
    if (newVolume != _currentVolume) {
      setState(() {
        _currentVolume = newVolume;
      });
      _controller?.setVolume(_currentVolume);
      
      // Update settings
      final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
      settingsProvider.setVolume(_currentVolume);
      
      _showControlsTemporarily();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: GestureDetector(
          onTap: () {
            if (_showControls) {
              _hideControls();
            } else {
              _showControlsMethod();
              _startControlsTimer();
            }
          },
          child: Stack(
            children: [
              // Video Player
              Center(
                child: AspectRatio(
                  aspectRatio: _controller?.value.aspectRatio ?? 16 / 9,
                  child: _buildVideoWidget(),
                ),
              ),
              
              // Controls Overlay
              if (_showControls)
                AnimatedBuilder(
                  animation: _controlsAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _controlsAnimation.value,
                      child: _buildControlsOverlay(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVideoWidget() {
    if (_isLoading) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              ),
              SizedBox(height: 16),
              Text(
                'Chargement de la vidéo...',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: AppTheme.errorColor,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage ?? 'Erreur de lecture',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _initializePlayer,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    if (_controller != null && _controller!.value.isInitialized) {
      return VideoPlayer(_controller!);
    }

    return Container(
      color: Colors.black,
      child: const Center(
        child: Text(
          'Initialisation...',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.7),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: Column(
        children: [
          // Top Controls
          _buildTopControls(),
          
          // Center Controls
          Expanded(
            child: _buildCenterControls(),
          ),
          
          // Bottom Controls
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildTopControls() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Back Button
            Focus(
              focusNode: _backFocusNode,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppTheme.textPrimary,
                  size: 28,
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Channel Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.channel.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.channel.group != null)
                    Text(
                      widget.channel.group!,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            
            // Live Indicator
            if (widget.channel.isLive)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.errorColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      color: Colors.white,
                      size: 8,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'EN DIRECT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterControls() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Volume Down
          Focus(
            focusNode: _volumeDownFocusNode,
            child: IconButton(
              onPressed: () => _adjustVolume(-0.1),
              icon: const Icon(
                Icons.volume_down,
                color: AppTheme.textPrimary,
                size: 32,
              ),
            ),
          ),
          
          const SizedBox(width: 40),
          
          // Play/Pause
          Focus(
            focusNode: _playPauseFocusNode,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _togglePlayPause,
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.black,
                  size: 48,
                ),
                iconSize: 64,
              ),
            ),
          ),
          
          const SizedBox(width: 40),
          
          // Volume Up
          Focus(
            focusNode: _volumeUpFocusNode,
            child: IconButton(
              onPressed: () => _adjustVolume(0.1),
              icon: const Icon(
                Icons.volume_up,
                color: AppTheme.textPrimary,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Volume Icon
            Icon(
              _currentVolume == 0 
                  ? Icons.volume_off 
                  : _currentVolume < 0.5 
                      ? Icons.volume_down 
                      : Icons.volume_up,
              color: AppTheme.textPrimary,
            ),
            
            const SizedBox(width: 8),
            
            // Volume Text
            Text(
              '${(_currentVolume * 100).round()}%',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
              ),
            ),
            
            const Spacer(),
            
            // Status
            if (_controller != null && _controller!.value.isBuffering)
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Mise en mémoire tampon...',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.select:
        case LogicalKeyboardKey.enter:
        case LogicalKeyboardKey.space:
          _togglePlayPause();
          return KeyEventResult.handled;
        
        case LogicalKeyboardKey.escape:
        case LogicalKeyboardKey.goBack:
          Navigator.pop(context);
          return KeyEventResult.handled;
        
        case LogicalKeyboardKey.arrowUp:
          _adjustVolume(0.1);
          return KeyEventResult.handled;
        
        case LogicalKeyboardKey.arrowDown:
          _adjustVolume(-0.1);
          return KeyEventResult.handled;
        
        case LogicalKeyboardKey.mediaPlay:
          if (!_isPlaying) _controller?.play();
          return KeyEventResult.handled;
        
        case LogicalKeyboardKey.mediaPause:
          if (_isPlaying) _controller?.pause();
          return KeyEventResult.handled;
        
        case LogicalKeyboardKey.mediaPlayPause:
          _togglePlayPause();
          return KeyEventResult.handled;
      }
    }
    
    // Show controls on any key press
    _showControlsTemporarily();
    return KeyEventResult.ignored;
  }
}