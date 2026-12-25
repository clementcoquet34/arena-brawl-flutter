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

## Lobby

- 100 héros originaux avec des avatars chibi différents
- Cinq types d’armes
- Déblocage progressif via la boutique et la progression
- Événements, Battle Pass et quêtes
- Clubs en ligne à venir

## Contrôles des modes d’action

- Joystick bleu : déplacements
- Joystick rouge : viser et tirer
- Bouton jaune : super, plus fort que l’attaque normale

## Vérification

```bash
dart --enable-asserts run tool/check_engines.dart
```

Si les dossiers `android` et `ios` sont absents, régénérer la plateforme avec :

```bash
flutter create --platforms=android,ios .
```
