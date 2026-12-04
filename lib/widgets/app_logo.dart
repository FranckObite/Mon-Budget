import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/theme.dart';

/// Mon Budget logo "La jauge": a budget ring filled at 3/4, with a white dot
/// where the arc ends; the open quarter is "what is left".
///
/// Geometry is the one of the mockup (48 × 48 box: ring r 12, stroke 5,
/// dot r 4.5, tile radius 14).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48, this.tile = true});

  final double size;

  /// Draws the navy rounded tile behind the mark.
  final bool tile;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Mon Budget',
      image: true,
      child: CustomPaint(size: Size.square(size), painter: LogoPainter(tile: tile)),
    );
  }
}

class LogoPainter extends CustomPainter {
  const LogoPainter({this.tile = true, this.tileRadius = 14 / 48, this.markScale = 1});

  /// Draws the navy background (rounded by [tileRadius], a fraction of the side).
  final bool tile;
  final double tileRadius;

  /// Scales the mark inside the box (1 = mockup proportions).
  final double markScale;

  static const ring = Color(0xFF7FD1C7);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (tile) {
      canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * tileRadius)), Paint()..color = AppColors.navy);
    }
    final u = s / 48 * markScale;
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: 12 * u);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * u
      ..isAntiAlias = true;
    canvas.drawCircle(c, 12 * u, stroke..color = Colors.white.withValues(alpha: 0.2));
    canvas.drawArc(rect, -math.pi / 2, math.pi * 1.5, false, stroke
      ..color = ring
      ..strokeCap = StrokeCap.round);
    canvas.drawCircle(c + Offset(-12 * u, 0), 4.5 * u, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(LogoPainter old) => old.tile != tile || old.tileRadius != tileRadius || old.markScale != markScale;
}
