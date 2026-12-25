enum HeroRole { striker, defender, support }

extension HeroRoleLabel on HeroRole {
  String get label {
    switch (this) {
      case HeroRole.striker:
        return 'Attaquant';
      case HeroRole.defender:
        return 'Défenseur';
      case HeroRole.support:
        return 'Support';
    }
  }
}

enum HeroWeapon { pistol, rifle, shotgun, launcher, bow }

extension HeroWeaponLabel on HeroWeapon {
  String get label {
    switch (this) {
      case HeroWeapon.pistol:
        return 'Pistolet';
      case HeroWeapon.rifle:
        return 'Fusil';
      case HeroWeapon.shotgun:
        return 'Fusil à pompe';
      case HeroWeapon.launcher:
        return 'Lance-roquettes';
      case HeroWeapon.bow:
        return 'Arc';
    }
  }
}

class Hero {
  const Hero({
    required this.id,
    required this.name,
    required this.role,
    required this.weapon,
    required this.unlockLevel,
    required this.price,
    required this.colorValue,
  });

  final String id;
  final String name;
  final HeroRole role;
  final HeroWeapon weapon;
  final int unlockLevel;
  final int price;
  final int colorValue;
}

class HeroRepository {
  static List<Hero> all() {
    const firstNames = [
      'Astra',
      'Blaze',
      'Nova',
      'Rex',
      'Mira',
      'Jax',
      'Lyra',
      'Orion',
      'Echo',
      'Vex',
    ];
    const lastNames = [
      'Striker',
      'Guard',
      'Spark',
      'Storm',
      'Shield',
      'Blade',
      'Frost',
      'Flare',
      'Rush',
      'Core',
    ];
    const colors = [
      0xFFE74C3C,
      0xFF3498DB,
      0xFF2ECC71,
      0xFF9B59B6,
      0xFFE67E22,
      0xFF1ABC9C,
      0xFFE91E63,
      0xFF607D8B,
      0xFFF1C40F,
      0xFF795548,
    ];
    return List.generate(100, (index) {
      return Hero(
        id: 'hero_${index + 1}',
        name: '${firstNames[index % 10]} ${lastNames[index ~/ 10]}',
        role: HeroRole.values[index % HeroRole.values.length],
        weapon: HeroWeapon.values[index % HeroWeapon.values.length],
        unlockLevel: index ~/ 10 + 1,
        price: 200 + (index ~/ 10) * 150,
        colorValue: colors[index % colors.length],
      );
    });
  }
}
