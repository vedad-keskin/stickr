import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/collect_fx.dart';

/// Holographic foil pack. The seam sits at [packSeam] of the height.
class CreditPack extends StatelessWidget {
  const CreditPack({
    super.key,
    required this.tear,
    required this.flap,
    required this.holo,
    this.hint,
  });

  /// 0..1 how far the seam is torn.
  final double tear;

  /// 0..1 how far the torn top has flown off.
  final double flap;

  /// Repeating 0..1 rainbow sheen shift.
  final double holo;

  /// 0..1 position of the "swipe here" glint, or null to hide it.
  final double? hint;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      return CustomPaint(
        painter: _PackPainter(tear: tear, flap: flap, holo: holo, hint: hint),
        child: Padding(
          padding: EdgeInsets.fromLTRB(width * .1, constraints.maxHeight * .16, width * .1, width * .1),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: width * .34,
                    height: width * .34,
                    padding: EdgeInsets.all(width * .014),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: creditGold),
                      boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 14)],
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
                  SizedBox(height: width * .06),
                  GoldText('STICKR', size: width * .12, spacing: width * .02),
                  SizedBox(height: width * .02),
                  Text(
                    context.tr('CREDITS EDITION'),
                    style: GoogleFonts.orbitron(
                      color: AppColors.brandCream.withValues(alpha: .85),
                      fontSize: width * .045,
                      letterSpacing: width * .012,
                    ),
                  ),
                  SizedBox(height: width * .07),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: width * .06, vertical: width * .02),
                    decoration: BoxDecoration(
                      color: AppColors.brandOrange,
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8)],
                    ),
                    child: Text(
                      context.tr('1 CARD'),
                      style: GoogleFonts.orbitron(
                        color: Colors.white,
                        fontSize: width * .045,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Fraction of the pack height where the tear seam runs.
const packSeam = .09;

class _PackPainter extends CustomPainter {
  const _PackPainter({
    required this.tear,
    required this.flap,
    required this.holo,
    required this.hint,
  });

  final double tear;
  final double flap;
  final double holo;
  final double? hint;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final seal = height * packSeam;
    final tooth = width * .025;
    final seam = Path()..moveTo(0, seal);
    for (var x = tooth; x < width; x += tooth * 2) {
      seam
        ..lineTo(x, seal + tooth * .6)
        ..lineTo(math.min(x + tooth, width), seal);
    }
    seam.lineTo(width, seal);

    final body = Path.from(seam)
      ..lineTo(width - 4, height - 8)
      ..quadraticBezierTo(width - 4, height, width - 12, height)
      ..lineTo(12, height)
      ..quadraticBezierTo(4, height, 4, height - 8)
      ..close();
    final cap = Path.from(seam)
      ..lineTo(width - 4, 7)
      ..quadraticBezierTo(width - 4, 0, width - 12, 0)
      ..lineTo(12, 0)
      ..quadraticBezierTo(4, 0, 4, 7)
      ..close();

    final bounds = Offset.zero & size;
    final foil = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-1, -.5),
        end: Alignment(1, .5),
        colors: [
          AppColors.pitchDarker,
          AppColors.brandGreen,
          Color(0xFF3B8A5B),
          AppColors.brandGreen,
          AppColors.pitchDarker,
        ],
        stops: [0, .2, .45, .75, 1],
      ).createShader(bounds);
    final rainbow = Paint()
      ..blendMode = BlendMode.screen
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0x00FF4FD8),
          Color(0x40FF4FD8),
          Color(0x4036E0FF),
          Color(0x40FFE66B),
          Color(0x00FFE66B),
        ],
        tileMode: TileMode.mirror,
      ).createShader(
        Rect.fromLTWH(width * (math.sin(holo * 2 * math.pi) - .5), 0, width, height),
      );
    final edge = Paint()
      ..color = const Color(0xCCE5C682)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final crimp = Paint()..color = const Color(0x60FEE0A8);

    canvas
      ..drawShadow(body, Colors.black, 12, false)
      ..drawPath(body, foil)
      ..drawPath(body, rainbow)
      ..drawPath(body, edge);
    for (var x = 12.0; x < width - 8; x += 5) {
      canvas.drawLine(Offset(x, height - 14), Offset(x, height - 5), crimp);
    }

    if (flap < 1) {
      canvas
        ..save()
        ..translate(width * flap * 1.1, -height * flap * .7)
        ..rotate(-flap * 1.3)
        ..drawPath(cap, foil)
        ..drawPath(cap, rainbow)
        ..drawPath(cap, edge);
      for (var x = 12.0; x < width - 8; x += 5) {
        canvas.drawLine(Offset(x, 5), Offset(x, seal - 6), crimp);
      }
      canvas.restore();
    }

    final trace = seam.computeMetrics().first;
    if (tear > 0 && tear < 1) {
      final end = trace.length * tear;
      final cut = trace.extractPath(math.max(0, end - width * .35), end);
      canvas
        ..drawPath(
          cut,
          Paint()
            ..color = AppColors.brandOrange
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        )
        ..drawPath(cut, Paint()
          ..color = AppColors.brandCream
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    }

    final glint = hint;
    if (glint != null && tear == 0) {
      final end = trace.length * glint;
      canvas
        ..drawPath(
          trace.extractPath(math.max(0, end - width * .25), end),
          Paint()
            ..color = AppColors.brandCream.withValues(alpha: .8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        )
        ..drawCircle(
          trace.getTangentForOffset(end)!.position,
          5,
          Paint()
            ..color = Colors.white
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
    }
  }

  @override
  bool shouldRepaint(_PackPainter oldDelegate) =>
      tear != oldDelegate.tear ||
      flap != oldDelegate.flap ||
      holo != oldDelegate.holo ||
      hint != oldDelegate.hint;
}
