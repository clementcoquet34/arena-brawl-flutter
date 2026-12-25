import 'dart:math' as math;

import 'game_engine.dart';
import 'vec2.dart';

enum ArcadeMode {
  survivorSolo,
  survivorDuo,
  survivorTrio,
  duel,
  gemGrab,
  heist,
  bounty,
  hotZone,
  siege,
  prime,
}

extension ArcadeModeLabel on ArcadeMode {
  String get label {
    switch (this) {
      case ArcadeMode.survivorSolo:
        return 'Survivor solo';
      case ArcadeMode.survivorDuo:
        return 'Survivor duo';
      case ArcadeMode.survivorTrio:
        return 'Survivor trio';
      case ArcadeMode.duel:
        return 'Duel';
      case ArcadeMode.gemGrab:
        return 'Raid de gemmes';
      case ArcadeMode.heist:
        return 'Braquage';
      case ArcadeMode.bounty:
        return 'Prime de chasse';
      case ArcadeMode.hotZone:
        return 'Zone chaude';
      case ArcadeMode.siege:
        return 'Siège';
      case ArcadeMode.prime:
        return 'Prime';
    }
  }

  String get description {
    switch (this) {
      case ArcadeMode.survivorSolo:
        return 'Solo hors connexion : restez le dernier survivant.';
      case ArcadeMode.survivorDuo:
        return 'Duo hors connexion : éliminez l’équipe adverse.';
      case ArcadeMode.survivorTrio:
        return 'Trio hors connexion : éliminez l’équipe adverse.';
      case ArcadeMode.duel:
        return 'Duel hors connexion en 1 contre 1.';
      case ArcadeMode.gemGrab:
        return 'Collectez les gemmes pour remplir votre coffret.';
      case ArcadeMode.heist:
        return 'Volez le coffre adverse et rapportez-le à votre base.';
      case ArcadeMode.bounty:
        return 'Ramassez les primes pour marquer des points.';
      case ArcadeMode.hotZone:
        return 'Restez dans la zone pour capturer des points.';
      case ArcadeMode.siege:
        return 'Détruisez la tourelle adverse avant la fin du temps.';
      case ArcadeMode.prime:
        return 'Collectez les orbes de pouvoir pour gagner.';
    }
  }

  bool get usesPickups =>
      this == ArcadeMode.gemGrab ||
      this == ArcadeMode.prime ||
      this == ArcadeMode.bounty;
}

class ArcadeActor {
  ArcadeActor({
    required this.id,
    required this.name,
    required this.team,
    required this.position,
    required this.isPlayer,
    required this.maxHealth,
    this.speed = 140,
    this.radius = 16,
  }) : health = maxHealth;

  final int id;
  final String name;
  final int team;
  final bool isPlayer;
  final double maxHealth;
  final double speed;
  final double radius;
  Vec2 position;
  Vec2 velocity = Vec2.zero;
  double health;
  double cooldown = 0;
  bool alive = true;
}

class ArcadeBullet {
  ArcadeBullet({
    required this.ownerId,
    required this.team,
    required this.position,
    required this.velocity,
    required this.damage,
    this.radius = 4,
    this.isSuper = false,
  });

  final int ownerId;
  final int team;
  final double damage;
  final double radius;
  final bool isSuper;
  Vec2 position;
  Vec2 velocity;
  double life = 2;
}

class ArcadePickup {
  ArcadePickup({required this.position});

  final double radius = 10;
  Vec2 position;
  bool collected = false;
}

