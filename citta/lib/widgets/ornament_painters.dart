import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../theme/theme_ornament.dart';

// The drawings of the decorated themes (issue #197). Every shape was made
// from scratch for this app as simple geometry, from the general look of
// Hoysala temple platforms, rangoli floor art and Ilkal saris. None of it is
// traced or copied from existing artwork, so there is no asset to license.

/// The point at [radius] and [degrees] (0 is up, clockwise) around [center].
Offset _polar(Offset center, double radius, double degrees) {
  final angle = (degrees - 90) * math.pi / 180;
  return center + Offset(radius * math.cos(angle), radius * math.sin(angle));
}

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeJoin = StrokeJoin.round;

Paint _fill(Color color) => Paint()..color = color;

/// A ring of [count] outlined petals between two radii.
void _drawPetals(
  Canvas canvas,
  Offset center, {
  required double inner,
  required double outer,
  required int count,
  required double spread,
  required Paint paint,
}) {
  final path = Path();
  final step = 360 / count;
  final middle = (inner + outer) / 2 * 1.02;
  for (var i = 0; i < count; i++) {
    final angle = i * step;
    final start = _polar(center, inner, angle);
    final tip = _polar(center, outer, angle);
    final left = _polar(center, middle, angle - step * spread);
    final right = _polar(center, middle, angle + step * spread);
    path
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(left.dx, left.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(right.dx, right.dy, start.dx, start.dy)
      ..close();
  }
  canvas.drawPath(path, paint);
}

/// The decoration around a circle: stars, petals or temple towers. It fills
/// the band between [innerRadius] and the edge of the canvas, and uses fewer
/// or smaller shapes when that band is narrow.
class OrnamentRingPainter extends CustomPainter {
  final OrnamentStyle style;
  final Color color;

  /// What the ring goes around. Nothing is drawn inside this radius.
  final double innerRadius;

  /// Dots between Rangoli's petals, as around the Begin button.
  final bool dots;

  const OrnamentRingPainter({
    required this.style,
    required this.color,
    required this.innerRadius,
    this.dots = false,
  });

  /// How far in a star's inner corners are, relative to its points. This is
  /// the outline of four squares, each turned 22.5 degrees further.
  static const _starInset = 0.8504;

  /// The narrowest band each style can draw around [innerRadius].
  static double minBand(OrnamentStyle style, double innerRadius) =>
      switch (style) {
        OrnamentStyle.hoysala =>
          (innerRadius + 1.5) / _starInset + 1 - innerRadius,
        OrnamentStyle.rangoli || OrnamentStyle.ilkal => 16,
      };

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    if (radius - innerRadius < minBand(style, innerRadius)) return;
    final center = size.center(Offset.zero);
    switch (style) {
      case OrnamentStyle.hoysala:
        _paintStars(canvas, center, radius - 1);
      case OrnamentStyle.rangoli:
        _paintPetals(canvas, center, radius - 1);
      case OrnamentStyle.ilkal:
        _paintTowers(canvas, center, radius - 1);
    }
  }

  void _paintStars(Canvas canvas, Offset center, double outer) {
    final smallest = (innerRadius + 1.5) / _starInset;
    final range = outer - smallest;
    final count = math.min(3, 1 + range ~/ 4.5);
    final gap = count > 1 ? math.min(9.0, range / (count - 1)) : 0.0;
    for (var i = 0; i < count; i++) {
      drawStar(canvas, center, outer - i * gap, color, i == 0 ? 1.8 : 1.2);
    }
  }

  static void drawStar(Canvas canvas, Offset center, double radius,
      Color color, double width) {
    final points = [
      for (var i = 0; i < 16; i++) ...[
        _polar(center, radius, i * 22.5),
        _polar(center, radius * _starInset, i * 22.5 + 11.25),
      ],
    ];
    canvas.drawPath(Path()..addPolygon(points, true), _stroke(color, width));
  }

  void _paintPetals(Canvas canvas, Offset center, double outer) {
    final band = outer - innerRadius;
    _drawPetals(
      canvas,
      center,
      inner: innerRadius + math.min(8, band * 0.18),
      outer: outer,
      count: 16,
      spread: 0.42,
      paint: _stroke(color, 1.5),
    );
    if (!dots) return;
    for (var i = 0; i < 16; i++) {
      canvas.drawCircle(
          _polar(center, outer - 1, i * 22.5 + 11.25), 2, _fill(color));
    }
  }

  void _paintTowers(Canvas canvas, Offset center, double outer) {
    final height = math.min(16.0, (outer - innerRadius) * 0.64);
    final base = outer - height;
    final gap = math.min(6.0, (base - innerRadius) / 3);
    canvas.drawCircle(center, base - gap, _stroke(color, 2));
    drawTowers(canvas, center, base, height, color);
  }

  /// Stepped temple towers standing on a circle, pointing outwards.
  static void drawTowers(Canvas canvas, Offset center, double base,
      double height, Color color) {
    final unit = height / 16;
    final tower = Path()
      ..moveTo(-7 * unit, 0)
      ..relativeLineTo(0, -4 * unit)
      ..relativeLineTo(3 * unit, 0)
      ..relativeLineTo(0, -4 * unit)
      ..relativeLineTo(2.4 * unit, 0)
      ..relativeLineTo(0, -4 * unit)
      ..relativeLineTo(3.2 * unit, 0)
      ..relativeLineTo(0, 4 * unit)
      ..relativeLineTo(2.4 * unit, 0)
      ..relativeLineTo(0, 4 * unit)
      ..relativeLineTo(3 * unit, 0)
      ..relativeLineTo(0, 4 * unit)
      ..close();
    final count = (2 * math.pi * base / (19.5 * unit)).round();
    final paint = _fill(color);
    for (var i = 0; i < count; i++) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(i * 2 * math.pi / count)
        ..translate(0, -base)
        ..drawPath(tower, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(OrnamentRingPainter old) =>
      style != old.style ||
      color != old.color ||
      innerRadius != old.innerRadius ||
      dots != old.dots;
}

/// The large drawing on the opening screen. Hoysala's stars and Ilkal's
/// towers go around the title; Rangoli's is a full pattern of its own.
class OpeningOrnamentPainter extends CustomPainter {
  final OrnamentStyle style;
  final Color color;

  /// The radius the title needs in the middle. 0 for Rangoli.
  final double clearRadius;

  const OpeningOrnamentPainter({
    required this.style,
    required this.color,
    required this.clearRadius,
  });

  /// The smallest diameter worth drawing around [clearRadius].
  static double minDiameter(OrnamentStyle style, double clearRadius) =>
      switch (style) {
        OrnamentStyle.hoysala => 2 *
            (clearRadius +
                OrnamentRingPainter.minBand(style, clearRadius)),
        OrnamentStyle.rangoli => 64,
        OrnamentStyle.ilkal => 2 * (clearRadius + 17),
      };

  @override
  void paint(Canvas canvas, Size size) {
    final diameter = size.shortestSide;
    if (diameter < minDiameter(style, clearRadius)) return;
    final center = size.center(Offset.zero);
    switch (style) {
      case OrnamentStyle.hoysala:
        final smallest =
            (clearRadius + 1.5) / OrnamentRingPainter._starInset;
        final outer = diameter / 2 - 1;
        final count = math.min(4, 1 + (outer - smallest) ~/ 9);
        for (var i = 0; i < count; i++) {
          OrnamentRingPainter.drawStar(
              canvas, center, outer - i * 9, color, i == 0 ? 1.8 : 1.2);
        }
      case OrnamentStyle.rangoli:
        _paintRangoli(canvas, center, diameter / 2);
      case OrnamentStyle.ilkal:
        final radius = diameter / 2 - 1;
        final height = math.min(16.0, (radius - clearRadius) / 2);
        final base = radius - height;
        canvas.drawCircle(center, base - 4, _stroke(color, 2));
        if (base - 10 > clearRadius) {
          canvas.drawCircle(center, base - 10, _stroke(color, 1));
        }
        OrnamentRingPainter.drawTowers(canvas, center, base, height, color);
    }
  }

  void _paintRangoli(Canvas canvas, Offset center, double radius) {
    final scale = radius / 125;
    final line = math.max(1.0, 1.8 * scale);
    _drawPetals(canvas, center,
        inner: 16 * scale,
        outer: radius * 0.56,
        count: 8,
        spread: 0.5,
        paint: _stroke(color, line));
    _drawPetals(canvas, center,
        inner: radius * 0.6,
        outer: radius * 0.93,
        count: 16,
        spread: 0.42,
        paint: _stroke(color, math.max(1, 1.5 * scale)));
    final dot = _fill(color);
    canvas
      ..drawCircle(center, 9 * scale, _stroke(color, line))
      ..drawCircle(center, 2.6 * scale, dot);
    for (var i = 0; i < 16; i++) {
      canvas.drawCircle(
          _polar(center, radius * 0.97, i * 22.5 + 11.25), 2.4 * scale, dot);
    }
    for (var i = 0; i < 8; i++) {
      canvas.drawCircle(
          _polar(center, radius * 0.36, i * 45), 2.2 * scale, dot);
    }
  }

  @override
  bool shouldRepaint(OpeningOrnamentPainter old) =>
      style != old.style ||
      color != old.color ||
      clearRadius != old.clearRadius;
}

/// Hoysala's carved band: diamonds with a four-petaled flower in each,
/// between two lines. Scales with its height.
class FriezePainter extends CustomPainter {
  static const height = 36.0;

  final Color color;

  const FriezePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = size.height / height;
    canvas
      ..save()
      ..scale(scale);
    final width = size.width / scale;
    final rails = _stroke(color, 2);
    canvas
      ..drawLine(const Offset(0, 1.5), Offset(width, 1.5), rails)
      ..drawLine(const Offset(0, 34.5), Offset(width, 34.5), rails);

    final count = math.max(1, (width / 30).round());
    final step = width / count;
    final diamonds = Path();
    final flowers = Path();
    for (var i = 0; i < count; i++) {
      final x = step * (i + 0.5);
      diamonds.addPolygon([
        Offset(x - step / 2, 18),
        Offset(x, 6),
        Offset(x + step / 2, 18),
        Offset(x, 30),
      ], true);
      for (final (tip, bend, side) in const [
        (Offset(0, -7), Offset(0, -3.5), Offset(3.5, 0)),
        (Offset(0, 7), Offset(0, 3.5), Offset(3.5, 0)),
        (Offset(-8, 0), Offset(-4, 0), Offset(0, 3.5)),
        (Offset(8, 0), Offset(4, 0), Offset(0, 3.5)),
      ]) {
        final middle = Offset(x, 18);
        final start = middle + tip;
        final a = middle + bend + side;
        final b = middle + bend - side;
        flowers
          ..moveTo(start.dx, start.dy)
          ..quadraticBezierTo(a.dx, a.dy, middle.dx, middle.dy)
          ..quadraticBezierTo(b.dx, b.dy, start.dx, start.dy)
          ..close();
      }
    }
    canvas
      ..drawPath(diamonds, _stroke(color, 1.3))
      ..drawPath(flowers, _fill(color))
      ..restore();
  }

  @override
  bool shouldRepaint(FriezePainter old) => color != old.color;
}

/// Rangoli's row of evenly spaced dots.
class DotRowPainter extends CustomPainter {
  final Color color;

  const DotRowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 16.0;
    final count = size.width ~/ gap;
    final start = (size.width - (count - 1) * gap) / 2;
    final dot = _fill(color);
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(Offset(start + i * gap, size.height / 2), 1.7, dot);
    }
  }

  @override
  bool shouldRepaint(DotRowPainter old) => color != old.color;
}

