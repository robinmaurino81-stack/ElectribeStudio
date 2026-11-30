# Electribe Studio — iOS starter project

Prototype indépendant de groovebox pour iPhone, inspiré de l'ergonomie des Electribe.
Ce projet n'est ni un portage ni une reproduction du logiciel KORG.

## Inclus dans cette première base
- Interface SwiftUI paysage avec 16 parties, 16 pads et séquenceur 16 pas.
- Sélection du moteur E2 Synth / E2 Sampler.\n- Deux habillages interchangeables : rouge Sampler et bleu Synth.
- Transport, tempo, édition des pas et sauvegarde JSON locale.
- Déclenchement audio par AVAudioEngine, synthèse élémentaire et lecture de fichiers audio importés.
- Effets globaux delay et reverb.

## Ouvrir
1. Décompresser l'archive sur un Mac.
2. Ouvrir `ElectribeStudio.xcodeproj` dans Xcode.
3. Choisir un iPhone comme destination.
4. Dans Signing & Capabilities, choisir votre équipe Apple.
5. Compiler et tester sur l'iPhone.

Le projet demande une version récente de Xcode et un SDK iOS récent.

## Limites de cette version de départ
Ce prototype pose l'architecture et l'interface. Il ne reproduit pas le moteur propriétaire KORG :
les sons de synthèse sont des sons de démonstration générés, et les fonctions avancées
(slicing, automation Motion Sequence, multi-effets par partie, export audio et gestion de banques)
restent à développer. Le swing est affiché dans le modèle mais pas encore appliqué au timing.

## IPA
Un fichier IPA signé ne peut pas être produit ici : la compilation iOS et la signature
doivent être faites avec Xcode sur macOS et un compte Apple approprié.
