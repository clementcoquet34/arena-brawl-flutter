# Arena Brawl Flutter

Prototype de jeu mobile d’arène avec des modes hors connexion contre des bots.

## Modes hors connexion

- Brawl Ball
- Survivor solo, duo et trio
- Duel
- Raid de gemmes
- Braquage
- Prime de chasse
- Zone chaude
- Siège
- Prime

## Lobby et logo

- 100 héros originaux avec des avatars chibi différents
- Cinq types d’armes
- Déblocage progressif via la boutique et la progression
- Événements, Battle Pass et quêtes
- Clubs en ligne à venir
- Icône d’application originale dans `assets/app_icon.png`

## Contrôles des modes d’action

- Joystick bleu : déplacements
- Joystick rouge : viser et tirer
- Bouton jaune : super, plus fort que l’attaque normale

## Vérifications

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
dart --enable-asserts run tool/check_engines.dart
```

## Lancer sur téléphone

```bash
flutter devices
flutter run
```

Pour construire un APK Android :

```bash
flutter build apk --release
```

La construction de l’APK nécessite le SDK Android et Java sur la machine de build.
