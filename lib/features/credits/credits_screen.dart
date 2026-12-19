import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/core/widgets/football_background.dart';
import 'package:stickr/features/credits/credit_album.dart';
import 'package:stickr/features/credits/credit_card.dart';
import 'package:stickr/core/widgets/collect_fx.dart';
import 'package:stickr/features/credits/credit_pack.dart';

enum _Stage {
  arrive,
  closed,
  open,
  packDrop,
  packReady,
  rip,
  reveal,
  cardReady,
  stick,
  done,
}

const _durations = {
  _Stage.arrive: Duration(milliseconds: 900),
  _Stage.open: Duration(milliseconds: 1300),
  _Stage.packDrop: Duration(milliseconds: 900),
  _Stage.rip: Duration(milliseconds: 750),
  _Stage.reveal: Duration(milliseconds: 1600),
  _Stage.stick: Duration(milliseconds: 1400),
};

/// Waiting stages advance on their own if the user doesn't act.
const _waits = {
  _Stage.closed: Duration(milliseconds: 2500),
  _Stage.packReady: Duration(seconds: 3),
  _Stage.cardReady: Duration(milliseconds: 2500),
};

const _next = {
  _Stage.arrive: _Stage.closed,
  _Stage.open: _Stage.packDrop,
  _Stage.packDrop: _Stage.packReady,
  _Stage.rip: _Stage.reveal,
  _Stage.reveal: _Stage.cardReady,
  _Stage.stick: _Stage.done,
};

/// (stage, progress, sound, haptic)
const _cues = <(_Stage, double, String?, Future<void> Function()?)>[
  (_Stage.arrive, .5, null, HapticFeedback.lightImpact),
  (_Stage.open, .01, 'book_open', HapticFeedback.lightImpact),
  (_Stage.open, .4, 'book_flip', null),
  (_Stage.packDrop, .25, 'pack_land', HapticFeedback.lightImpact),
  (_Stage.rip, .01, 'rip', null),
  (_Stage.rip, .28, null, HapticFeedback.heavyImpact),
  (_Stage.reveal, .5, 'sparkle', null),
  (_Stage.stick, .01, 'whoosh', null),
  (_Stage.stick, .4, 'slap', HapticFeedback.mediumImpact),
  (_Stage.stick, .74, 'chime', HapticFeedback.lightImpact),
];

/// How strongly phone tilt (in g) moves the card; phones differ, tune here.
const _tiltSensitivity = 2.5;

