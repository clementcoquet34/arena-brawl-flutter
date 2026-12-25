import 'package:flutter/foundation.dart';

import 'hero.dart';

class PlayerProfile extends ChangeNotifier {
  PlayerProfile() {
    unlockedHeroIds.addAll(['hero_1', 'hero_2', 'hero_3']);
  }

  int level = 1;
  int coins = 500;
  int battlePassXp = 320;
  String selectedHeroId = 'hero_1';
  final Set<String> unlockedHeroIds = <String>{};

  bool isUnlocked(Hero hero) => unlockedHeroIds.contains(hero.id);

  bool canUnlock(Hero hero) {
    return !isUnlocked(hero) &&
        level >= hero.unlockLevel &&
        coins >= hero.price;
  }

  void selectHero(Hero hero) {
    if (!isUnlocked(hero)) {
      return;
    }
    selectedHeroId = hero.id;
    notifyListeners();
  }

  void unlockHero(Hero hero) {
    if (!canUnlock(hero)) {
      return;
    }
    coins -= hero.price;
    unlockedHeroIds.add(hero.id);
    selectedHeroId = hero.id;
    notifyListeners();
  }
}
