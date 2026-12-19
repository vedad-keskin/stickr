import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/features/credits/credit_card.dart';
import 'package:stickr/core/widgets/collect_fx.dart';

const albumAspect = 1.38;

const _albumRadius = BorderRadius.horizontal(
  left: Radius.circular(6),
  right: Radius.circular(16),
);

/// Where the sticker slot sits on an album page of [size].
Rect albumSlot(Size size) {
  final width = size.width * .6;
  return Rect.fromLTWH(
    (size.width - width) / 2,
    size.height * .16,
    width,
    width / creditCardSize.aspectRatio,
  );
}

class CreditAlbumCover extends StatelessWidget {
  const CreditAlbumCover({super.key, required this.shimmer});

  /// Repeating 0..1 sweep of the foil highlight.
  final double shimmer;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      return DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _albumRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF237049), AppColors.brandGreen, Color(0xFF082416)],
          ),
          boxShadow: [
            BoxShadow(color: Color(0x99000000), blurRadius: 30, offset: Offset(0, 18)),
          ],
        ),
        child: ClipRRect(
          borderRadius: _albumRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: _CoverPainter()),
              Padding(
                padding: EdgeInsets.fromLTRB(width * .14, 0, width * .08, 0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: width * .36,
                        height: width * .36,
                        padding: EdgeInsets.all(width * .014),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: creditGold),
                          boxShadow: [
                            BoxShadow(color: AppColors.goalGoldGlow, blurRadius: 26),
                          ],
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
                      SizedBox(height: width * .08),
                      GoldText(
                        context.tr('CREDITS'),
                        size: width * .085,
                        spacing: width * .02,
                      ),
                      SizedBox(height: width * .025),
                      Text(
                        'STICKR',
                        style: GoogleFonts.orbitron(
                          color: AppColors.brandCream.withValues(alpha: .55),
                          fontSize: width * .04,
                          letterSpacing: width * .025,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IgnorePointer(
                child: FractionalTranslation(
                  translation: Offset(shimmer * 3 - 1.5, 0),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-1, -.4),
                        end: Alignment(1, .4),
                        colors: [Color(0x00FEE0A8), Color(0x38FEE0A8), Color(0x00FEE0A8)],
                        stops: [.4, .5, .6],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final spine = Rect.fromLTWH(0, 0, w * .075, h);
    canvas.drawRect(
      spine,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF041810), Color(0xFF0E3A25), Color(0xFF051A11)],
          stops: [0, .6, 1],
        ).createShader(spine),
    );
    canvas.drawLine(
      Offset(spine.right, 0),
      Offset(spine.right, h),
      Paint()
        ..color = const Color(0x55FEE0A8)
        ..strokeWidth = 1,
    );

    final stitch = Paint()
      ..color = const Color(0x55FEE0A8)
      ..strokeWidth = 1.2;
    final inset = w * .035;
    for (var x = spine.right + inset; x < w - inset; x += 9) {
      canvas
        ..drawLine(Offset(x, inset), Offset(x + 4.5, inset), stitch)
        ..drawLine(Offset(x, h - inset), Offset(x + 4.5, h - inset), stitch);
    }
    for (var y = inset; y < h - inset; y += 9) {
      canvas.drawLine(Offset(w - inset, y), Offset(w - inset, y + 4.5), stitch);
    }

    final gold = Paint()
      ..shader = const LinearGradient(colors: creditGold).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke;
    final frame = Rect.fromLTRB(spine.right + w * .06, h * .05, w - w * .07, h * .95);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(frame, const Radius.circular(6)),
        gold..strokeWidth = 1.6,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(frame.deflate(5), const Radius.circular(4)),
        gold..strokeWidth = .7,
      );
    final ornament = Paint()
      ..shader = const LinearGradient(colors: creditGold).createShader(Offset.zero & size);
    for (final corner in [frame.topLeft, frame.topRight, frame.bottomLeft, frame.bottomRight]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy - 7)
          ..lineTo(corner.dx + 7, corner.dy)
          ..lineTo(corner.dx, corner.dy + 7)
          ..lineTo(corner.dx - 7, corner.dy)
          ..close(),
        ornament,
      );
    }
  }

  @override
  bool shouldRepaint(_CoverPainter oldDelegate) => false;
}

