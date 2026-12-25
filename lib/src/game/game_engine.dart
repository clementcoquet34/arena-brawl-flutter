import 'dart:math' as math;

import 'vec2.dart';

enum Team { blue, red }

enum GamePhase { playing, finished }

class Actor {
  Actor({
    required this.name,
    required this.team,
    required this.isPlayer,
    required this.position,
    this.radius = 18,
    this.speed = 150,
  });

  final String name;
  final Team team;
  final bool isPlayer;
  final double radius;
  final double speed;
  Vec2 position;
  Vec2 velocity = Vec2.zero;
}

class Ball {
  Ball({required this.position, this.radius = 12});

  final double radius;
  Vec2 position;
  Vec2 velocity = Vec2.zero;
}

class ArenaRect {
  const ArenaRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  final double x;
  final double y;
  final double width;
  final double height;
}

class ArenaCircle {
  const ArenaCircle({required this.center, required this.radius});

  final Vec2 center;
  final double radius;
}

class GameEngine {
  GameEngine({int? seed})
    : _random = math.Random(seed),
      actors = _createActors(),
      ball = Ball(position: Vec2(arenaWidth / 2, arenaHeight / 2)),
      walls = const [
        ArenaRect(x: 440, y: 70, width: 120, height: 36),
        ArenaRect(x: 440, y: 494, width: 120, height: 36),
        ArenaRect(x: 190, y: 250, width: 36, height: 100),
        ArenaRect(x: 774, y: 250, width: 36, height: 100),
        ArenaRect(x: 500, y: 110, width: 36, height: 90),
        ArenaRect(x: 500, y: 400, width: 36, height: 90),
      ],
      water = const [
        ArenaCircle(center: Vec2(110, 100), radius: 55),
        ArenaCircle(center: Vec2(890, 500), radius: 55),
      ],
      bushes = const [
        ArenaCircle(center: Vec2(300, 140), radius: 48),
        ArenaCircle(center: Vec2(700, 460), radius: 48),
        ArenaCircle(center: Vec2(500, 300), radius: 62),
      ];

  static const double arenaWidth = 1000;
  static const double arenaHeight = 600;
  static const double goalTop = 220;
  static const double goalBottom = 380;
  static const int winningScore = 3;
  static const double matchDuration = 60;

  final math.Random _random;
  final List<Actor> actors;
  final List<ArenaRect> walls;
  final List<ArenaCircle> water;
  final List<ArenaCircle> bushes;
  Ball ball;
  int blueScore = 0;
  int redScore = 0;
  double timeLeft = matchDuration;
  GamePhase phase = GamePhase.playing;

  Actor get player => actors.firstWhere((actor) => actor.isPlayer);

  Team? get winner {
    if (blueScore == redScore) {
      return null;
    }
    return blueScore > redScore ? Team.blue : Team.red;
  }

  void update(double deltaSeconds, Vec2 playerInput, bool shoot) {
    if (phase == GamePhase.finished) {
      return;
    }
    final dt = clampDouble(deltaSeconds, 0, 0.05);
    timeLeft = math.max(0.0, timeLeft - dt);
    if (timeLeft == 0) {
      phase = GamePhase.finished;
      return;
    }

    _movePlayer(dt, playerInput, shoot);
    _moveBots(dt);
    _moveBall(dt);
    _collideBallWithActors();
    _collideBallWithObstacles();
    _collideBallWithBounds();

    if (blueScore >= winningScore || redScore >= winningScore) {
      phase = GamePhase.finished;
    }
  }

  void reset() {
    blueScore = 0;
    redScore = 0;
    timeLeft = matchDuration;
    phase = GamePhase.playing;
    _resetPositions();
  }

  static List<Actor> _createActors() => [
    Actor(
      name: 'Vous',
      team: Team.blue,
      isPlayer: true,
      position: const Vec2(280, 300),
    ),
    Actor(
      name: 'Allié 1',
      team: Team.blue,
      isPlayer: false,
      position: const Vec2(180, 210),
    ),
    Actor(
      name: 'Allié 2',
      team: Team.blue,
      isPlayer: false,
      position: const Vec2(180, 390),
    ),
    Actor(
      name: 'Ennemi 1',
      team: Team.red,
      isPlayer: false,
      position: const Vec2(720, 300),
    ),
    Actor(
      name: 'Ennemi 2',
      team: Team.red,
      isPlayer: false,
      position: const Vec2(820, 210),
    ),
    Actor(
      name: 'Ennemi 3',
      team: Team.red,
      isPlayer: false,
      position: const Vec2(820, 390),
    ),
  ];

  void _movePlayer(double dt, Vec2 input, bool shoot) {
    final direction = input.clamped(1);
    player.velocity = direction * player.speed;
    if (shoot && player.position.distanceTo(ball.position) < 110) {
      _kick(player, Vec2(arenaWidth, (goalTop + goalBottom) / 2), 900);
    }
    _moveActor(player, dt);
  }

  void _moveBots(double dt) {
    for (final team in Team.values) {
      final teamActors = actors.where((actor) => actor.team == team).toList()
        ..sort(
          (a, b) => a.position
              .distanceTo(ball.position)
              .compareTo(b.position.distanceTo(ball.position)),
        );
      final chaser = teamActors.first;
      for (final actor in teamActors) {
        final target = actor == chaser
            ? ball.position
            : _supportPosition(actor);
        _moveActorToward(actor, target, dt);
        final kickDistance = actor.radius + ball.radius + 14;
        if (actor == chaser &&
            actor.position.distanceTo(ball.position) < kickDistance) {
          _kick(actor, _goalFor(actor.team), 650 + _random.nextDouble() * 150);
        }
      }
    }
  }