class ArcadeEngine {
  ArcadeEngine({required this.mode, int? seed}) : _random = math.Random(seed) {
    actors = _createActors(mode);
    bullets = <ArcadeBullet>[];
    pickups = <ArcadePickup>[];
    walls = const [
      ArenaRect(x: 440, y: 70, width: 120, height: 36),
      ArenaRect(x: 440, y: 494, width: 120, height: 36),
      ArenaRect(x: 190, y: 250, width: 36, height: 100),
      ArenaRect(x: 774, y: 250, width: 36, height: 100),
      ArenaRect(x: 500, y: 110, width: 36, height: 90),
      ArenaRect(x: 500, y: 400, width: 36, height: 90),
    ];
    water = const [
      ArenaCircle(center: Vec2(110, 100), radius: 55),
      ArenaCircle(center: Vec2(890, 500), radius: 55),
    ];
    bushes = const [
      ArenaCircle(center: Vec2(300, 140), radius: 48),
      ArenaCircle(center: Vec2(700, 460), radius: 48),
      ArenaCircle(center: Vec2(500, 300), radius: 62),
    ];
    if (mode == ArcadeMode.siege) {
      turretHealth = 300;
    }
    if (mode.usesPickups) {
      for (var index = 0; index < 5; index++) {
        _addPickup();
      }
    }
  }

  late final List<ArcadeActor> actors;
  late final List<ArcadeBullet> bullets;
  late final List<ArcadePickup> pickups;
  late final List<ArenaRect> walls;
  late final List<ArenaCircle> water;
  late final List<ArenaCircle> bushes;

  final ArcadeMode mode;
  final math.Random _random;
  final Vec2 blueBase = const Vec2(80, 300);
  final Vec2 redBase = const Vec2(920, 300);
  final Vec2 hotZoneCenter = const Vec2(500, 300);
  final double hotZoneRadius = 90;
  final Vec2 turretPosition = const Vec2(900, 300);
  Vec2 blueSafe = const Vec2(120, 300);
  Vec2 redSafe = const Vec2(880, 300);
  int? turretHealth;
  int? safeCarrierId;
  double blueScore = 0;
  double redScore = 0;
  double timeLeft = 60;
  GamePhase phase = GamePhase.playing;
  String? resultMessage;
  double superCooldown = 0;
  double _spawnTimer = 3;

  ArcadeActor get player => actors.firstWhere((actor) => actor.isPlayer);

  int get aliveCount => actors.where((actor) => actor.alive).length;

  static List<ArcadeActor> _createActors(ArcadeMode mode) {
    switch (mode) {
      case ArcadeMode.survivorSolo:
        return List.generate(8, (index) {
          final angle = index * math.pi * 2 / 8;
          return ArcadeActor(
            id: index,
            name: index == 0 ? 'Vous' : 'Bot ${index + 1}',
            team: index,
            position: Vec2(
              500 + math.cos(angle) * 260,
              300 + math.sin(angle) * 190,
            ),
            isPlayer: index == 0,
            maxHealth: 100,
          );
        });
      case ArcadeMode.survivorDuo:
        return _createTeamActors(2, 120);
      case ArcadeMode.survivorTrio:
        return _createTeamActors(3, 120);
      case ArcadeMode.duel:
        return [
          ArcadeActor(
            id: 0,
            name: 'Vous',
            team: 0,
            position: const Vec2(250, 300),
            isPlayer: true,
            maxHealth: 150,
          ),
          ArcadeActor(
            id: 1,
            name: 'Bot Duel',
            team: 1,
            position: const Vec2(750, 300),
            isPlayer: false,
            maxHealth: 150,
          ),
        ];
      default:
        return _createTeamActors(3, 100);
    }
  }

  static List<ArcadeActor> _createTeamActors(int perTeam, double health) {
    final result = <ArcadeActor>[];
    var id = 0;
    for (var team = 0; team < 2; team++) {
      for (var index = 0; index < perTeam; index++) {
        final y = perTeam == 2 ? 200.0 + index * 200 : 150.0 + index * 150;
        result.add(
          ArcadeActor(
            id: id,
            name: id == 0 ? 'Vous' : 'Bot ${id + 1}',
            team: team,
            position: Vec2(team == 0 ? 220 : 780, y),
            isPlayer: id == 0,
            maxHealth: health,
          ),
        );
        id += 1;
      }
    }
    return result;
  }

