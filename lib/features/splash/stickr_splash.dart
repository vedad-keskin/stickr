import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/collect_fx.dart';
import 'package:stickr/core/widgets/sfx.dart';
import 'package:stickr/data/datasources/firebase_datasource.dart';
import 'package:stickr/data/repositories/album_repository.dart';
import 'package:stickr/data/repositories/sticker_repository.dart';
import 'package:stickr/firebase_options.dart';
import 'package:stickr/services/collection_service.dart';

const _tau = 2 * math.pi;
const _logoSize = 150.0;
const _stageSize = Size(320, 300);
const _cardSize = Size(58, 80);
const _slotCount = 10;

/// (intro progress, sound, volume); two hero beats on the 3.4s timeline.
const _cues = <(double, String, double)>[
  (.48, 'chime', .75),
  (.89, 'sparkle', .60),
];

/// Animated Stickr intro shown while Firebase and card data load.
class StickrSplash extends StatefulWidget {
  final Widget Function(bool firebaseReady) nextBuilder;
  final Duration minDuration;
  final Future<void> Function()? initialize;

  const StickrSplash({
    super.key,
    required this.nextBuilder,
    this.minDuration = const Duration(milliseconds: 3400),
    this.initialize,
  });

  @override
  State<StickrSplash> createState() => _StickrSplashState();
}

