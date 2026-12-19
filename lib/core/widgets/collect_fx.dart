import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';

const creditGold = [
  Color(0xFFFFF1C4),
  AppColors.goalGold,
  AppColors.goalGoldDim,
  Color(0xFFFFE08A),
];

class GoldText extends StatelessWidget {
  const GoldText(
    this.text, {
    super.key,
    required this.size,
    this.spacing = 2,
    this.weight = FontWeight.w800,
    this.semanticsLabel,
  });

  final String text;
  final double size;
  final double spacing;
  final FontWeight weight;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: (bounds) => const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: creditGold,
    ).createShader(bounds),
    child: Text(
      text,
      semanticsLabel: semanticsLabel,
      maxLines: 1,
      style: GoogleFonts.orbitron(
        color: Colors.white,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
      ),
    ),
  );
}

// Particles are seeded and placed purely from progress, so every frame is
// reproducible and nothing needs per-frame state.

const _sparkColors = [
  AppColors.goalGold,
  AppColors.brandCream,
  AppColors.brandOrange,
  Colors.white,
];

const _confettiColors = [
  AppColors.goalGold,
  AppColors.brandOrange,
  AppColors.brandCream,
  AppColors.pitchGreenGlow,
  Colors.white,
];

const _tau = 2 * math.pi;

Path _star(Offset center, double radius, double rotation) {
  final path = Path();
  for (var i = 0; i < 8; i++) {
    final r = i.isEven ? radius : radius * .32;
    final angle = rotation + i * math.pi / 4;
    final point = center + Offset(math.cos(angle), math.sin(angle)) * r;
    i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

void _drawRays(
  Canvas canvas,
  Offset center,
  double length,
  int count,
  double rotation,
  double alpha,
) {
  if (alpha <= 0) return;
  final paint = Paint()
    ..shader = RadialGradient(
      colors: [
        AppColors.brandCream.withValues(alpha: alpha),
        AppColors.goalGold.withValues(alpha: alpha * .4),
        AppColors.goalGold.withValues(alpha: 0),
      ],
      stops: const [0, .45, 1],
    ).createShader(Rect.fromCircle(center: center, radius: length));
  final half = math.pi / count * .45;
  for (var i = 0; i < count; i++) {
    final angle = rotation + i * _tau / count;
    canvas.drawPath(
      Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(angle - half) * length,
          center.dy + math.sin(angle - half) * length,
        )
        ..lineTo(
          center.dx + math.cos(angle + half) * length,
          center.dy + math.sin(angle + half) * length,
        )
        ..close(),
      paint,
    );
  }
}

/// Rotating god rays filling the canvas.
class RaysPainter extends CustomPainter {
  const RaysPainter({
    this.center = Alignment.center,
    this.rays = 12,
    this.alpha = .3,
    this.rotation = 0,
  });

  final Alignment center;
  final int rays;
  final double alpha;
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) => _drawRays(
    canvas,
    center.withinRect(Offset.zero & size),
    size.longestSide * .75,
    rays,
    rotation,
    alpha,
  );

  @override
  bool shouldRepaint(RaysPainter oldDelegate) =>
      alpha != oldDelegate.alpha || rotation != oldDelegate.rotation;
}

class DiamondPatternPainter extends CustomPainter {
  const DiamondPatternPainter(this.color, {this.spacing = 16});

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final r = spacing * .18;
    for (var y = 0.0, row = 0; y < size.height + spacing; y += spacing / 2, row++) {
      for (var x = row.isEven ? 0.0 : spacing / 2; x < size.width + spacing; x += spacing) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y - r)
            ..lineTo(x + r, y)
            ..lineTo(x, y + r)
            ..lineTo(x - r, y)
            ..close(),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(DiamondPatternPainter oldDelegate) =>
      color != oldDelegate.color;
}

/// Stadium spotlight cone with bobbing, twinkling gold dust.
class AmbientPainter extends CustomPainter {
  const AmbientPainter(this.phase);

  /// Repeating 0..1; all motion uses whole cycles so the loop is seamless.
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final cone = Path()
      ..moveTo(size.width * .40, 0)
      ..lineTo(size.width * .60, 0)
      ..lineTo(size.width * 1.1, size.height * .95)
      ..lineTo(size.width * -.1, size.height * .95)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x22FEE0A8), Color(0x00FEE0A8)],
        ).createShader(Offset.zero & size),
    );

    final random = math.Random(7);
    final dust = Paint();
    for (var i = 0; i < 30; i++) {
      final x = random.nextDouble();
      final y = random.nextDouble();
      final offset = random.nextDouble() * _tau;
      final twinkle = .5 + .5 * math.sin(phase * _tau * (1 + i % 3) + offset);
      dust.color = AppColors.goalGold.withValues(alpha: .06 + .22 * twinkle);
      canvas.drawCircle(
        Offset(
          size.width * (x + .015 * math.sin(phase * _tau + offset)),
          size.height * (y + .02 * math.cos(phase * _tau + offset)),
        ),
        .8 + random.nextDouble() * 1.6,
        dust,
      );
    }
  }

  @override
  bool shouldRepaint(AmbientPainter oldDelegate) => phase != oldDelegate.phase;
}

