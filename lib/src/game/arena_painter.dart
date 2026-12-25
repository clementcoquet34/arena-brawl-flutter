import 'package:flutter/material.dart';

import 'game_engine.dart';
import 'vec2.dart';

class ArenaPainter extends CustomPainter {
  const ArenaPainter({required this.engine});

  final GameEngine engine;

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
    final centerX = visibleWidth >= GameEngine.arenaWidth
        ? GameEngine.arenaWidth / 2
        : clampDouble(
            playerPosition.dx,
            visibleWidth / 2,
            GameEngine.arenaWidth - visibleWidth / 2,
          );
    final centerY = visibleHeight >= GameEngine.arenaHeight
        ? GameEngine.arenaHeight / 2
        : clampDouble(
            playerPosition.dy,
            visibleHeight / 2,
            GameEngine.arenaHeight - visibleHeight / 2,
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
      Rect.fromLTWH(0, 0, GameEngine.arenaWidth, GameEngine.arenaHeight),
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
      canvas.drawCircle(
        Offset(bush.center.dx, bush.center.dy),
        bush.radius,
        Paint()
          ..color = const Color(0xFFE09F3E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
    for (final wall in engine.walls) {
      canvas.drawRect(
        Rect.fromLTWH(wall.x, wall.y, wall.width, wall.height),
        Paint()..color = const Color(0xFF9C6644),
      );
    }

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        GameEngine.goalTop,
        14,
        GameEngine.goalBottom - GameEngine.goalTop,
      ),
      Paint()..color = const Color(0xFF3498DB),
    );
    canvas.drawRect(
      Rect.fromLTWH(
        GameEngine.arenaWidth - 14,
        GameEngine.goalTop,
        14,
        GameEngine.goalBottom - GameEngine.goalTop,
      ),
      Paint()..color = const Color(0xFFE74C3C),
    );

    final ballPaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(engine.ball.position.dx, engine.ball.position.dy),
      engine.ball.radius,
      ballPaint,
    );
    canvas.drawCircle(
      Offset(engine.ball.position.dx, engine.ball.position.dy),
      engine.ball.radius,
      Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    for (final actor in engine.actors) {
      final color = actor.team == Team.blue
          ? const Color(0xFF3498DB)
          : const Color(0xFFE74C3C);
      canvas.drawCircle(
        Offset(actor.position.dx, actor.position.dy),
        actor.radius,
        Paint()..color = color,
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
    }
  }

  @override
  bool shouldRepaint(covariant ArenaPainter oldDelegate) => true;
}