/// Ilkal's sari border: two stripes and a column of stepped towers pointing
/// into the screen, which is to the left in right-to-left languages.
class EdgeBorderPainter extends CustomPainter {
  final Color color;
  final TextDirection direction;

  const EdgeBorderPainter({required this.color, required this.direction});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final scale = size.width / 32;
    canvas.scale(scale);
    final height = size.height / scale;
    final fill = _fill(color);
    canvas
      ..drawRect(Rect.fromLTWH(0, 0, 10, height), fill)
      ..drawRect(Rect.fromLTWH(12.5, 0, 3, height), fill);
    final count = math.max(1, (height / 28).round());
    final step = height / count;
    final unit = step / 7;
    final towers = Path();
    for (var i = 0; i < count; i++) {
      towers
        ..moveTo(15, i * step)
        ..relativeLineTo(3, 0);
      for (var j = 0; j < 3; j++) {
        towers
          ..relativeLineTo(0, unit)
          ..relativeLineTo(4, 0);
      }
      for (var j = 0; j < 3; j++) {
        towers
          ..relativeLineTo(0, unit)
          ..relativeLineTo(-4, 0);
      }
      towers
        ..relativeLineTo(0, unit)
        ..relativeLineTo(-3, 0)
        ..close();
    }
    canvas
      ..drawPath(towers, fill)
      ..restore();
  }

  @override
  bool shouldRepaint(EdgeBorderPainter old) =>
      color != old.color || direction != old.direction;
}

/// Rangoli's timer: a ring of dots that fills in as [progress] goes from 0
/// to 1. With a null [progress] (the stopwatch) every dot looks the same.
class DotTimerPainter extends CustomPainter {
  static const _count = 48;

  final double? progress;
  final Color color;
  final Color trackColor;

  const DotTimerPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final done = progress;
    for (var i = 0; i < _count; i++) {
      final at = _polar(center, radius, i * 360 / _count);
      if (done == null) {
        canvas.drawCircle(at, 3, _fill(color));
      } else if (i < _count * done) {
        canvas.drawCircle(at, 4, _fill(color));
      } else {
        canvas.drawCircle(at, 2, _fill(trackColor));
      }
    }
  }

  @override
  bool shouldRepaint(DotTimerPainter old) =>
      progress != old.progress ||
      color != old.color ||
      trackColor != old.trackColor;
}
