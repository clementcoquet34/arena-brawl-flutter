import 'package:flutter/material.dart';

import 'arcade_engine.dart';
import 'game_engine.dart';
import 'vec2.dart';

class ArcadePainter extends CustomPainter {
  const ArcadePainter({required this.engine});

  final ArcadeEngine engine;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFE8A85C),
    );

    final scale = size.height / 420;
    final visibleWidth = size.width / scale;
    final visibleHeight = size.height / scale;
    final playerPosition = engine.player.position;
    final centerX = visibleWidth >= 1000
        ? 500.0
        : clampDouble(
            playerPosition.dx,
            visibleWidth / 2,
            1000 - visibleWidth / 2,
          );
    final centerY = visibleHeight >= 600
        ? 300.0
        : clampDouble(
            playerPosition.dy,
            visibleHeight / 2,
            600 - visibleHeight / 2,
          );

    canvas.save();
    canvas.translate(
      size.width / 2 - centerX * scale,
      size.height / 2 - centerY * scale,
    );
    canvas.scale(scale);
    _drawArena(canvas);
    canvas.restore();
  }

  void _drawArena(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 1000, 600),
      Paint()..color = const Color(0xFFE8A85C),
    );

    for (final pool in engine.water) {
      canvas.drawCircle(
        Offset(pool.center.dx, pool.center.dy),
        pool.radius,
        Paint()..color = const Color(0xFF42A5F5),
      );
    }
    for (final bush in engine.bushes) {
      canvas.drawCircle(
        Offset(bush.center.dx, bush.center.dy),
        bush.radius,
        Paint()..color = const Color(0xFFF9C74F),
      );
    }
    for (final wall in engine.walls) {
      canvas.drawRect(
        Rect.fromLTWH(wall.x, wall.y, wall.width, wall.height),
        Paint()..color = const Color(0xFF9C6644),
      );
    }

    if (engine.mode == ArcadeMode.heist) {
      _drawBase(canvas, engine.blueBase, const Color(0xFF3498DB));
      _drawBase(canvas, engine.redBase, const Color(0xFFE74C3C));
      final carrier = engine.safeCarrierId == null
          ? null
          : engine.actors
                .where((actor) => actor.id == engine.safeCarrierId)
                .firstOrNull;
      if (carrier != null) {
        _drawSafe(canvas, carrier.position);
      } else {
        _drawSafe(canvas, engine.blueSafe);
        _drawSafe(canvas, engine.redSafe);
      }
    }

    if (engine.mode == ArcadeMode.hotZone) {
      canvas.drawCircle(
        Offset(engine.hotZoneCenter.dx, engine.hotZoneCenter.dy),
        engine.hotZoneRadius,
        Paint()..color = Colors.white.withOpacity(0.25),
      );
      canvas.drawCircle(
        Offset(engine.hotZoneCenter.dx, engine.hotZoneCenter.dy),
        engine.hotZoneRadius,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }

    if (engine.mode == ArcadeMode.siege) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(engine.turretPosition.dx, engine.turretPosition.dy),
          width: 54,
          height: 54,
        ),
        Paint()..color = const Color(0xFF607D8B),
      );
      _drawHealthBar(
        canvas,
        engine.turretPosition,
        (engine.turretHealth ?? 0) / 300,
        60,
      );
    }

    for (final pickup in engine.pickups) {
      final color = switch (engine.mode) {
        ArcadeMode.gemGrab => const Color(0xFF00BCD4),
        ArcadeMode.prime => const Color(0xFFFFD54F),
        _ => const Color(0xFFFF9800),
      };
      canvas.drawCircle(
        Offset(pickup.position.dx, pickup.position.dy),
        pickup.radius,
        Paint()..color = color,
      );
    }

    for (final bullet in engine.bullets) {
      canvas.drawCircle(
        Offset(bullet.position.dx, bullet.position.dy),
        bullet.radius,
        Paint()..color = bullet.isSuper ? Colors.yellow : Colors.black87,
      );
    }

    for (final actor in engine.actors) {
      if (!actor.alive) {
        continue;
      }
      canvas.drawCircle(
        Offset(actor.position.dx, actor.position.dy),
        actor.radius,
        Paint()..color = _teamColor(actor.team),
      );
      if (actor.isPlayer) {
        canvas.drawCircle(
          Offset(actor.position.dx, actor.position.dy),
          actor.radius + 3,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      _drawHealthBar(
        canvas,
        actor.position,
        actor.health / actor.maxHealth,
        40,
      );
    }
  }

  void _drawBase(Canvas canvas, Vec2 position, Color color) {
    canvas.drawCircle(
      Offset(position.dx, position.dy),
      34,
      Paint()..color = color.withOpacity(0.45),
    );
  }

  void _drawSafe(Canvas canvas, Vec2 position) {
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(position.dx, position.dy),
        width: 28,
        height: 28,
      ),
      Paint()..color = const Color(0xFF795548),
    );
  }

  void _drawHealthBar(
    Canvas canvas,
    Vec2 position,
    double value,
    double width,
  ) {
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final topLeft = Offset(position.dx - width / 2, position.dy - 34);
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx, topLeft.dy, width, 5),
      Paint()..color = Colors.black54,
    );
    canvas.drawRect(
      Rect.fromLTWH(topLeft.dx, topLeft.dy, width * clamped, 5),
      Paint()..color = Colors.greenAccent,
    );
  }

  Color _teamColor(int team) {
    if (engine.mode == ArcadeMode.survivorSolo) {
      const colors = [
        Color(0xFF3498DB),
        Color(0xFFE74C3C),
        Color(0xFF2ECC71),
        Color(0xFF9B59B6),
        Color(0xFFE67E22),
        Color(0xFF1ABC9C),
        Color(0xFFE91E63),
        Color(0xFF607D8B),
      ];
      return colors[team % colors.length];
    }
    return team == 0 ? const Color(0xFF3498DB) : const Color(0xFFE74C3C);
  }

  @override
  bool shouldRepaint(covariant ArcadePainter oldDelegate) => true;
}
