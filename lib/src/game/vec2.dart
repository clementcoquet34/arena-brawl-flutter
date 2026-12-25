import 'dart:math' as math;

class Vec2 {
  const Vec2(this.dx, this.dy);

  static const zero = Vec2(0, 0);

  final double dx;
  final double dy;

  Vec2 operator +(Vec2 other) => Vec2(dx + other.dx, dy + other.dy);

  Vec2 operator -(Vec2 other) => Vec2(dx - other.dx, dy - other.dy);

  Vec2 operator *(double value) => Vec2(dx * value, dy * value);

  double get length => math.sqrt(dx * dx + dy * dy);

  Vec2 normalized() {
    final value = length;
    if (value == 0) {
      return zero;
    }
    return Vec2(dx / value, dy / value);
  }

  Vec2 clamped(double maxLength) {
    if (length <= maxLength) {
      return this;
    }
    return normalized() * maxLength;
  }

  double distanceTo(Vec2 other) => (this - other).length;
}

double clampDouble(double value, double min, double max) {
  if (value < min) {
    return min;
  }
  if (value > max) {
    return max;
  }
  return value;
}