  void update(
    double deltaSeconds,
    Vec2 playerInput,
    bool shoot, {
    Vec2 aimInput = Vec2.zero,
    bool superRequested = false,
  }) {
    if (phase == GamePhase.finished) {
      return;
    }
    final dt = clampDouble(deltaSeconds, 0, 0.05);
    timeLeft = math.max(0.0, timeLeft - dt);
    superCooldown = math.max(0.0, superCooldown - dt);
    _updatePlayer(dt, playerInput, shoot, aimInput, superRequested);
    _updateBots(dt);
    _updateBullets(dt);
    _updatePickups(dt);
    _updateObjectives(dt);
    _checkEnd();
  }

  void reset() {
    final fresh = ArcadeEngine(mode: mode, seed: _random.nextInt(1000000));
    actors
      ..clear()
      ..addAll(fresh.actors);
    bullets
      ..clear()
      ..addAll(fresh.bullets);
    pickups
      ..clear()
      ..addAll(fresh.pickups);
    blueSafe = fresh.blueSafe;
    redSafe = fresh.redSafe;
    turretHealth = fresh.turretHealth;
    safeCarrierId = null;
    blueScore = 0;
    redScore = 0;
    timeLeft = 60;
    phase = GamePhase.playing;
    resultMessage = null;
    superCooldown = 0;
    _spawnTimer = 3;
  }

  void _updatePlayer(
    double dt,
    Vec2 input,
    bool shoot,
    Vec2 aimInput,
    bool superRequested,
  ) {
    final actor = player;
    if (!actor.alive) {
      return;
    }
    actor.cooldown -= dt;
    actor.velocity = input.clamped(1) * actor.speed;
    _moveActor(actor, dt);

    final aimDirection = aimInput.length > 0.1
        ? aimInput.normalized()
        : _defaultAimDirection(actor, input);
    if (superRequested && superCooldown <= 0 && aimDirection != null) {
      _fireDirection(actor, aimDirection, isSuper: true);
      superCooldown = 5;
    }
    if (shoot && actor.cooldown <= 0 && aimDirection != null) {
      _fireDirection(actor, aimDirection);
      actor.cooldown = mode == ArcadeMode.duel ? 0.5 : 0.35;
    }
  }

  Vec2? _defaultAimDirection(ArcadeActor actor, Vec2 input) {
    if (mode == ArcadeMode.siege) {
      return (turretPosition - actor.position).normalized();
    }
    final enemy = _nearestEnemy(actor);
    if (enemy != null) {
      return (enemy.position - actor.position).normalized();
    }
    if (input.length > 0.1) {
      return input.normalized();
    }
    return null;
  }

  void _updateBots(double dt) {
    for (final actor in actors) {
      if (actor.isPlayer || !actor.alive) {
        continue;
      }
      actor.cooldown -= dt;
      final enemy = _nearestEnemy(actor);
      final target = _botTarget(actor, enemy);
      _moveActorToward(actor, target, dt);

      if (enemy != null &&
          actor.position.distanceTo(enemy.position) < 420 &&
          actor.cooldown <= 0) {
        _fire(actor, enemy.position);
        actor.cooldown = 0.9 + _random.nextDouble() * 0.5;
      } else if (mode == ArcadeMode.siege &&
          actor.team == 0 &&
          actor.position.distanceTo(turretPosition) < 420 &&
          actor.cooldown <= 0) {
        _fire(actor, turretPosition);
        actor.cooldown = 0.8;
      }
    }
  }

  Vec2 _botTarget(ArcadeActor actor, ArcadeActor? enemy) {
    switch (mode) {
      case ArcadeMode.gemGrab:
      case ArcadeMode.prime:
      case ArcadeMode.bounty:
        final pickup = _nearestPickup(actor.position);
        return pickup?.position ?? enemy?.position ?? hotZoneCenter;
      case ArcadeMode.heist:
        if (safeCarrierId == actor.id) {
          return actor.team == 0 ? blueBase : redBase;
        }
        if (safeCarrierId == null) {
          return actor.team == 0 ? redSafe : blueSafe;
        }
        final carrier = _actorById(safeCarrierId!);
        return carrier?.position ?? (actor.team == 0 ? redSafe : blueSafe);
      case ArcadeMode.hotZone:
        return hotZoneCenter;
      case ArcadeMode.siege:
        return actor.team == 0 ? turretPosition : enemy?.position ?? blueBase;
      default:
        return enemy?.position ?? hotZoneCenter;
    }
  }

