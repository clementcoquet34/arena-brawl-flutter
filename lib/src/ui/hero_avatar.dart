import 'package:flutter/material.dart' hide Hero;

import '../lobby/hero.dart';

class HeroAvatar extends StatelessWidget {
  const HeroAvatar({super.key, required this.hero, this.radius = 40});

  final Hero hero;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(radius * 2),
      painter: HeroAvatarPainter(hero: hero),
    );
  }
}

class HeroAvatarPainter extends CustomPainter {
  const HeroAvatarPainter({required this.hero});

  final Hero hero;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final number = int.tryParse(hero.id.split('_').last) ?? 1;
    final variant = number - 1;
    const skinTones = [
      Color(0xFFFFCC80),
      Color(0xFFE0AC69),
      Color(0xFF8D5524),
      Color(0xFFFFDBAC),
    ];
    const hairColors = [
      Color(0xFF9C27B0),
      Color(0xFF3E2723),
      Color(0xFF1976D2),
      Color(0xFFF57C00),
      Color(0xFF00796B),
    ];
    final skin = skinTones[variant % skinTones.length];
    final hair = hairColors[(variant ~/ 4) % hairColors.length];
    final hairStyle = (variant ~/ 20) % 5;
    final shirt = Color(hero.colorValue);

    canvas.drawCircle(
      const Offset(50, 50),
      48,
      Paint()..color = shirt.withValues(alpha: 0.18),
    );

    final pants = Paint()..color = const Color(0xFF263238);
    canvas.drawRect(const Rect.fromLTWH(35, 76, 12, 18), pants);
    canvas.drawRect(const Rect.fromLTWH(53, 76, 12, 18), pants);
    canvas.drawRect(
      const Rect.fromLTWH(32, 92, 17, 6),
      Paint()..color = const Color(0xFF111111),
    );
    canvas.drawRect(
      const Rect.fromLTWH(51, 92, 17, 6),
      Paint()..color = const Color(0xFF111111),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 52, 44, 30),
        const Radius.circular(10),
      ),
      Paint()..color = shirt,
    );

    final skinPaint = Paint()..color = skin;
    canvas.drawCircle(const Offset(25, 62), 7, skinPaint);
    canvas.drawCircle(const Offset(75, 62), 7, skinPaint);

    _drawHair(canvas, hair, hairStyle);
    canvas.drawCircle(const Offset(50, 38), 22, skinPaint);
    _drawHairFront(canvas, hair, hairStyle);

    canvas.drawCircle(const Offset(42, 38), 5, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(58, 38), 5, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(42, 38), 2.5, Paint()..color = Colors.black);
    canvas.drawCircle(const Offset(58, 38), 2.5, Paint()..color = Colors.black);
    canvas.drawLine(
      const Offset(45, 48),
      const Offset(55, 48),
      Paint()
        ..color = Colors.black54
        ..strokeWidth = 2,
    );

    if (variant % 2 == 0) {
      final scarf = Path()
        ..moveTo(32, 52)
        ..lineTo(68, 52)
        ..lineTo(50, 68)
        ..close();
      canvas.drawPath(scarf, Paint()..color = const Color(0xFFFFD54F));
    }

    _drawWeapon(canvas);
  }

  void _drawWeapon(Canvas canvas) {
    final metal = Paint()..color = const Color(0xFF607D8B);
    final wood = Paint()..color = const Color(0xFF795548);
    switch (hero.weapon) {
      case HeroWeapon.pistol:
        canvas.drawRect(const Rect.fromLTWH(76, 38, 16, 7), metal);
        canvas.drawRect(const Rect.fromLTWH(80, 45, 7, 12), wood);
        break;
      case HeroWeapon.rifle:
        canvas.drawRect(const Rect.fromLTWH(68, 32, 26, 6), metal);
        canvas.drawRect(const Rect.fromLTWH(64, 38, 10, 12), wood);
        break;
      case HeroWeapon.shotgun:
        canvas.drawRect(const Rect.fromLTWH(68, 30, 26, 5), metal);
        canvas.drawRect(const Rect.fromLTWH(68, 37, 26, 5), metal);
        canvas.drawRect(const Rect.fromLTWH(62, 42, 12, 10), wood);
        break;
      case HeroWeapon.launcher:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(66, 26, 30, 12),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFF388E3C),
        );
        break;
      case HeroWeapon.bow:
        canvas.drawArc(
          const Rect.fromLTWH(70, 20, 24, 44),
          -1.2,
          2.4,
          false,
          Paint()
            ..color = const Color(0xFF795548)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
        canvas.drawLine(
          const Offset(82, 22),
          const Offset(82, 62),
          Paint()
            ..color = Colors.black54
            ..strokeWidth = 1,
        );
        break;
    }
  }

  void _drawHair(Canvas canvas, Color color, int style) {
    final paint = Paint()..color = color;
    switch (style) {
      case 0:
        canvas.drawCircle(const Offset(50, 30), 27, paint);
        canvas.drawCircle(const Offset(24, 42), 10, paint);
        canvas.drawCircle(const Offset(76, 42), 10, paint);
        break;
      case 1:
        canvas.drawCircle(const Offset(50, 28), 25, paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(20, 28, 12, 42),
            const Radius.circular(6),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(68, 28, 12, 42),
            const Radius.circular(6),
          ),
          paint,
        );
        break;
      case 2:
        canvas.drawCircle(const Offset(50, 30), 24, paint);
        for (var index = 0; index < 5; index++) {
          final x = 30.0 + index * 10;
          canvas.drawPath(
            Path()
              ..moveTo(x - 6, 24)
              ..lineTo(x, 4)
              ..lineTo(x + 6, 24)
              ..close(),
            paint,
          );
        }
        break;
      case 3:
        canvas.drawCircle(const Offset(50, 30), 25, paint);
        canvas.drawCircle(const Offset(78, 24), 13, paint);
        break;
      case 4:
        canvas.drawCircle(const Offset(50, 30), 25, paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(24, 12, 52, 16),
            const Radius.circular(8),
          ),
          paint,
        );
        break;
    }
  }

  void _drawHairFront(Canvas canvas, Color color, int style) {
    final paint = Paint()..color = color;
    if (style == 4) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(26, 16, 48, 10),
          const Radius.circular(5),
        ),
        paint,
      );
      return;
    }
    canvas.drawCircle(const Offset(36, 22), 10, paint);
    canvas.drawCircle(const Offset(50, 17), 12, paint);
    canvas.drawCircle(const Offset(64, 22), 10, paint);
  }

  @override
  bool shouldRepaint(covariant HeroAvatarPainter oldDelegate) => true;
}
