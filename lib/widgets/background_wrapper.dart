import 'package:flutter/material.dart';

/// Widget wrapper qui applique un fond d'écran avec des vagues bleues/violettes
/// de manière cohérente dans toute l'application MABiptv
class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  final bool applyGradientOverlay;
  final double overlayOpacity;

  const BackgroundWrapper({
    Key? key,
    required this.child,
    this.applyGradientOverlay = true,
    this.overlayOpacity = 0.3,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // Image de fond avec les vagues bleues/violettes
        image: const DecorationImage(
          image: AssetImage('assets/images/background_waves.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: applyGradientOverlay
          ? Container(
              decoration: BoxDecoration(
                // Overlay gradient pour améliorer la lisibilité du contenu
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(overlayOpacity * 0.5),
                    Colors.black.withOpacity(overlayOpacity),
                    Colors.black.withOpacity(overlayOpacity * 0.8),
                  ],
                ),
              ),
              child: child,
            )
          : child,
    );
  }
}

/// Version avec fond d'écran pour les écrans principaux
class MainBackgroundWrapper extends StatelessWidget {
  final Widget child;

  const MainBackgroundWrapper({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      applyGradientOverlay: true,
      overlayOpacity: 0.4,
      child: child,
    );
  }
}

/// Version avec fond d'écran pour les dialogues et modales
class DialogBackgroundWrapper extends StatelessWidget {
  final Widget child;

  const DialogBackgroundWrapper({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      applyGradientOverlay: true,
      overlayOpacity: 0.6,
      child: child,
    );
  }
}

/// Version sans overlay pour les écrans où le fond doit être visible
class TransparentBackgroundWrapper extends StatelessWidget {
  final Widget child;

  const TransparentBackgroundWrapper({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      applyGradientOverlay: false,
      child: child,
    );
  }
}