/// Inside of the front cover, seen once it swings past 90 degrees.
class CreditAlbumEndpaper extends StatelessWidget {
  const CreditAlbumEndpaper({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: _albumRadius,
      color: AppColors.surface,
      border: Border.all(color: AppColors.goalGold.withValues(alpha: .35)),
    ),
    child: const ClipRRect(
      borderRadius: _albumRadius,
      child: CustomPaint(
        painter: DiamondPatternPainter(Color(0x14FEE0A8)),
        size: Size.infinite,
      ),
    ),
  );
}

class CreditAlbumPage extends StatelessWidget {
  const CreditAlbumPage({
    super.key,
    required this.pulse,
    required this.filled,
    this.version,
  });

  /// Repeating 0..1 used for the empty slot's breathing border.
  final double pulse;

  /// 0..1 gold glow once the card is stuck in.
  final double filled;

  final String? version;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final slot = albumSlot(size);
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _albumRadius,
          gradient: const RadialGradient(
            center: Alignment(0, -.3),
            radius: 1.1,
            colors: [Color(0xFF173757), AppColors.surface, AppColors.pitchDarker],
            stops: [0, .5, 1],
          ),
          border: Border.all(color: AppColors.brandCream.withValues(alpha: .12)),
          boxShadow: const [
            BoxShadow(color: Color(0x99000000), blurRadius: 30, offset: Offset(0, 18)),
          ],
        ),
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _PagePainter())),
            Positioned(
              top: size.height * .045,
              left: size.width * .12,
              right: size.width * .12,
              height: size.height * .07,
              child: FittedBox(
                child: GoldText(context.tr('CREDITS'), size: 18, spacing: 5),
              ),
            ),
            Positioned.fromRect(
              rect: slot,
              child: filled > 0
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goalGold.withValues(alpha: .45 * filled),
                            blurRadius: 28,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                    )
                  : _EmptySlot(pulse: pulse),
            ),
            Positioned(
              bottom: size.height * .035,
              left: 0,
              right: 0,
              height: size.height * .05,
              child: FittedBox(
                child: Text(
                  version?.isNotEmpty == true ? 'v$version' : ' ',
                  style: GoogleFonts.orbitron(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({required this.pulse});

  final double pulse;

  @override
  Widget build(BuildContext context) {
    final glow = .5 + .5 * math.sin(pulse * 2 * math.pi);
    return CustomPaint(
      painter: _DashedSlotPainter(alpha: .25 + .35 * glow),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              '#01',
              style: GoogleFonts.orbitron(
                color: AppColors.brandCream.withValues(alpha: .2 + .2 * glow),
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedSlotPainter extends CustomPainter {
  const _DashedSlotPainter({required this.alpha});

  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)));
    final paint = Paint()
      ..color = AppColors.brandCream.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      Paint()..color = const Color(0x22000000),
    );
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSlotPainter oldDelegate) => alpha != oldDelegate.alpha;
}

/// Faint pitch markings, spine shadow and stacked page edges.
class _PagePainter extends CustomPainter {
  const _PagePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final line = Paint()
      ..color = const Color(0x0FFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = size.center(Offset.zero);
    canvas
      ..drawLine(Offset(0, center.dy), Offset(size.width, center.dy), line)
      ..drawCircle(center, size.width * .26, line)
      ..drawRect(
        Rect.fromCenter(
          center: Offset(center.dx, size.height),
          width: size.width * .55,
          height: size.height * .26,
        ),
        line,
      )
      ..drawRect(
        Rect.fromCenter(
          center: Offset(center.dx, 0),
          width: size.width * .55,
          height: size.height * .26,
        ),
        line,
      );

    final spine = Rect.fromLTWH(0, 0, size.width * .09, size.height);
    canvas.drawRect(
      spine,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x88000000), Color(0x00000000)],
        ).createShader(spine),
    );

    final edge = Paint()
      ..color = const Color(0x22FEE0A8)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final x = size.width - i * 2.5;
      canvas.drawLine(Offset(x, 10), Offset(x, size.height - 10), edge);
    }
  }

  @override
  bool shouldRepaint(_PagePainter oldDelegate) => false;
}