class _StickrSplashState extends State<StickrSplash>
    with TickerProviderStateMixin {
  late final _packageInfo = PackageInfo.fromPlatform();
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.minDuration,
  )..addListener(_onIntroTick);

  /// Slow idle clock; everything driven by it uses whole cycles per loop.
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );
  late final _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  final _covers = AlbumRepository.albums.take(6).map((a) => a.coverAsset).toList();
  final _introDone = Completer<void>();
  Sfx? _sfx;
  var _started = false;
  bool _navigated = false;
  bool _firebaseReady = false;
  String _statusText = 'Warming up...';
  double _initProgress = 0.0;
  double _prevIntro = 0;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    for (final cover in _covers) {
      precacheImage(AssetImage(cover), context, onError: (_, _) {});
    }
    if (_still) {
      _controller.value = 1;
      if (!_introDone.isCompleted) _introDone.complete();
    } else {
      _sfx = Sfx.create(const ['chime', 'sparkle'], voices: 1);
      _controller.forward().whenComplete(() {
        if (!_introDone.isCompleted) _introDone.complete();
      });
      _loop.repeat();
    }
  }

  void _onIntroTick() {
    final t = _controller.value;
    if (_controller.isAnimating) {
      for (final (at, sound, volume) in _cues) {
        if (_prevIntro < at && t >= at) _sfx?.play(sound, volume: volume);
      }
      if (_prevIntro < .48 && t >= .48) HapticFeedback.lightImpact();
    }
    _prevIntro = t;
  }

  Future<void> _initialize() async {
    final stopwatch = Stopwatch()..start();
    try {
      await (widget.initialize ?? _initializeApp)();
      if (!mounted) return;
      _firebaseReady = true;
      _updateStatus('Ready!', 0.9);
    } catch (e) {
      debugPrint('App initialization failed: $e');
      _updateStatus('Unable to start', 0.9);
    }

    _updateStatus('', 1.0);

    final elapsed = stopwatch.elapsed;
    final remaining = widget.minDuration - elapsed;
    if (remaining > Duration.zero) {
      await Future.delayed(remaining);
    }
    if (!mounted) return;
    if (!_controller.isCompleted) {
      await _introDone.future;
    }
    if (!mounted) return;

    _goNext();
  }

  Future<void> _initializeApp() async {
    _updateStatus('Loading collections', 0.3);
    final albums = AlbumRepository.albums;
    if (albums.isNotEmpty) {
      await StickerRepository.loadAlbum(albums.first);
    }
    if (!mounted) return;
    _updateStatus('Initializing Firebase', 0.55);
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseDatasource.enablePersistence();
    if (!mounted) return;
    _updateStatus('Loading collection', 0.8);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && StickerRepository.isLoaded) {
      await context.read<CollectionService>().preloadFromCache(
        user.uid,
        StickerRepository.activeAlbum!.id,
        StickerRepository.totalStickers,
      );
    }
  }

  void _updateStatus(String text, double progress) {
    if (!mounted) return;
    setState(() {
      _statusText = text;
      _initProgress = progress;
    });
  }

  Future<void> _goNext() async {
    if (!mounted || _navigated) return;
    _navigated = true;

    if (_still) {
      await Future.delayed(const Duration(milliseconds: 500));
    } else {
      await _exit.forward();
    }
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 900),
        reverseTransitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => widget.nextBuilder(_firebaseReady),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    if (!_introDone.isCompleted) _introDone.complete();
    _sfx?.dispose();
    _controller.dispose();
    _loop.dispose();
    _exit.dispose();
    super.dispose();
  }

  double _at(double start, double end, [Curve curve = Curves.easeOutCubic]) =>
      Interval(start, end, curve: curve).transform(_controller.value);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandBackground,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_initProgress >= 1.0) _goNext();
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([_controller, _loop, _exit]),
          builder: (context, _) => _scene(context),
        ),
      ),
    );
  }

  Widget _scene(BuildContext context) {
    final loop = _loop.value;
    final exit = Curves.easeInCubic.transform(_exit.value);
    final fade = 1 - exit;
    final barFade = _at(.55, .75);

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: _at(0, .3) * fade,
              child: CustomPaint(painter: AmbientPainter((loop * 6) % 1)),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 1.1,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 56),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _stage(loop, exit),
                    const SizedBox(height: 18),
                    Opacity(opacity: fade, child: _title(loop)),
                    const SizedBox(height: 10),
                    Opacity(
                      opacity: _at(.68, .85) * fade,
                      child: Text(
                        context.tr('ALBUMS · STICKERS · FIGURINES'),
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppColors.textSecondary.withValues(alpha: .8),
                          letterSpacing: lerpDouble(9, 3, _at(.68, 1)),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    Opacity(
                      opacity: barFade * fade,
                      child: _SlotProgress(
                        value: _initProgress,
                        animate: !_still,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Opacity(
                      opacity: barFade * fade,
                      child: _StatusText(text: context.tr(_statusText)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Opacity(
            opacity: _at(.35, .55) * fade,
            child: FutureBuilder<PackageInfo>(
              future: _packageInfo,
              builder: (_, snapshot) => Text(
                snapshot.hasData
                    ? 'Stickr  v${snapshot.data!.version}'
                    : 'Stickr',
                textAlign: TextAlign.center,
                style: GoogleFonts.orbitron(
                  fontSize: 10,
                  color: AppColors.textMuted.withValues(alpha: 0.4),
                  letterSpacing: 2,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Logo with the orbiting album covers, rays and slap impact.
  Widget _stage(double loop, double exit) {
    final center = _stageSize.center(Offset.zero);
    final lift = _at(.30, .42);
    final slam = _at(.42, .48, Curves.easeInCubic);
    final settle = _at(.48, .64, Curves.elasticOut);
    final breathe = math.sin(loop * _tau * 6) * .015 * _at(.64, .8);
    final logoScale =
        (1 + .18 * lift - .26 * slam + .08 * settle + breathe) * (1 + .15 * exit);
    final impact = _at(.48, .75, Curves.linear);
    final rays = _at(.48, .7) * (1 - exit);
    final logoRect = Rect.fromCenter(
      center: center,
      width: _logoSize,
      height: _logoSize,
    );

    final back = <Widget>[];
    final front = <Widget>[];
    for (var i = 0; i < _covers.length; i++) {
      final (card, inFront) = _cover(i, loop, exit, center);
      (inFront ? front : back).add(card);
    }

    return SizedBox.fromSize(
      size: _stageSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (rays > 0)
            Positioned.fill(
              child: CustomPaint(
                painter: RaysPainter(
                  rays: 14,
                  alpha: .2 * rays,
                  rotation: loop * _tau,
                ),
              ),
            ),
          ...back,
          Positioned.fromRect(
            rect: logoRect,
            child: Transform.translate(
              offset: Offset(0, -14 * lift * (1 - slam)),
              child: Transform.scale(
                scale: logoScale,
                child: _LogoDisplay(lift: lift * (1 - slam)),
              ),
            ),
          ),
          ...front,
          if (impact > 0 && impact < 1)
            Positioned.fill(
              child: CustomPaint(
                painter: ImpactPainter(t: impact, rect: logoRect.deflate(8)),
              ),
            ),
        ],
      ),
    );
  }

  (Widget, bool) _cover(int i, double loop, double exit, Offset center) {
    final count = _covers.length;
    final start = .05 + i * .05;
    final arrive = _at(start, start + .28);
    final angle = i * _tau / count + loop * _tau - math.pi / 2;
    final depth = math.sin(angle);
    final radius = Offset(128, 58) * (1 + 2.5 * exit);
    final orbit = center + Offset(math.cos(angle) * radius.dx, depth * radius.dy);
    final from = center + Offset(math.cos(angle), math.sin(angle)) * 520;
    final position = Offset.lerp(from, orbit, arrive)!;
    final scale = .72 + .28 * (depth + 1) / 2;
    final opacity = (.5 + .5 * (depth + 1) / 2) * _at(start, start + .1) * (1 - exit);
    final spin = (1 - arrive) * (i.isEven ? 2.4 : -2.4);
    final flip = (1 - arrive) * math.pi;

    final card = Positioned(
      left: position.dx - _cardSize.width / 2,
      top: position.dy - _cardSize.height / 2,
      width: _cardSize.width,
      height: _cardSize.height,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .0015)
            ..rotateZ(spin + math.cos(angle) * .12)
            ..rotateY(flip)
            ..scaleByDouble(scale, scale, 1, 1),
          child: _CoverCard(
            asset: _covers[i],
            sheen: math.sin(loop * _tau * 3 + i),
          ),
        ),
      ),
    );
    return (card, depth > 0);
  }

  Widget _title(double loop) {
    const letters = 'STICKR';
    final shine = _at(.82, .98, Curves.easeInOut);
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < letters.length; i++) _letter(letters[i], i),
      ],
    );
    return Semantics(
      label: 'Stickr',
      header: true,
      child: ExcludeSemantics(
        child: shine > 0 && shine < 1
            ? ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment(-1 + shine * 4 - 1.5, -.3),
                  end: Alignment(shine * 4 - 1.5, .3),
                  colors: const [
                    Color(0x00FFFFFF),
                    Color(0xCCFFFFFF),
                    Color(0x00FFFFFF),
                  ],
                ).createShader(bounds),
                child: row,
              )
            : row,
      ),
    );
  }

  Widget _letter(String letter, int i) {
    final start = .50 + i * .045;
    final drop = _at(start, start + .16, Curves.easeOutBack);
    final appear = _at(start, start + .06);
    return Opacity(
      opacity: appear,
      child: Transform.translate(
        offset: Offset(0, -46 * (1 - drop)),
        child: Transform.rotate(
          angle: (1 - drop) * (i.isEven ? -.6 : .6) + (i.isEven ? -.04 : .04),
          child: Transform.scale(
            scale: lerpDouble(1.7, 1, drop),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Stack(
                children: [
                  Transform.translate(
                    offset: const Offset(0, 3),
                    child: Text(
                      letter,
                      style: GoogleFonts.orbitron(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.black.withValues(alpha: .55),
                      ),
                    ),
                  ),
                  GoldText(letter, size: 32, spacing: 0, weight: FontWeight.w900),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoDisplay extends StatelessWidget {
  const _LogoDisplay({required this.lift});

  /// 0..1 how high the logo is raised; deepens the drop shadow.
  final double lift;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          const BoxShadow(color: AppColors.goalGoldGlow, blurRadius: 40, spreadRadius: 2),
          BoxShadow(
            color: Colors.black.withValues(alpha: .55 + .2 * lift),
            blurRadius: 24 + 30 * lift,
            offset: Offset(0, 10 + 22 * lift),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          'assets/logo.png',
          semanticLabel: 'Stickr logo',
          width: _logoSize,
          height: _logoSize,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _CoverCard extends StatelessWidget {
  const _CoverCard({required this.asset, required this.sheen});

  final String asset;

  /// -1..1 position of the holographic streak.
  final double sheen;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: creditGold,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x88000000), blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                asset,
                fit: BoxFit.cover,
                cacheWidth: 160,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.surface),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-2 + sheen * 2, -1),
                    end: Alignment(sheen * 2, 1),
                    colors: const [
                      Color(0x00FFFFFF),
                      Color(0x55FFF6D8),
                      Color(0x00FFFFFF),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotProgress extends StatelessWidget {
  const _SlotProgress({required this.value, required this.animate});

  final double value;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    final filled = (v * _slotCount).floor();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${(v * 100).toInt()}%',
          style: GoogleFonts.orbitron(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: v >= 1.0 ? AppColors.brandCream : AppColors.textSecondary,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _slotCount; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: AnimatedScale(
                  scale: i < filled ? 1.0 : .86,
                  duration: animate ? const Duration(milliseconds: 350) : Duration.zero,
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: animate ? const Duration(milliseconds: 250) : Duration.zero,
                    width: 20,
                    height: 28,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: i < filled
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: creditGold,
                            )
                          : null,
                      color: i < filled ? null : const Color(0xFF14233B),
                      border: Border.all(
                        color: i < filled
                            ? AppColors.goalGold
                            : AppColors.brandCream.withValues(alpha: .18),
                      ),
                      boxShadow: i < filled
                          ? const [BoxShadow(color: AppColors.goalGoldGlow, blurRadius: 8)]
                          : null,
                    ),
                    child: i < filled
                        ? const Icon(Icons.star_rounded, size: 12, color: AppColors.brandBackground)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatusText extends StatelessWidget {
  final String text;
  const _StatusText({required this.text});

  @override
  Widget build(BuildContext context) {
    final isTerminal = text.endsWith('!') || text == 'Playing offline';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isTerminal)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              text == 'Ready!' ? Icons.check_circle : Icons.cloud_off,
              color: text == 'Ready!'
                  ? AppColors.brandGreen
                  : AppColors.brandOrange,
              size: 14,
            ),
          ),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