/// Max card rotation from tilt, in radians.
const _maxTilt = .28;

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  /// Sounds and motion sensors; widget tests have no plugins for them.
  @visibleForTesting
  static bool deviceEffects = true;

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen>
    with TickerProviderStateMixin {
  late final _t = AnimationController(vsync: this)
    ..addListener(_onTick)
    ..addStatusListener(_onStatus);
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..addListener(_onLoop);
  _Sfx? _sfx;
  Timer? _auto;
  StreamSubscription<AccelerometerEvent>? _accel;
  Offset? _accelBase;
  Offset _sensorTilt = Offset.zero;
  Offset? _dragTilt;
  Offset _tilt = Offset.zero;
  String? _version;
  var _stage = _Stage.arrive;
  var _started = false;
  double _tear = 0;
  double _tearFrom = 0;
  double _prevT = 0;
  double _packPhase = 0;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_still) {
      _stage = _Stage.done;
      return;
    }
    if (CreditsScreen.deviceEffects) _sfx = _Sfx();
    _loop.repeat();
    _go(_Stage.arrive);
  }

  @override
  void dispose() {
    _auto?.cancel();
    _accel?.cancel();
    _sfx?.dispose();
    _t.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _go(_Stage stage) {
    _auto?.cancel();
    setState(() => _stage = stage);
    if (stage == _Stage.packReady) _packPhase = _loop.value;
    _syncSensor();
    final duration = _durations[stage];
    if (duration != null) {
      _prevT = 0;
      _t
        ..duration = duration
        ..forward(from: 0);
    }
    final wait = _waits[stage];
    if (wait != null) _auto = Timer(wait, _advance);
  }

  void _onStatus(AnimationStatus status) {
    final next = _next[_stage];
    if (status.isCompleted && next != null) _go(next);
  }

  void _onTick() {
    final t = _t.value;
    for (final (stage, at, sound, haptic) in _cues) {
      if (stage != _stage || _prevT >= at || t < at) continue;
      if (sound != null) _sfx?.play(sound);
      haptic?.call();
    }
    _prevT = t;
  }

  void _onLoop() {
    final target = _dragTilt ?? _sensorTilt;
    _tilt = Offset.lerp(
      _tilt,
      Offset(target.dx.clamp(-1.0, 1.0), target.dy.clamp(-1.0, 1.0)),
      .15,
    )!;
  }

  void _advance() {
    switch (_stage) {
      case _Stage.closed:
        _go(_Stage.open);
      case _Stage.packReady:
        _tearFrom = _tear;
        _go(_Stage.rip);
      case _Stage.cardReady:
        _go(_Stage.stick);
      default:
        break;
    }
  }

  void _onTap() {
    if (_stage == _Stage.done) {
      Navigator.of(context).maybePop();
    } else {
      _advance();
    }
  }

  void _tearBy(double dx, double width) {
    if (_stage != _Stage.packReady) return;
    _auto?.cancel();
    final next = (_tear + dx.abs() / width).clamp(0.0, 1.0);
    if ((next * 10).floor() > (_tear * 10).floor()) {
      HapticFeedback.selectionClick();
    }
    setState(() => _tear = next);
    if (_tear >= .6) _advance();
  }

  void _tearEnd() {
    if (_stage == _Stage.packReady) {
      _auto = Timer(_waits[_Stage.packReady]!, _advance);
    }
  }

  void _replay() {
    _tear = 0;
    _dragTilt = null;
    _go(_Stage.arrive);
  }

  void _syncSensor() {
    final want = CreditsScreen.deviceEffects &&
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS) &&
        _stage.index >= _Stage.cardReady.index;
    if (want && _accel == null) {
      _accelBase = null;
      _accel = accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(
        (event) {
          final raw = Offset(-event.x, event.y) / 9.81;
          final base = _accelBase ??= raw;
          _sensorTilt = (raw - base) * _tiltSensitivity;
        },
        onError: (Object _) {},
        cancelOnError: true,
      );
    } else if (!want) {
      _accel?.cancel();
      _accel = null;
      _sensorTilt = Offset.zero;
    }
  }

  /// Progress of [stage] between [start] and [end]: 0 before it, 1 after it.
  double _at(
    _Stage stage,
    double start,
    double end, [
    Curve curve = Curves.easeOutCubic,
  ]) {
    if (_stage.index != stage.index) return _stage.index > stage.index ? 1 : 0;
    return Interval(start, end, curve: curve).transform(_t.value);
  }

  static Offset _shake(double t) => t <= 0 || t >= 1
      ? Offset.zero
      : Offset(math.sin(t * 60) * 7, math.cos(t * 47) * 4) * (1 - t);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandBackground,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: TickerMode(
                enabled: !_still,
                child: const FootballBackground(showPitchLine: false),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _loop,
                  builder: (_, _) => CustomPaint(painter: AmbientPainter(_loop.value)),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: BackButton(color: AppColors.brandCream),
                      ),
                      const Spacer(),
                      if (_stage == _Stage.done && !_still)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: IconButton(
                            tooltip: context.tr('Replay'),
                            color: AppColors.brandCream,
                            icon: const Icon(Icons.replay_rounded),
                            onPressed: _replay,
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => AnimatedBuilder(
                        animation: Listenable.merge([_t, _loop]),
                        builder: (context, _) => _scene(context, constraints.biggest),
                      ),
                    ),
                  ),
                  _hint(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hint(BuildContext context) {
    final text = switch (_stage) {
      _Stage.closed => 'Tap to open',
      _Stage.packReady => 'Swipe to rip',
      _Stage.cardReady => 'Tap to stick',
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
      child: AnimatedBuilder(
        animation: _loop,
        builder: (context, _) => Opacity(
          opacity: text == null ? 0 : .45 + .55 * (.5 + .5 * math.sin(_loop.value * 4 * math.pi)),
          child: Text(
            text == null ? ' ' : context.tr(text).toUpperCase(),
            textAlign: TextAlign.center,
            style: GoogleFonts.orbitron(
              color: AppColors.brandCream,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _scene(BuildContext context, Size size) {
    final loop = _loop.value;
    final wave = math.sin(loop * 2 * math.pi);

    final albumWidth = math.max(
      120.0,
      math.min(320.0, math.min(size.width - 40, (size.height - 16) / albumAspect)),
    );
    final album = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: albumWidth,
      height: albumWidth * albumAspect,
    );
    final slot = albumSlot(album.size).shift(album.topLeft);
    final heroWidth = math.min(
      250.0,
      math.min(size.width * .64, size.height * .66 * creditCardSize.aspectRatio),
    );
    final hero = Rect.fromCenter(
      center: size.center(Offset(0, -size.height * .03)),
      width: heroWidth,
      height: heroWidth / creditCardSize.aspectRatio,
    );
    final packWidth = heroWidth * 1.12;
    final pack = Rect.fromCenter(
      center: size.center(Offset(0, size.height * .02)),
      width: packWidth,
      height: packWidth * 1.5,
    );

    final arrive = _at(_Stage.arrive, 0, .85, Curves.easeOutBack);
    final fadeIn = _at(_Stage.arrive, 0, .4);
    final open = _at(_Stage.open, .05, .8, Curves.easeInOutCubic);
    final coverFade = _at(_Stage.open, .62, 1);
    final zoom = _at(_Stage.open, 0, 1, Curves.easeInOutCubic);
    final drop = _at(_Stage.packDrop, 0, 1, Curves.easeOutBack);
    final ripT = _at(_Stage.rip, 0, .3, Curves.easeIn);
    final tear = _stage.index < _Stage.rip.index
        ? _tear
        : lerpDouble(_tearFrom, 1, ripT)!;
    final flap = _at(_Stage.rip, .28, .8);
    final burst = _at(_Stage.rip, .26, 1, Curves.linear);
    final rise = _at(_Stage.reveal, 0, .45);
    final packFall = _at(_Stage.reveal, .3, .75, Curves.easeInCubic);
    final flip = _at(_Stage.reveal, .4, .78, Curves.easeInOutCubic);
    final ribbon = _at(_Stage.reveal, .72, 1, Curves.elasticOut);
    final confetti = _at(_Stage.reveal, .42, 1, Curves.linear);
    final fly = _at(_Stage.stick, 0, .4, Curves.easeInOutCubic);
    final impact = _at(_Stage.stick, .4, .75, Curves.linear);
    final stamp = _at(_Stage.stick, .58, .74, Curves.easeInCubic);
    final shine = _stage == _Stage.reveal
        ? _at(_Stage.reveal, .72, 1, Curves.easeInOut)
        : _at(_Stage.stick, .45, .9, Curves.easeInOut);
    final rays = switch (_stage) {
      _Stage.reveal => _at(_Stage.reveal, .3, .7),
      _Stage.cardReady => 1.0,
      _Stage.stick => 1 - _at(_Stage.stick, 0, .25),
      _ => 0.0,
    };
    final shake = switch (_stage) {
      _Stage.rip => _shake(_at(_Stage.rip, .26, .6, Curves.linear)),
      _Stage.stick => _shake(_at(_Stage.stick, .4, .6, Curves.linear)),
      _ => Offset.zero,
    };

    final showPack = _stage.index >= _Stage.packDrop.index &&
        _stage.index <= _Stage.reveal.index &&
        packFall < 1;
    final showCard = _stage.index >= _Stage.reveal.index;
    final seamPoint = pack.topLeft + Offset(pack.width * tear, pack.height * packSeam);
    // Idle wobble eases in after landing and out once the tear starts.
    final wobble = _stage == _Stage.packReady
        ? 1.0
        : _stage == _Stage.rip
        ? 1 - ripT
        : 0.0;
    final packWave = math.sin((loop - _packPhase) * 2 * math.pi) * wobble;

    return Transform.translate(
      offset: shake,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (rays > 0)
            Positioned.fromRect(
              rect: hero.inflate(hero.width),
              child: IgnorePointer(
                child: CustomPaint(
                  painter: RaysPainter(
                    rays: 14,
                    alpha: .22 * rays,
                    rotation: loop * 2 * math.pi / 7,
                  ),
                ),
              ),
            ),
          Positioned.fromRect(
            rect: album,
            child: Opacity(
              opacity: fadeIn,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..translateByDouble(0, size.height * .6 * (1 - arrive), 0, 1)
                  ..rotateZ(-.12 * (1 - arrive))
                  ..scaleByDouble(
                    lerpDouble(lerpDouble(.8, .9, arrive)!, 1, zoom)!,
                    lerpDouble(lerpDouble(.8, .9, arrive)!, 1, zoom)!,
                    1,
                    1,
                  ),
                child: _album(open, coverFade, loop, impact > 0 ? 1.0 : 0.0),
              ),
            ),
          ),
          if (showCard)
            _card(
              hero: hero,
              slot: slot,
              pack: pack,
              rise: rise,
              flip: flip,
              ribbon: ribbon,
              shine: shine,
              fly: fly,
              impact: impact,
              wave: wave,
            ),
          if (showPack)
            Positioned.fromRect(
              rect: pack,
              child: Transform.translate(
                offset: Offset(
                  0,
                  -size.height * 1.2 * (1 - drop) +
                      size.height * packFall +
                      packWave * 4,
                ),
                child: Transform.rotate(
                  angle: .25 * (1 - drop) -
                      .3 * packFall +
                      packWave * .02,
                  child: Opacity(
                    opacity: 1 - packFall,
                    child: GestureDetector(
                      onHorizontalDragUpdate: (details) =>
                          _tearBy(details.delta.dx, pack.width),
                      onHorizontalDragEnd: (_) => _tearEnd(),
                      child: ExcludeSemantics(
                        child: CreditPack(
                          key: const ValueKey('credits-pack'),
                          tear: tear,
                          flap: flap,
                          holo: loop,
                          hint: _stage == _Stage.packReady ? (loop * 2) % 1 : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  if (_stage == _Stage.packReady && _tear > 0 ||
                      _stage == _Stage.rip && ripT < 1)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: SparkPainter(point: seamPoint, phase: loop),
                      ),
                    ),
                  if (burst > 0 && burst < 1)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: BurstPainter(
                          t: burst,
                          center: Offset(pack.center.dx, seamPoint.dy),
                        ),
                      ),
                    ),
                  if (confetti > 0 && confetti < 1)
                    Positioned.fill(
                      child: CustomPaint(painter: ConfettiPainter(confetti)),
                    ),
                  if (impact > 0 && impact < 1)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: ImpactPainter(t: impact, rect: slot),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (stamp > 0)
            Positioned.fromRect(
              rect: Rect.fromCenter(
                center: Offset(slot.center.dx, slot.bottom + album.width * .085),
                width: album.width * .62,
                height: album.width * .15,
              ),
              child: Opacity(
                opacity: stamp,
                child: Transform.rotate(
                  angle: -.08,
                  child: Transform.scale(
                    scale: lerpDouble(2.6, 1, stamp),
                    child: const _Stamp(key: ValueKey('credits-stamp')),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _album(double open, double coverFade, double loop, double filled) {
    final angle = math.pi * open;
    return Stack(
      key: const ValueKey('credits-album'),
      fit: StackFit.expand,
      children: [
        CreditAlbumPage(
          pulse: loop,
          filled: _stage == _Stage.done ? 1 : filled,
          version: _version,
        ),
        if (open > 0 && open < 1)
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: .55 * (1 - open)),
                    Colors.black.withValues(alpha: 0),
                  ],
                  stops: [0, math.max(.01, 1 - open)],
                ),
              ),
            ),
          ),
        if (coverFade < 1)
          Opacity(
            opacity: 1 - coverFade,
            child: Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0012)
                ..rotateY(angle),
              child: open > .5
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: const CreditAlbumEndpaper(),
                    )
                  : CreditAlbumCover(shimmer: loop),
            ),
          ),
      ],
    );
  }

  Widget _card({
    required Rect hero,
    required Rect slot,
    required Rect pack,
    required double rise,
    required double flip,
    required double ribbon,
    required double shine,
    required double fly,
    required double impact,
    required double wave,
  }) {
    final float = switch (_stage) {
      _Stage.reveal => _at(_Stage.reveal, .6, 1, Curves.easeInOut),
      _Stage.cardReady => 1.0,
      _Stage.stick => 1 - fly,
      _ => 0.0,
    };
    var rect = switch (_stage) {
      _Stage.reveal => hero.shift(
        Offset(0, (pack.center.dy + pack.height * .05 - hero.center.dy) * (1 - rise)),
      ),
      _Stage.cardReady => hero,
      _Stage.stick => Rect.lerp(hero, slot, fly)!,
      _ => slot,
    };
    rect = rect.shift(Offset(0, wave * 6 * float));
    var spin = wave * .02 * float;
    if (_stage == _Stage.stick) {
      rect = rect.shift(Offset(0, -math.sin(fly * math.pi) * hero.height * .25));
      spin -= math.sin(fly * math.pi) * .25;
    }
    final squash = impact > 0 && impact < 1
        ? .9 + .1 * Curves.elasticOut.transform(impact)
        : 1.0;
    final tilt = switch (_stage) {
      _Stage.cardReady || _Stage.done => _tilt,
      _Stage.stick => _tilt * (1 - fly),
      _ => Offset.zero,
    };
    final flipAngle = math.pi * (1 - flip);
    final interactive = _stage == _Stage.cardReady || _stage == _Stage.done;

    void dragTilt(Offset local) => _dragTilt = Offset(
      local.dx / rect.width * 2 - 1,
      local.dy / rect.height * 2 - 1,
    );

    return Positioned.fromRect(
      rect: rect,
      child: ExcludeSemantics(
        excluding: !interactive,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .0012)
            ..rotateZ(spin)
            ..rotateX(-tilt.dy * _maxTilt)
            ..rotateY(flipAngle + tilt.dx * _maxTilt)
            ..scaleByDouble(squash, squash, 1, 1),
          child: GestureDetector(
            key: const ValueKey('credit-sticker'),
            excludeFromSemantics: true,
            onTap: interactive ? _onCardTap : null,
            onPanStart: interactive ? (d) => dragTilt(d.localPosition) : null,
            onPanUpdate: interactive ? (d) => dragTilt(d.localPosition) : null,
            onPanEnd: interactive ? (_) => _dragTilt = null : null,
            child: FittedBox(
              child: math.cos(flipAngle) < 0
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: const CreditCardBack(),
                    )
                  : CreditCardFront(ribbon: ribbon, sheen: tilt, shine: shine),
            ),
          ),
        ),
      ),
    );
  }

  void _onCardTap() {
    if (_stage == _Stage.cardReady) _advance();
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.brandOrange, width: 2.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('ALBUM COMPLETE'),
            style: GoogleFonts.orbitron(
              color: AppColors.brandOrange,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '1/1',
            style: GoogleFonts.orbitron(
              color: AppColors.brandCream,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Preloaded sound effects. Errors are swallowed so a missing or
/// unsupported audio backend just means silence.
class _Sfx {
  _Sfx() {
    final context = AudioContext(
      android: const AudioContextAndroid(
        contentType: AndroidContentType.sonification,
        usageType: AndroidUsageType.game,
        audioFocus: AndroidAudioFocus.none,
      ),
      // Ambient honors the silent switch and mixes with the user's music.
      iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
    );
    for (final name in const [
      'book_open',
      'book_flip',
      'pack_land',
      'rip',
      'sparkle',
      'whoosh',
      'slap',
      'chime',
    ]) {
      _pools[name] = AudioPool.create(
        source: AssetSource('sounds/$name.mp3'),
        maxPlayers: 2,
        audioContext: context,
      )..ignore();
    }
  }

  final _pools = <String, Future<AudioPool>>{};

  void play(String name) => _quietly(() async {
    await (await _pools[name]!).start();
  });

  void dispose() {
    for (final pool in _pools.values) {
      _quietly(() async => (await pool).dispose());
    }
  }

  static void _quietly(Future<void> Function() action) {
    unawaited(action().catchError((Object _) {}));
  }
}
