import 'package:flutter/material.dart' hide Hero;

import '../game/arcade_engine.dart';
import '../game/arcade_page.dart';
import '../game/brawl_ball_page.dart';
import '../ui/hero_avatar.dart';
import 'hero.dart';
import 'player_profile.dart';

class HeroesPage extends StatelessWidget {
  const HeroesPage({
    super.key,
    required this.heroes,
    required this.profile,
    required this.onOpenShop,
  });

  final List<Hero> heroes;
  final PlayerProfile profile;
  final VoidCallback onOpenShop;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 190,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: heroes.length,
      itemBuilder: (context, index) {
        final hero = heroes[index];
        final unlocked = profile.isUnlocked(hero);
        final selected = profile.selectedHeroId == hero.id;
        return Card(
          child: InkWell(
            onTap: unlocked ? () => profile.selectHero(hero) : onOpenShop,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HeroAvatar(hero: hero, radius: 30),
                  const SizedBox(height: 8),
                  Text(
                    hero.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${hero.role.label} • ${hero.weapon.label}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  if (selected)
                    const Chip(label: Text('Sélectionné'))
                  else if (unlocked)
                    const Text('Disponible')
                  else
                    Text(
                      'Niveau ${hero.unlockLevel} requis',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class ShopPage extends StatelessWidget {
  const ShopPage({super.key, required this.heroes, required this.profile});

  final List<Hero> heroes;
  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: heroes.length,
      itemBuilder: (context, index) {
        final hero = heroes[index];
        final unlocked = profile.isUnlocked(hero);
        final canUnlock = profile.canUnlock(hero);
        return Card(
          child: ListTile(
            leading: HeroAvatar(hero: hero, radius: 24),
            title: Text(hero.name),
            subtitle: Text(
              unlocked
                  ? 'Débloqué • ${hero.weapon.label}'
                  : 'Niveau ${hero.unlockLevel} • ${hero.weapon.label} • ${hero.price} pièces',
            ),
            trailing: unlocked
                ? const Icon(Icons.check_circle, color: Colors.green)
                : ElevatedButton(
                    onPressed: canUnlock
                        ? () => profile.unlockHero(hero)
                        : null,
                    child: const Text('Débloquer'),
                  ),
          ),
        );
      },
    );
  }
}

class ClubsPage extends StatelessWidget {
  const ClubsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups, size: 64),
            SizedBox(height: 16),
            Text('Clubs en ligne', style: TextStyle(fontSize: 24)),
            SizedBox(height: 8),
            Text(
              'Créez un club et jouez avec vos amis lorsque le multijoueur sera disponible.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _EventCard(
          title: 'Brawl Ball',
          subtitle: '3 contre 3 hors connexion contre des bots.',
          icon: Icons.sports_soccer,
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const BrawlBallPage())),
        ),
        ...ArcadeMode.values.map(
          (mode) => _EventCard(
            title: mode.label,
            subtitle: mode.description,
            icon: Icons.sports_esports,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => ArcadePage(mode: mode))),
          ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 36),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: onTap == null
            ? const Chip(label: Text('Bientôt'))
            : const Icon(Icons.play_circle),
        onTap: onTap,
      ),
    );
  }
}

class BattlePassPage extends StatelessWidget {
  const BattlePassPage({super.key, required this.profile});

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.card_giftcard, size: 64),
          const SizedBox(height: 16),
          Text(
            'Battle Pass — niveau ${profile.battlePassXp ~/ 100 + 1}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(value: (profile.battlePassXp % 100) / 100),
          const SizedBox(height: 8),
          Text('${profile.battlePassXp % 100} / 100 XP'),
        ],
      ),
    );
  }
}

class QuestsPage extends StatelessWidget {
  const QuestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(
          leading: Icon(Icons.flag),
          title: Text('Premier but'),
          subtitle: Text('Marquez un but en Brawl Ball. • 0 / 1'),
        ),
        ListTile(
          leading: Icon(Icons.person),
          title: Text('Survivant'),
          subtitle: Text('Terminez une partie Survivor. • 0 / 1'),
        ),
        ListTile(
          leading: Icon(Icons.groups),
          title: Text('Esprit d’équipe'),
          subtitle: Text('Jouez avec un club en ligne. • Bientôt'),
        ),
      ],
    );
  }
}
