#!/usr/bin/env python3
"""
Script pour générer les icônes d'application à partir d'une image source
Nécessite Pillow: pip install Pillow
"""

from PIL import Image
import os

def generate_android_icons(source_image_path):
    """Génère les icônes Android dans toutes les tailles requises"""
    
    # Tailles requises pour Android
    sizes = {
        'mipmap-mdpi': 48,
        'mipmap-hdpi': 72,
        'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144,
        'mipmap-xxxhdpi': 192
    }
    
    # Ouvrir l'image source
    try:
        source = Image.open(source_image_path)
        print(f"Image source chargée: {source_image_path}")
        print(f"Taille originale: {source.size}")
    except Exception as e:
        print(f"Erreur lors du chargement de l'image: {e}")
        return False
    
    # Chemin de base pour les ressources Android
    base_path = "android/app/src/main/res"
    
    # Générer chaque taille
    for folder, size in sizes.items():
        try:
            # Créer le dossier s'il n'existe pas
            folder_path = os.path.join(base_path, folder)
            os.makedirs(folder_path, exist_ok=True)
            
            # Redimensionner l'image
            resized = source.resize((size, size), Image.Resampling.LANCZOS)
            
            # Sauvegarder
            output_path = os.path.join(folder_path, "ic_launcher.png")
            resized.save(output_path, "PNG", optimize=True)
            
            print(f"✓ Généré: {output_path} ({size}x{size})")
            
        except Exception as e:
            print(f"✗ Erreur pour {folder}: {e}")
    
    print("\n🎉 Génération des icônes terminée !")
    return True

if __name__ == "__main__":
    # Chemin vers votre image source (changez ce chemin)
    source_image = "mabiptv_logo.png"  # Mettez le nom de votre fichier image
    
    if os.path.exists(source_image):
        generate_android_icons(source_image)
    else:
        print(f"❌ Image source non trouvée: {source_image}")
        print("Placez votre logo MABiptv dans le dossier du projet et renommez-le 'mabiptv_logo.png'")