import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/vec2.dart';

class Joystick extends StatefulWidget {
  const Joystick({
    super.key,
    required this.onChanged,
    this.color = Colors.blue,
    this.label,
    this.icon = Icons.sports_esports,
  });

  final ValueChanged<Vec2> onChanged;
  final Color color;
  final String? label;
  final IconData icon;

  @override
  State<Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<Joystick> {
  static const double size = 100;
  static const double radius = 36;
  Offset _offset = Offset.zero;

  void _update(Offset localPosition) {
    final center = const Offset(size / 2, size / 2);
    final difference = localPosition - center;
    final differenceLength = math.sqrt(
      difference.dx * difference.dx + difference.dy * difference.dy,
    );
    final clamped = differenceLength > radius
        ? difference / differenceLength * radius
        : difference;
    setState(() => _offset = clamped);
    widget.onChanged(Vec2(clamped.dx / radius, clamped.dy / radius));
  }

  void _reset() {
    setState(() => _offset = Offset.zero);
    widget.onChanged(Vec2.zero);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: TextStyle(color: widget.color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
        ],
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) => _update(details.localPosition),
          onPanUpdate: (details) => _update(details.localPosition),
          onPanEnd: (_) => _reset(),
          onPanCancel: _reset,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.25),
              shape: BoxShape.circle,
              border: Border.all(color: widget.color, width: 2),
            ),
            child: Center(
              child: Transform.translate(
                offset: _offset,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: widget.color.withValues(alpha: 0.8),
                  child: Icon(widget.icon, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
