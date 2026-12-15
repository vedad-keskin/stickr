import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:stickr/data/models/sticker.dart';

/// Keeps surviving cards in place while filters change their grid positions.
class FigurineGrid extends StatefulWidget {
  final List<Sticker> items;
  final Widget Function(Sticker) itemBuilder;
  final Widget emptyState;

  const FigurineGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.emptyState,
  });

  @override
  State<FigurineGrid> createState() => _FigurineGridState();
}

class _FigurineGridState extends State<FigurineGrid> {
  late final Map<String, Sticker> _retained;
  late final Set<String> _initialIds;
  final _positions = <String, Rect>{};

  @override
  void initState() {
    super.initState();
    _retained = {for (final item in widget.items) item.id: item};
    _initialIds = _retained.keys.toSet();
  }

  @override
  void didUpdateWidget(FigurineGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    _retained.addEntries(widget.items.map((item) => MapEntry(item.id, item)));
  }

  void _removeExited(String id) {
    if (widget.items.any((item) => item.id == id)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.items.any((item) => item.id == id)) return;
      setState(() {
        _retained.remove(id);
        _positions.remove(id);
        _initialIds.remove(id);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
    final visible = widget.items.map((item) => item.id).toSet();
    if (duration == Duration.zero) {
      _retained.removeWhere((id, _) => !visible.contains(id));
      _positions.removeWhere((id, _) => !visible.contains(id));
      _initialIds.removeWhere((id) => !visible.contains(id));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = ((constraints.maxWidth - 28) / (96 * textScale))
            .floor()
            .clamp(2, constraints.maxWidth < 600 ? 3 : 6);
        final width =
            (constraints.maxWidth - 28 - 10 * (columns - 1)) / columns;
        final height = width + 92 * textScale;
        final rows = (widget.items.length / columns).ceil();
        final bottom = 20 + MediaQuery.paddingOf(context).bottom;
        for (final (index, item) in widget.items.indexed) {
          final left = (index % columns) * (width + 10);
          _positions[item.id] = Rect.fromLTWH(
            Directionality.of(context) == TextDirection.rtl
                ? constraints.maxWidth - 28 - width - left
                : left,
            (index ~/ columns) * (height + 10),
            width,
            height,
          );
        }

        return Stack(
          children: [
            SingleChildScrollView(
              primary: false,
              padding: EdgeInsets.fromLTRB(14, 4, 14, bottom),
              child: AnimatedContainer(
                duration: duration,
                curve: Curves.easeInOutCubic,
                height: math
                    .max(
                      math.max(0, constraints.maxHeight - 4 - bottom),
                      rows == 0 ? 0 : rows * height + (rows - 1) * 10,
                    )
                    .toDouble(),
                // ponytail: build these small collections in full; use a sliver
                // implementation if collections grow to hundreds of figurines.
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final item in _retained.values)
                      AnimatedPositioned.fromRect(
                        key: ValueKey('figurine-position-${item.id}'),
                        rect: _positions[item.id]!,
                        duration: duration,
                        curve: Curves.easeInOutCubic,
                        child: IgnorePointer(
                          ignoring: !visible.contains(item.id),
                          child: ExcludeSemantics(
                            excluding: !visible.contains(item.id),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: _initialIds.contains(item.id) ? 1 : 0,
                                end: visible.contains(item.id) ? 1 : 0,
                              ),
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              onEnd: () => _removeExited(item.id),
                              builder: (_, value, child) => Opacity(
                                opacity: value,
                                child: Transform.scale(
                                  scale: .8 + .2 * value,
                                  child: child,
                                ),
                              ),
                              child: widget.itemBuilder(item),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: widget.items.isNotEmpty,
                child: ExcludeSemantics(
                  excluding: widget.items.isNotEmpty,
                  child: AnimatedSwitcher(
                    duration: duration,
                    child: widget.items.isEmpty
                        ? widget.emptyState
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
