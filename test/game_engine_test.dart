import 'package:arena_brawl_flutter/src/game/arcade_engine.dart';
import 'package:arena_brawl_flutter/src/game/game_engine.dart';
import 'package:arena_brawl_flutter/src/game/vec2.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Brawl Ball attribue un but à l’équipe bleue', () {
    final engine = GameEngine(seed: 1);
    engine.ball.position = Vec2(
      GameEngine.arenaWidth + 1,
      (GameEngine.goalTop + GameEngine.goalBottom) / 2,
    );
    engine.ball.velocity = Vec2.zero;

    engine.update(0.016, Vec2.zero, false);

    expect(engine.blueScore, 1);
  });

  test('Survivor solo crée huit combattants', () {
    final engine = ArcadeEngine(mode: ArcadeMode.survivorSolo, seed: 1);

    expect(engine.actors, hasLength(8));
  });

  test('Raid de gemmes attribue un point au ramassage', () {
    final engine = ArcadeEngine(mode: ArcadeMode.gemGrab, seed: 1);
    engine.pickups.clear();
    engine.pickups.add(ArcadePickup(position: engine.player.position));

    engine.update(0.016, Vec2.zero, false);

    expect(engine.blueScore, 1);
  });

  test('Le super tire un projectile plus fort', () {
    final engine = ArcadeEngine(mode: ArcadeMode.duel, seed: 1);

    engine.update(
      0.016,
      Vec2.zero,
      false,
      aimInput: const Vec2(1, 0),
      superRequested: true,
    );

    expect(engine.bullets, hasLength(1));
    expect(engine.bullets.single.isSuper, isTrue);
    expect(engine.superCooldown, 5);
  });
}