  void _moveActorToward(ArcadeActor actor, Vec2 target, double dt) {
    final difference = target - actor.position;
    actor.velocity = difference.length < 90
        ? Vec2.zero
        : difference.normalized() * actor.speed;
    _moveActor(actor, dt);
  }

  void _moveActor(ArcadeActor actor, double dt) {
    var next = actor.position + actor.velocity * dt;
    next = _clampToArena(next, actor.radius);
    for (final wall in walls) {
      next = _resolveCircleRect(next, actor.radius, wall);
    }
    for (final pool in water) {
      next = _resolveCircleCircle(next, actor.radius, pool.center, pool.radius);
    }
    actor.position = _clampToArena(next, actor.radius);
  }

  ArcadeActor? _nearestEnemy(ArcadeActor actor) {
    ArcadeActor? nearest;
    var nearestDistance = double.infinity;
    for (final candidate in actors) {
      if (!candidate.alive ||
          candidate.id == actor.id ||
          candidate.team == actor.team) {
        continue;
      }
      final distance = actor.position.distanceTo(candidate.position);
      if (distance < nearestDistance) {
        nearest = candidate;
        nearestDistance = distance;
      }
    }
    return nearest;
  }

  ArcadePickup? _nearestPickup(Vec2 position) {
    ArcadePickup? nearest;
    var nearestDistance = double.infinity;
    for (final pickup in pickups) {
      final distance = position.distanceTo(pickup.position);
      if (distance < nearestDistance) {
        nearest = pickup;
        nearestDistance = distance;
      }
    }
    return nearest;
  }

  ArcadeActor? _actorById(int id) {
    for (final actor in actors) {
      if (actor.id == id) {
        return actor;
      }
    }
    return null;
  }

  void _fire(ArcadeActor actor, Vec2 target) {
    _fireDirection(actor, (target - actor.position).normalized());
  }

  void _fireDirection(
    ArcadeActor actor,
    Vec2 direction, {
    bool isSuper = false,
  }) {
    bullets.add(
      ArcadeBullet(
        ownerId: actor.id,
        team: actor.team,
        position: actor.position + direction * (actor.radius + 6),
        velocity: direction * (isSuper ? 520 : 420),
        damage: isSuper
            ? 40
            : mode == ArcadeMode.duel
            ? 18
            : 12,
        radius: isSuper ? 8 : 4,
        isSuper: isSuper,
      ),
    );
  }

  void _updateBullets(double dt) {
    for (final bullet in bullets) {
      bullet.position += bullet.velocity * dt;
      bullet.life -= dt;
      if (bullet.life <= 0 ||
          bullet.position.dx < 0 ||
          bullet.position.dx > 1000 ||
          bullet.position.dy < 0 ||
          bullet.position.dy > 600) {
        continue;
      }
      for (final wall in walls) {
        if (_pointInRect(bullet.position, wall, 4)) {
          bullet.life = 0;
          break;
        }
      }
      if (bullet.life <= 0) {
        continue;
      }
      for (final pool in water) {
        if (bullet.position.distanceTo(pool.center) < pool.radius) {
          bullet.life = 0;
          break;
        }
      }
      if (bullet.life <= 0) {
        continue;
      }
      for (final actor in actors) {
        if (!actor.alive ||
            actor.id == bullet.ownerId ||
            actor.team == bullet.team) {
          continue;
        }
        if (bullet.position.distanceTo(actor.position) <
            actor.radius + bullet.radius) {
          actor.health -= bullet.damage;
          bullet.life = 0;
          if (actor.health <= 0) {
            _eliminate(actor);
          }
          break;
        }
      }
      if (bullet.life <= 0) {
        continue;
      }
      if (mode == ArcadeMode.siege &&
          bullet.team == 0 &&
          bullet.position.distanceTo(turretPosition) < 34) {
        turretHealth = math.max(0, (turretHealth ?? 0) - bullet.damage).toInt();
        bullet.life = 0;
      }
    }
    bullets.removeWhere((bullet) => bullet.life <= 0);
  }

