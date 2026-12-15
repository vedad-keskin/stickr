import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A stable home-screen slot; update stages change its contents, not its size.
class UpdateLayout extends StatelessWidget {
  const UpdateLayout({
    super.key,
    required this.child,
    required this.reserve,
    required this.panel,
    required this.color,
  });
  final Widget child;
  final bool reserve;
  final Widget? panel;
  final Color color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (!reserve) return child;
      final side = box.maxWidth >= 600 && box.maxWidth > box.maxHeight;
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final slot = ColoredBox(
        color: color,
        child: SafeArea(
          top: side,
          minimum: const EdgeInsets.all(10),
          child: Center(
            heightFactor: side ? null : 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final old in previous)
                        IgnorePointer(child: ExcludeSemantics(child: old)),
                      ?current,
                    ],
                  ),
                  child:
                      panel ??
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'Google Play',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                ),
              ),
            ),
          ),
        ),
      );
      if (side) {
        return Row(
          children: [
            Expanded(child: child),
            SizedBox(width: math.min(360, box.maxWidth * .35), child: slot),
          ],
        );
      }
      final dockHeight = math.min(
        box.maxHeight * .3,
        96 * scale.clamp(1, 1.6) + MediaQuery.paddingOf(context).bottom,
      );
      return Stack(
        children: [
          Column(
            children: [
              Expanded(child: child),
              SizedBox(height: dockHeight),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: dockHeight,
                maxHeight: box.maxHeight * .6,
              ),
              child: slot,
            ),
          ),
        ],
      );
    },
  );
}

/// Displayed progress follows Play; the decorative motion never advances it.
class UpdateProgress extends StatefulWidget {
  const UpdateProgress({
    super.key,
    required this.value,
    required this.color,
    required this.backgroundColor,
    required this.label,
    this.pixel = false,
  });
  final double? value;
  final Color color, backgroundColor;
  final String label;
  final bool pixel;
  @override
  State<UpdateProgress> createState() => _UpdateProgressState();
}

class _UpdateProgressState extends State<UpdateProgress>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _bubbles = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  bool _foreground = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(UpdateProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    final animate =
        _foreground &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        widget.value != null &&
        widget.value! < 1;
    if (animate && !_bubbles.isAnimating) {
      _bubbles.repeat();
    } else if (!animate) {
      _bubbles.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bubbles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final target = widget.value?.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target ?? 0),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, fill, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.pixel ? 0 : 7),
              child: SizedBox(
                height: 14,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    LinearProgressIndicator(
                      value: target == null ? (reduced ? 0 : null) : fill,
                      minHeight: 14,
                      color: widget.color,
                      backgroundColor: widget.backgroundColor,
                      semanticsLabel: widget.label,
                      semanticsValue: target == null
                          ? null
                          : '${(target * 100).round()}%',
                    ),
                    if (!reduced && target != null)
                      ExcludeSemantics(
                        child: AnimatedBuilder(
                          animation: _bubbles,
                          builder: (_, _) => CustomPaint(
                            painter: _LiquidPainter(
                              fill,
                              _bubbles.value,
                              widget.color,
                              widget.pixel,
                              Directionality.of(context) == TextDirection.rtl,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (target != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.centerRight,
                child: ExcludeSemantics(
                  child: Text(
                    '${(fill * 100).round()}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LiquidPainter extends CustomPainter {
  _LiquidPainter(this.fill, this.phase, this.color, this.pixel, this.rtl);
  final double fill, phase;
  final Color color;
  final bool pixel;
  final bool rtl;
  @override
  void paint(Canvas canvas, Size size) {
    // All decorations are clipped to the actual downloaded portion.
    canvas.clipRect(
      Rect.fromLTWH(
        rtl ? size.width * (1 - fill) : 0,
        0,
        size.width * fill,
        size.height,
      ),
    );
    final paint = Paint()..color = Colors.white.withValues(alpha: .22);
    for (var i = 0; i < 7; i++) {
      final x = size.width * ((i * .173 + phase * .14) % 1);
      final y = size.height * (1 - (phase + i * .197) % 1);
      final radius = 1.2 + (i % 3) * .6;
      if (pixel) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x, y),
            width: radius * 2,
            height: radius * 2,
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
    final wave = Path()..moveTo(0, 0);
    for (double x = 0; x <= size.width; x += pixel ? 5 : 2) {
      wave.lineTo(x, 2 + math.sin(x / 14 + phase * math.pi * 2) * 1.2);
    }
    wave.lineTo(size.width, 0);
    wave.close();
    canvas.drawPath(wave, paint);
  }

  @override
  bool shouldRepaint(_LiquidPainter old) =>
      fill != old.fill ||
      phase != old.phase ||
      color != old.color ||
      pixel != old.pixel ||
      rtl != old.rtl;
}
