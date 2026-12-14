import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'package:stickr/core/widgets/studio_mark.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen>
    with SingleTickerProviderStateMixin {
  late final _opening = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final _packageInfo = PackageInfo.fromPlatform();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _opening.value = 1;
    } else if (_opening.isDismissed) {
      _opening.forward();
    }
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  double _phase(
    double start,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) => Interval(start, end, curve: curve).transform(_opening.value);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandBackground,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).maybePop(),
        child: Stack(
          children: [
            Positioned.fill(
              child: TickerMode(
                enabled: !MediaQuery.disableAnimationsOf(context),
                child: const FootballBackground(showPitchLine: false),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: BackButton(color: AppColors.brandCream),
                    ),
                  ),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 272,
                                ),
                                child: AnimatedBuilder(
                                  animation: _opening,
                                  builder: _reveal,
                                  child: FutureBuilder<PackageInfo>(
                                    future: _packageInfo,
                                    builder: (_, snapshot) => _CreditCard(
                                      version: snapshot.data?.version,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reveal(BuildContext context, Widget? card) {
    final arrive = _phase(0, .20, Curves.easeOutBack);
    final tear = _phase(.18, .40, Curves.easeInOut);
    final peel = _phase(.36, .62);
    final lift = _phase(.37, .79);
    final drop = _phase(.57, .84, Curves.easeInCubic);
    final shine = _phase(.78, 1, Curves.easeInOut);

    return Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: ExcludeSemantics(
            excluding: lift < 1,
            child: ClipRect(
              clipBehavior: drop < 1 ? Clip.hardEdge : Clip.none,
              clipper: _CardRevealClip(drop),
              child: Opacity(
                opacity: _phase(.37, .49),
                child: FractionalTranslation(
                  translation: Offset(0, .31 * (1 - lift)),
                  child: Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, .001)
                      ..rotateX(-.40 * (1 - lift))
                      ..rotateZ(-.05 * math.sin(lift * math.pi)),
                    child: Stack(
                      children: [
                        GestureDetector(
                          excludeFromSemantics: true,
                          onTap: () {},
                          child: card!,
                        ),
                        if (shine > 0 && shine < 1)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: FractionalTranslation(
                                  translation: Offset(shine * 2 - 1, 0),
                                  child: const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment(-1, -.25),
                                        end: Alignment(1, .25),
                                        colors: [
                                          Colors.transparent,
                                          Color(0x40FEE0A8),
                                          Color(0x20EA750A),
                                          Colors.transparent,
                                        ],
                                        stops: [.34, .48, .54, .66],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (drop < 1)
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: _phase(0, .12) * (1 - drop),
                  child: FractionalTranslation(
                    translation: Offset(0, .10 * (1 - arrive) + .63 * drop),
                    child: Transform.rotate(
                      angle: -.11 * (1 - arrive) + .18 * drop,
                      child: FractionallySizedBox(
                        heightFactor: .94,
                        child: CustomPaint(
                          key: const ValueKey('credits-pack'),
                          painter: _FoilPainter(tear: tear, peel: peel),
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.asset(
                                'assets/logo.png',
                                width: 112,
                                height: 112,
                                filterQuality: FilterQuality.medium,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Mask the bottom of the card while it is still inside the wrapper.
class _CardRevealClip extends CustomClipper<Rect> {
  const _CardRevealClip(this.drop);

  final double drop;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width, size.height * (.94 + .06 * drop));

  @override
  bool shouldReclip(_CardRevealClip oldClipper) => drop != oldClipper.drop;
}

class _CreditCard extends StatelessWidget {
  const _CreditCard({required this.version});

  final String? version;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('credit-sticker'),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 320),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.brandCream, width: 1.5),
        gradient: const RadialGradient(
          center: Alignment(0, -1),
          radius: 1.35,
          colors: [
            Color(0xFF173D32),
            AppColors.surface,
            AppColors.brandBackground,
          ],
          stops: [0, .55, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 32, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: const Center(child: StudioMark(height: 48)),
                ),
                const SizedBox(height: 38),
                Text(
                  'VEDAD\nKESKIN',
                  semanticsLabel: 'Vedad Keskin',
                  style: GoogleFonts.orbitron(
                    color: AppColors.brandCream,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.code_rounded,
                      color: AppColors.brandOrange,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('Lead Developer').toUpperCase(),
                        style: GoogleFonts.orbitron(
                          color: AppColors.brandOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Divider(color: AppColors.divider, height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 22,
                ),
                child: Text(
                  version?.isNotEmpty == true ? 'v$version' : ' ',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.orbitron(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FoilPainter extends CustomPainter {
  const _FoilPainter({required this.tear, required this.peel});

  final double tear;
  final double peel;

  @override
  void paint(Canvas canvas, Size size) {
    const seal = 24.0;
    final width = size.width;
    final height = size.height;
    final seam = Path()..moveTo(0, seal);
    for (var x = 6.0; x < width; x += 12) {
      seam
        ..lineTo(x, seal + 3)
        ..lineTo(math.min(x + 6, width), seal);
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

    final foil = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(-1, -.5),
        end: Alignment(1, .5),
        colors: [
          AppColors.pitchDarker,
          AppColors.brandGreen,
          Color(0xFF34734D),
          AppColors.brandGreen,
          AppColors.pitchDarker,
        ],
        stops: [0, .18, .42, .72, 1],
      ).createShader(Offset.zero & size);
    final edge = Paint()
      ..color = const Color(0xAAE5C682)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final crimp = Paint()..color = const Color(0x60FEE0A8);

    canvas.drawShadow(body, Colors.black, 9, false);
    canvas.drawPath(body, foil);
    canvas.drawPath(body, edge);
    for (var x = 12.0; x < width - 8; x += 5) {
      canvas.drawLine(Offset(x, height - 13), Offset(x, height - 5), crimp);
    }

    if (peel < 1) {
      canvas.save();
      canvas.translate(width * peel * .62, -height * peel * .28);
      canvas.rotate(-peel * .42);
      canvas.drawPath(cap, foil);
      canvas.drawPath(cap, edge);
      for (var x = 12.0; x < width - 8; x += 5) {
        canvas.drawLine(Offset(x, 5), Offset(x, 16), crimp);
      }
      canvas.restore();
    }

    if (tear > 0 && tear < 1) {
      final trace = seam.computeMetrics().first;
      final end = trace.length * tear;
      final cut = trace.extractPath(math.max(0, end - 48), end);
      final glow = Paint()
        ..color = AppColors.brandOrange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawPath(cut, glow);
      canvas.drawPath(cut, edge..color = AppColors.brandCream);
    }
  }

  @override
  bool shouldRepaint(_FoilPainter oldDelegate) =>
      tear != oldDelegate.tear || peel != oldDelegate.peel;
}