  bool _pointInRect(Vec2 point, ArenaRect rect, double padding) {
    return point.dx >= rect.x - padding &&
        point.dx <= rect.x + rect.width + padding &&
        point.dy >= rect.y - padding &&
        point.dy <= rect.y + rect.height + padding;
  }

  void _eliminate(ArcadeActor actor) {
    actor.alive = false;
    actor.health = 0;
    if (mode == ArcadeMode.bounty) {
      pickups.add(ArcadePickup(position: actor.position));
    }
    if (safeCarrierId == actor.id) {
      safeCarrierId = null;
      if (actor.team == 0) {
        redSafe = actor.position;
      } else {
        blueSafe = actor.position;
      }
    }
  }

  void _updatePickups(double dt) {
    if (!mode.usesPickups) {
      return;
    }
    _spawnTimer -= dt;
    if (_spawnTimer <= 0 && pickups.length < 8) {
      _addPickup();
      _spawnTimer = 3;
    }
    for (final actor in actors) {
      if (!actor.alive) {
        continue;
      }
      for (final pickup in pickups) {
        if (pickup.collected) {
          continue;
        }
        if (actor.position.distanceTo(pickup.position) <
            actor.radius + pickup.radius) {
          pickup.collected = true;
          if (actor.team == 0) {
            blueScore += 1;
          } else {
            redScore += 1;
          }
        }
      }
    }
    pickups.removeWhere((pickup) => pickup.collected);
  }

  void _addPickup() {
    pickups.add(
      ArcadePickup(
        position: Vec2(
          100 + _random.nextDouble() * 800,
          80 + _random.nextDouble() * 440,
        ),
      ),
    );
  }

  void _updateObjectives(double dt) {
    if (mode == ArcadeMode.heist) {
      _updateHeist();
    }
    if (mode == ArcadeMode.hotZone) {
      var blueInside = 0;
      var redInside = 0;
      for (final actor in actors) {
        if (!actor.alive ||
            actor.position.distanceTo(hotZoneCenter) > hotZoneRadius) {
          continue;
        }
        if (actor.team == 0) {
          blueInside += 1;
        } else {
          redInside += 1;
        }
      }
      if (blueInside > 0 && redInside == 0) {
        blueScore += dt * 12;
      }
      if (redInside > 0 && blueInside == 0) {
        redScore += dt * 12;
      }
    }
  }

  void _updateHeist() {
    if (safeCarrierId == null) {
      for (final actor in actors) {
        if (!actor.alive) {
          continue;
        }
        if (actor.team == 0 && actor.position.distanceTo(redSafe) < 34) {
          safeCarrierId = actor.id;
          break;
        }
        if (actor.team == 1 && actor.position.distanceTo(blueSafe) < 34) {
          safeCarrierId = actor.id;
          break;
        }
      }
      return;
    }
    final carrier = _actorById(safeCarrierId!);
    if (carrier == null || !carrier.alive) {
      safeCarrierId = null;
      return;
    }
    if (carrier.team == 0 && carrier.position.distanceTo(blueBase) < 45) {
      blueScore += 1;
      _resetSafes();
    }
    if (carrier.team == 1 && carrier.position.distanceTo(redBase) < 45) {
      redScore += 1;
      _resetSafes();
    }
  }

  void _resetSafes() {
    safeCarrierId = null;
    blueSafe = const Vec2(120, 300);
    redSafe = const Vec2(880, 300);
  }

