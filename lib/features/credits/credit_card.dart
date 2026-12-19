import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/studio_mark.dart';
import 'package:stickr/core/widgets/collect_fx.dart';

/// Design size of the credit card; scale it with a [FittedBox].
const creditCardSize = Size(240, 336);

class _GoldFrame extends StatelessWidget {
  const _GoldFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: creditCardSize,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: creditGold,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 22, offset: Offset(0, 12)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: MediaQuery.withNoTextScaling(child: child),
        ),
      ),
    ),
  );
}

class CreditCardFront extends StatelessWidget {
  const CreditCardFront({
    super.key,
    this.ribbon = 1,
    this.sheen = Offset.zero,
    this.shine = 0,
  });

  /// Pop-in scale of the rarity ribbon.
  final double ribbon;

  /// Card tilt in -1..1, shifts the holographic layer.
  final Offset sheen;

  /// Progress of the specular sweep; hidden at 0 and 1.
  final double shine;

  @override
  Widget build(BuildContext context) {
    return _GoldFrame(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -.35),
                radius: 1.1,
                colors: [Color(0xFF1E5A40), AppColors.surface, AppColors.brandBackground],
                stops: [0, .55, 1],
              ),
            ),
          ),
          const CustomPaint(
            painter: RaysPainter(center: Alignment(0, -.28), rays: 16, alpha: .10),
          ),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GoldText('#01', size: 15, spacing: 1),
                ),
              ),
              const SizedBox(height: 4),
              const SizedBox(width: 136, height: 136, child: _Crest()),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: FittedBox(
                  child: Text(
                    'VEDAD KESKIN',
                    semanticsLabel: 'Vedad Keskin',
                    style: GoogleFonts.orbitron(
                      color: AppColors.brandCream,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: FittedBox(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.code_rounded, color: AppColors.brandOrange, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        context.tr('Lead Developer').toUpperCase(),
                        style: GoogleFonts.orbitron(
                          color: AppColors.brandOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Text(
                  '★★★★★',
                  style: TextStyle(
                    color: AppColors.goalGold,
                    fontSize: 12,
                    letterSpacing: 3,
                    shadows: [Shadow(color: AppColors.goalGoldGlow, blurRadius: 8)],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 30,
                color: const Color(0x55000000),
                alignment: Alignment.center,
                child: const StudioMark(height: 12),
              ),
            ],
          ),
          if (ribbon > 0)
            Positioned(
              top: 20,
              right: -38,
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Transform.scale(
                  scale: ribbon,
                  child: Container(
                    width: 150,
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.brandOrange, AppColors.fireSecondary, AppColors.brandOrange],
                      ),
                      boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 6)],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      context.tr('LEGENDARY'),
                      style: GoogleFonts.orbitron(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                backgroundBlendMode: BlendMode.screen,
                gradient: LinearGradient(
                  begin: Alignment(-1.6 + sheen.dx, -1 + sheen.dy),
                  end: Alignment(1.6 + sheen.dx, 1 + sheen.dy),
                  colors: const [
                    Color(0x00000000),
                    Color(0x22FF4FD8),
                    Color(0x2236E0FF),
                    Color(0x22FFE66B),
                    Color(0x00000000),
                  ],
                  stops: const [.2, .4, .5, .6, .8],
                ),
              ),
            ),
          ),
          if (shine > 0 && shine < 1)
            IgnorePointer(
              child: FractionalTranslation(
                translation: Offset(shine * 2.4 - 1.2, 0),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1, -.3),
                      end: Alignment(1, .3),
                      colors: [Color(0x00FFFFFF), Color(0x66FFF6D8), Color(0x00FFFFFF)],
                      stops: [.4, .5, .6],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Crest extends StatelessWidget {
  const _Crest();

  @override
  Widget build(BuildContext context) => const CustomPaint(
    painter: _CrestPainter(),
    child: Center(
      child: ExcludeSemantics(child: GoldText('VK', size: 46, spacing: 0, weight: FontWeight.w900)),
    ),
  );
}

class _CrestPainter extends CustomPainter {
  const _CrestPainter();

  Path _hexagon(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 6 + i * math.pi / 3;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    final bounds = Offset.zero & size;
    final gold = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: creditGold,
    ).createShader(bounds);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.goalGoldGlow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    final outer = _hexagon(center, radius);
    canvas.drawPath(
      outer,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF24704E), AppColors.pitchDarker],
        ).createShader(bounds),
    );
    canvas.drawPath(
      outer,
      Paint()
        ..shader = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawPath(
      _hexagon(center, radius - 9),
      Paint()
        ..shader = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_CrestPainter oldDelegate) => false;
}

class CreditCardBack extends StatelessWidget {
  const CreditCardBack({super.key});

  @override
  Widget build(BuildContext context) => _GoldFrame(
    child: Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.surfaceLight, AppColors.brandBackground],
            ),
          ),
        ),
        const CustomPaint(painter: DiamondPatternPainter(Color(0x1AFEE0A8))),
        Center(
          child: Container(
            width: 120,
            height: 120,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: creditGold),
              boxShadow: [BoxShadow(color: AppColors.goalGoldGlow, blurRadius: 24)],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/logo.png',
                fit: BoxFit.cover,
                cacheWidth: 256,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        const Align(
          alignment: Alignment(0, .8),
          child: GoldText('STICKR', size: 16, spacing: 6),
        ),
      ],
    ),
  );
}