/// Flash, rays and a spark spray when the pack bursts open.
class BurstPainter extends CustomPainter {
  const BurstPainter({required this.t, required this.center});

  final double t;
  final Offset center;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = 1 - t;
    final radius = 40 + size.shortestSide * .7 * Curves.easeOut.transform(t);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: .9 * fade * fade),
            AppColors.goalGold.withValues(alpha: .35 * fade),
            AppColors.goalGold.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    _drawRays(canvas, center, 80 + size.longestSide * .6 * t, 14, t * .9, .5 * fade);

    final random = math.Random(3);
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 36; i++) {
      final angle = -math.pi + random.nextDouble() * math.pi * 1.2 - .1;
      final speed = 140 + random.nextDouble() * 260;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final position = center + direction * speed * t + Offset(0, 320 * t * t);
      final velocity = direction * speed + Offset(0, 640 * t);
      paint
        ..color = _sparkColors[i % _sparkColors.length].withValues(alpha: fade)
        ..strokeWidth = (1.2 + random.nextDouble() * 2.4) * fade + .4;
      canvas.drawLine(position, position - velocity * .025, paint);
    }
  }

  @override
  bool shouldRepaint(BurstPainter oldDelegate) =>
      t != oldDelegate.t || center != oldDelegate.center;
}

class ConfettiPainter extends CustomPainter {
  const ConfettiPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(11);
    final fade = t > .75 ? (1 - t) / .25 : 1.0;
    final paint = Paint();
    for (var i = 0; i < 56; i++) {
      final x0 = random.nextDouble() * size.width;
      final speed = .55 + random.nextDouble() * .6;
      final spin = (random.nextDouble() - .5) * 18;
      final sway = random.nextDouble() * _tau;
      final y = -30 + t * (size.height + 60) * speed - random.nextDouble() * 80;
      final x = x0 + math.sin(t * 7 + sway) * 22;
      paint.color = _confettiColors[i % _confettiColors.length].withValues(alpha: fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(spin * t)
        ..scale(math.cos(t * 9 + sway), 1)
        ..drawRect(const Rect.fromLTWH(-3, -5, 6, 10), paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => t != oldDelegate.t;
}

/// Shockwave ring and star burst around a freshly stuck card.
class ImpactPainter extends CustomPainter {
  const ImpactPainter({required this.t, required this.rect});

  final double t;
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = 1 - t;
    final grow = Curves.easeOutCubic.transform(t);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(4 + 52 * grow), const Radius.circular(18)),
      Paint()
        ..color = AppColors.goalGold.withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1 + 5 * fade,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(2 + 22 * grow), const Radius.circular(14)),
      Paint()
        ..color = AppColors.brandCream.withValues(alpha: .6 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final random = math.Random(5);
    final reach = rect.shortestSide * .55;
    final star = Paint();
    for (var i = 0; i < 14; i++) {
      final angle = i * _tau / 14 + random.nextDouble() * .3;
      final distance = reach + (50 + random.nextDouble() * 60) * grow;
      final center = rect.center +
          Offset(math.cos(angle) * distance * rect.width / rect.shortestSide,
              math.sin(angle) * distance * rect.height / rect.shortestSide * .8);
      star.color = _sparkColors[i % _sparkColors.length].withValues(alpha: fade);
      canvas.drawPath(_star(center, 3 + 8 * fade, t * 3 + i), star);
    }
  }

  @override
  bool shouldRepaint(ImpactPainter oldDelegate) =>
      t != oldDelegate.t || rect != oldDelegate.rect;
}

/// Continuous sparks spitting from the tear point while ripping.
class SparkPainter extends CustomPainter {
  const SparkPainter({required this.point, required this.phase});

  final Offset point;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      point,
      10,
      Paint()
        ..color = AppColors.brandOrange.withValues(alpha: .7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    final random = math.Random(9);
    final paint = Paint();
    for (var i = 0; i < 16; i++) {
      final age = (phase * 5 + i / 16) % 1;
      final angle = -math.pi * (.15 + random.nextDouble() * .7);
      final speed = 30 + random.nextDouble() * 40;
      final position = point +
          Offset(math.cos(angle), math.sin(angle)) * speed * age +
          Offset(0, 40 * age * age);
      paint.color = _sparkColors[i % _sparkColors.length].withValues(alpha: 1 - age);
      canvas.drawCircle(position, .6 + 2 * (1 - age), paint);
    }
  }

  @override
  bool shouldRepaint(SparkPainter oldDelegate) =>
      phase != oldDelegate.phase || point != oldDelegate.point;
}
