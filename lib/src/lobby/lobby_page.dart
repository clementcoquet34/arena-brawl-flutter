import 'package:flutter/material.dart' hide Hero;

import '../game/brawl_ball_page.dart';
import '../game/survivor_page.dart';
import '../ui/hero_avatar.dart';
import 'hero.dart';
import 'lobby_pages.dart';
import 'player_profile.dart';

class LobbyPage extends StatefulWidget {
  const LobbyPage({super.key});

  @override
  State<LobbyPage> createState() => _LobbyPageState();
}

class _LobbyPageState extends State<LobbyPage> {
  late final PlayerProfile _profile;
  late final List<Hero> _heroes;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _profile = PlayerProfile();
    _heroes = HeroRepository.all();
  }

  @override
  void dispose() {
    _profile.dispose();
    super.dispose();
  }

  Hero get _selectedHero =>
      _heroes.firstWhere((hero) => hero.id == _profile.selectedHeroId);

  void _openPage(int index) => setState(() => _pageIndex = index);

  void _playBrawlBall() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const BrawlBallPage()));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _profile,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Arena Brawl'),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    const Icon(Icons.payments),
                    const SizedBox(width: 4),
                    Text('${_profile.coins}'),
                  ],
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _pageIndex,
            children: [
              _buildHome(),
              HeroesPage(
                heroes: _heroes,
                profile: _profile,
                onOpenShop: () => _openPage(2),
              ),
              ShopPage(heroes: _heroes, profile: _profile),
              const ClubsPage(),
              const EventsPage(),
              BattlePassPage(profile: _profile),
              const QuestsPage(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _pageIndex >= 4 ? _pageIndex - 4 : 3,
            onDestinationSelected: (index) {
              if (index == 3) {
                _playBrawlBall();
              } else {
                _openPage(index + 4);
              }
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.flag), label: 'Quêtes'),
              NavigationDestination(
                icon: Icon(Icons.card_giftcard),
                label: 'Battle Pass',
              ),
              NavigationDestination(
                icon: Icon(Icons.event),
                label: 'Événements',
              ),
              NavigationDestination(
                icon: Icon(Icons.play_arrow),
                label: 'Jouer',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHome() {
    final hero = _selectedHero;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Image.asset('assets/app_icon.png', width: 96, height: 96),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                HeroAvatar(hero: hero, radius: 56),
                const SizedBox(height: 12),
                Text(
                  hero.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text('${hero.role.label} • ${hero.weapon.label}'),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _openPage(1),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Changer de héros'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => _openPage(1),
              icon: const Icon(Icons.people),
              label: const Text('Héros'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openPage(2),
              icon: const Icon(Icons.store),
              label: const Text('Boutique'),
            ),
            ElevatedButton.icon(
              onPressed: () => _openPage(3),
              icon: const Icon(Icons.groups),
              label: const Text('Clubs'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Événements', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.sports_soccer, size: 36),
            title: const Text('Brawl Ball hors connexion'),
            subtitle: const Text('3 contre 3 contre des bots'),
            trailing: const Icon(Icons.play_circle),
            onTap: _playBrawlBall,
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_search, size: 36),
            title: const Text('Survivor hors connexion'),
            subtitle: const Text('Solo contre des bots'),
            trailing: const Icon(Icons.play_circle),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SurvivorPage())),
          ),
        ),
      ],
    );
  }
}
