import '../lib/src/game/arcade_engine.dart';
import '../lib/src/game/game_engine.dart';
import '../lib/src/game/vec2.dart';
import '../lib/src/lobby/hero.dart';

void main() {
  final brawlBall = GameEngine(seed: 1);
  brawlBall.ball.position = Vec2(
    GameEngine.arenaWidth + 1,
    (GameEngine.goalTop + GameEngine.goalBottom) / 2,
  );
  brawlBall.ball.velocity = Vec2.zero;
  brawlBall.update(0.016, Vec2.zero, false);
  assert(brawlBall.blueScore == 1);

  final survivor = ArcadeEngine(mode: ArcadeMode.survivorSolo, seed: 1);
  assert(survivor.actors.length == 8);

  final gemGrab = ArcadeEngine(mode: ArcadeMode.gemGrab, seed: 1);
  gemGrab.pickups.clear();
  gemGrab.pickups.add(ArcadePickup(position: gemGrab.player.position));
  gemGrab.update(0.016, Vec2.zero, false);
  assert(gemGrab.blueScore == 1);

  final superEngine = ArcadeEngine(mode: ArcadeMode.duel, seed: 1);
  superEngine.update(
    0.016,
    Vec2.zero,
    false,
    aimInput: const Vec2(1, 0),
    superRequested: true,
  );
  assert(superEngine.bullets.length == 1);
  assert(superEngine.bullets.single.isSuper);
  assert(superEngine.superCooldown == 5);

  final heroes = HeroRepository.all();
  assert(heroes.length == 100);
  assert(heroes.map((hero) => hero.name).toSet().length == 100);
  assert(
    heroes.map((hero) => hero.weapon).toSet().length ==
        HeroWeapon.values.length,
  );

  print('Vérifications des moteurs et du roster : OK');
}
