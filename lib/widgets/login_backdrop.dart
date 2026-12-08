import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/theme.dart';
import 'app_logo.dart';

/// Background of the sign-in screen: soft organic shapes in the brand colours,
/// with "La jauge" rings drawn as a watermark inside the large navy shape.
/// Shapes are laid out on a 390-wide reference and scaled to the screen width,
/// anchored to the top (and the bottom for the faint circle).
class LoginBackdrop extends StatelessWidget {
  const LoginBackdrop({super.key});

  /// Size of the top shapes relative to the 390-wide reference drawing.
  static const topScale = 0.8;

  /// Bottom of the top shapes, from the top of the screen, for [width].
  static double shapesBottom(double width) => 350 * topScale * width / 390;

  @override
  Widget build(BuildContext context) => const RepaintBoundary(child: CustomPaint(painter: _BackdropPainter(), size: Size.infinite));
}

/// Logo and name, placed over the navy shape (top left).
class LoginBrand extends StatelessWidget {
  const LoginBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CustomPaint(size: Size.square(44), painter: LogoPainter(tile: false, markScale: 1.5)),
        const SizedBox(width: 6),
        Text('Mon Budget', style: ts(20, weight: FontWeight.w800, color: Colors.white, letterSpacing: -0.3)),
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  static const _mint = Color(0xFFD9EEEA);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 390;
    Offset p(double x, double y) => Offset(x * k, y * k);

    Path blob(List<double> pts) {
      // pts: start x,y then groups of 6 (cubic control points + end).
      final path = Path()..moveTo(pts[0] * k, pts[1] * k);
      for (var i = 2; i + 5 < pts.length; i += 6) {
        path.cubicTo(pts[i] * k, pts[i + 1] * k, pts[i + 2] * k, pts[i + 3] * k, pts[i + 4] * k, pts[i + 5] * k);
      }
      return path..close();
    }

    // Faint circle low on the right (as in the reference, very light).
    canvas.drawCircle(Offset(size.width + 20 * k, size.height - 150 * k), 150 * k, Paint()..color = AppColors.tealSoft.withValues(alpha: 0.55));
    canvas.drawCircle(
      Offset(size.width + 20 * k, size.height - 150 * k),
      185 * k,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * k
        ..color = AppColors.teal.withValues(alpha: 0.10),
    );

    // The top shapes are drawn at [topScale] of their reference size, from the
    // top-left corner, to leave white space above the title.
    canvas.save();
    canvas.scale(LoginBackdrop.topScale);

    // Light shape behind the main one.
    final light = blob([0, -10, 120, -10, 300, -10, 330, -10, 380, 40, 352, 150, 318, 215, 284, 280, 256, 322, 190, 336, 124, 350, 50, 330, 0, 312]);
    light.lineTo(0, -10 * k);
    canvas.drawPath(light, Paint()..color = _mint);

    // Main navy shape.
    final main = blob([0, -10, 100, -10, 250, -10, 268, -10, 325, 50, 320, 160, 300, 230, 270, 300, 200, 330, 120, 320, 70, 314, 30, 300, 0, 285]);
    main.lineTo(0, -10 * k);
    canvas.drawPath(main, Paint()..color = AppColors.navy);

    // Watermark inside the navy shape: rings of the gauge, open on a quarter.
    canvas.save();
    canvas.clipPath(main);
    final centre = p(250, 210);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final (r, w, a) in [(46.0, 10.0, 0.10), (84.0, 6.0, 0.07), (122.0, 3.0, 0.06), (160.0, 1.5, 0.05)]) {
      canvas.drawArc(Rect.fromCircle(center: centre, radius: r * k), -math.pi / 2, math.pi * 1.5, false, ring
        ..strokeWidth = w * k
        ..color = Colors.white.withValues(alpha: a));
    }
    canvas.drawCircle(centre + Offset(-46 * k, 0), 9 * k, Paint()..color = const Color(0xFF7FD1C7).withValues(alpha: 0.35));
    canvas.restore();

    // A few dots, like coins dropped along the edge of the light shape.
    final dot = Paint()..color = AppColors.teal.withValues(alpha: 0.18);
    for (final (x, y, r) in [(296.0, 300.0, 5.0), (318.0, 318.0, 3.0)]) {
      canvas.drawCircle(p(x, y), r * k, dot);
    }
    canvas.restore();

    // Small teal oval on the right edge, beside the light shape.
    final side = blob([392, 150, 364, 145, 342, 166, 340, 196, 338, 226, 362, 248, 392, 241]);
    canvas.drawPath(side, Paint()..color = AppColors.teal);
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) => false;
}