  Vec2 _supportPosition(Actor actor) {
    final goalX = actor.team == Team.blue ? 650.0 : 350.0;
    final offset = actor.position.dy < ball.position.dy ? -70.0 : 70.0;
    return Vec2(
      clampDouble(goalX, 80, arenaWidth - 80),
      clampDouble(ball.position.dy + offset, 60, arenaHeight - 60),
    );
  }

  Vec2 _goalFor(Team team) {
    return team == Team.blue
        ? Vec2(arenaWidth, (goalTop + goalBottom) / 2)
        : Vec2(0, (goalTop + goalBottom) / 2);
  }

  void _moveActorToward(Actor actor, Vec2 target, double dt) {
    final difference = target - actor.position;
    actor.velocity = difference.length < 12
        ? Vec2.zero
        : difference.normalized() * actor.speed;
    _moveActor(actor, dt);
  }

  void _moveActor(Actor actor, double dt) {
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

  void _moveBall(double dt) {
    ball.position += ball.velocity * dt;
    ball.velocity = ball.velocity * math.pow(0.32, dt).toDouble();
    if (ball.velocity.length < 4) {
      ball.velocity = Vec2.zero;
    }
  }

  void _collideBallWithActors() {
    for (final actor in actors) {
      final difference = ball.position - actor.position;
      final minDistance = actor.radius + ball.radius;
      if (difference.length >= minDistance) {
        continue;
      }
      final normal = difference.length == 0
          ? const Vec2(1, 0)
          : difference.normalized();
      ball.position = actor.position + normal * minDistance;
      final speed = math.max(250.0, actor.velocity.length + 180);
      ball.velocity = normal * speed + actor.velocity * 0.35;
    }
  }

  void _collideBallWithObstacles() {
    for (final wall in walls) {
      final resolved = _resolveCircleRect(ball.position, ball.radius, wall);
      if ((resolved - ball.position).length > 0.001) {
        final normal = (resolved - ball.position).normalized();
        ball.position = resolved;
        _reflectBall(normal);
      }
    }
    for (final pool in water) {
      final resolved = _resolveCircleCircle(
        ball.position,
        ball.radius,
        pool.center,
        pool.radius,
      );
      if ((resolved - ball.position).length > 0.001) {
        final normal = (resolved - ball.position).normalized();
        ball.position = resolved;
        _reflectBall(normal);
      }
    }
  }

  void _reflectBall(Vec2 normal) {
    final dot = ball.velocity.dx * normal.dx + ball.velocity.dy * normal.dy;
    if (dot < 0) {
      ball.velocity = (ball.velocity - normal * (2 * dot)) * 0.78;
    }
  }

  void _collideBallWithBounds() {
    final inGoalMouth =
        ball.position.dy > goalTop && ball.position.dy < goalBottom;
    if (inGoalMouth) {
      if (ball.position.dx < 0) {
        _score(Team.red);
        return;
      }
      if (ball.position.dx > arenaWidth) {
        _score(Team.blue);
        return;
      }
    } else {
      if (ball.position.dx < ball.radius) {
        ball.position = Vec2(ball.radius, ball.position.dy);
        ball.velocity = Vec2(ball.velocity.dx.abs() * 0.75, ball.velocity.dy);
      }
      if (ball.position.dx > arenaWidth - ball.radius) {
        ball.position = Vec2(arenaWidth - ball.radius, ball.position.dy);
        ball.velocity = Vec2(-ball.velocity.dx.abs() * 0.75, ball.velocity.dy);
      }
    }
    if (ball.position.dy < ball.radius) {
      ball.position = Vec2(ball.position.dx, ball.radius);
      ball.velocity = Vec2(ball.velocity.dx, ball.velocity.dy.abs() * 0.75);
    }
    if (ball.position.dy > arenaHeight - ball.radius) {
      ball.position = Vec2(ball.position.dx, arenaHeight - ball.radius);
      ball.velocity = Vec2(ball.velocity.dx, -ball.velocity.dy.abs() * 0.75);
    }
  }

  void _score(Team scoringTeam) {
    if (scoringTeam == Team.blue) {
      blueScore += 1;
    } else {
      redScore += 1;
    }
    _resetPositions();
  }

  void _resetPositions() {
    final freshActors = _createActors();
    for (var index = 0; index < actors.length; index++) {
      actors[index].position = freshActors[index].position;
      actors[index].velocity = Vec2.zero;
    }
    ball.position = Vec2(arenaWidth / 2, arenaHeight / 2);
    ball.velocity = Vec2.zero;
  }

  void _kick(Actor actor, Vec2 target, double force) {
    final direction = (target - actor.position).normalized();
    ball.position =
        actor.position + direction * (actor.radius + ball.radius + 2);
    ball.velocity = direction * force + actor.velocity * 0.25;
  }

  Vec2 _clampToArena(Vec2 position, double radius) {
    return Vec2(
      clampDouble(position.dx, radius, arenaWidth - radius),
      clampDouble(position.dy, radius, arenaHeight - radius),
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