  void _checkEnd() {
    if (phase == GamePhase.finished) {
      return;
    }
    switch (mode) {
      case ArcadeMode.survivorSolo:
        if (!player.alive) {
          _finish('Défaite');
        } else if (aliveCount == 1) {
          _finish('Victoire !');
        } else if (timeLeft == 0) {
          _finishByHealth();
        }
        break;
      case ArcadeMode.survivorDuo:
      case ArcadeMode.survivorTrio:
        final blueAlive = actors.any((actor) => actor.team == 0 && actor.alive);
        final redAlive = actors.any((actor) => actor.team == 1 && actor.alive);
        if (!blueAlive) {
          _finish('Défaite');
        } else if (!redAlive) {
          _finish('Victoire !');
        } else if (timeLeft == 0) {
          _finishByHealth();
        }
        break;
      case ArcadeMode.duel:
        final bot = actors.firstWhere((actor) => !actor.isPlayer);
        if (!player.alive) {
          _finish('Défaite');
        } else if (!bot.alive) {
          _finish('Victoire !');
        } else if (timeLeft == 0) {
          _finish(player.health >= bot.health ? 'Victoire !' : 'Défaite');
        }
        break;
      case ArcadeMode.gemGrab:
        _checkScoreEnd(10);
        break;
      case ArcadeMode.prime:
        _checkScoreEnd(8);
        break;
      case ArcadeMode.bounty:
        _checkScoreEnd(5);
        break;
      case ArcadeMode.heist:
        _checkScoreEnd(2);
        break;
      case ArcadeMode.hotZone:
        _checkScoreEnd(100);
        break;
      case ArcadeMode.siege:
        if ((turretHealth ?? 0) <= 0) {
          _finish('Victoire !');
        } else if (!player.alive) {
          _finish('Défaite');
        } else if (timeLeft == 0) {
          _finish('Défaite');
        }
        break;
    }
  }

  void _checkScoreEnd(double target) {
    if (blueScore >= target) {
      _finish('Victoire !');
    } else if (redScore >= target) {
      _finish('Défaite');
    } else if (timeLeft == 0) {
      _finish(blueScore >= redScore ? 'Victoire !' : 'Défaite');
    }
  }

  void _finishByHealth() {
    final aliveActors = actors.where((actor) => actor.alive).toList();
    if (aliveActors.isEmpty) {
      _finish('Défaite');
      return;
    }
    aliveActors.sort((a, b) => b.health.compareTo(a.health));
    _finish(aliveActors.first.isPlayer ? 'Victoire !' : 'Défaite');
  }

  void _finish(String message) {
    phase = GamePhase.finished;
    resultMessage = message;
  }

  Vec2 _clampToArena(Vec2 position, double radius) {
    return Vec2(
      clampDouble(position.dx, radius, 1000 - radius),
      clampDouble(position.dy, radius, 600 - radius),
    );
  }

  Vec2 _resolveCircleCircle(
    Vec2 position,
    double radius,
    Vec2 center,
    double otherRadius,
  ) {
    final difference = position - center;
    final minDistance = radius + otherRadius;
    if (difference.length >= minDistance) {
      return position;
    }
    final normal = difference.length == 0
        ? const Vec2(1, 0)
        : difference.normalized();
    return center + normal * minDistance;
  }

  Vec2 _resolveCircleRect(Vec2 position, double radius, ArenaRect rect) {
    final closest = Vec2(
      clampDouble(position.dx, rect.x, rect.x + rect.width),
      clampDouble(position.dy, rect.y, rect.y + rect.height),
    );
    final difference = position - closest;
    final distance = difference.length;
    if (distance >= radius) {
      return position;
    }
    if (distance > 0.001) {
      return closest + difference.normalized() * radius;
    }
    final left = (position.dx - rect.x).abs();
    final right = (rect.x + rect.width - position.dx).abs();
    final top = (position.dy - rect.y).abs();
    final bottom = (rect.y + rect.height - position.dy).abs();
    var nearest = left;
    var side = 0;
    if (right < nearest) {
      nearest = right;
      side = 1;
    }
    if (top < nearest) {
      nearest = top;
      side = 2;
    }
    if (bottom < nearest) {
      side = 3;
    }
    switch (side) {
      case 0:
        return Vec2(rect.x - radius, position.dy);
      case 1:
        return Vec2(rect.x + rect.width + radius, position.dy);
      case 2:
        return Vec2(position.dx, rect.y - radius);
      default:
        return Vec2(position.dx, rect.y + rect.height + radius);
    }
  }
}
