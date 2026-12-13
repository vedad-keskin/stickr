import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stickr/core/constants/app_constants.dart';
import 'package:stickr/core/localization/app_strings.dart';
import 'package:stickr/services/auth_service.dart';
import 'package:stickr/services/collection_service.dart';

/// Keeps consent and restart actions out of account flows and modal routes.
class PlayUpdateNavigation extends NavigatorObserver {
  final _routes = <Route<dynamic>>[];
  VoidCallback? onChanged;

  bool get blocked => _routes.any(
    (route) =>
        route is! PageRoute ||
        route.settings.name == '/account' ||
        route.settings.name == '/username',
  );

  void _changed() => WidgetsBinding.instance.addPostFrameCallback((_) {
    onChanged?.call();
  });

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.add(route);
    _changed();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _changed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _routes.remove(route);
    _changed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : _routes.indexOf(oldRoute);
    if (index >= 0) {
      if (newRoute == null) {
        _routes.removeAt(index);
      } else {
        _routes[index] = newRoute;
      }
    }
    _changed();
  }
}

class PlayUpdateHost extends StatefulWidget {
  const PlayUpdateHost({
    super.key,
    required this.navigation,
    required this.child,
  });

  final PlayUpdateNavigation navigation;
  final Widget child;

  /// Called only after the album overview renders, keeping Firebase providers lazy.
  static void ready(BuildContext context) {
    context.findAncestorStateOfType<_PlayUpdateHostState>()?._activate(
      context.read<AuthService>(),
      context.read<CollectionService>(),
    );
  }

  @override
  State<PlayUpdateHost> createState() => _PlayUpdateHostState();
}

enum _Stage {
  downloading,
  ready,
  installing,
  downloadFailed,
  installFailed,
  saveFailed,
}

class _PlayUpdateHostState extends State<PlayUpdateHost>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('stickr/updates');
  AuthService? _auth;
  CollectionService? _collection;
  String? _readyUid;
  bool _wasEligible = false;
  bool _checking = false;
  bool _checkPending = false;
  bool _completing = false;
  bool _hidden = false;
  int _revision = 0;
  int? _versionCode;
  _Stage? _stage;
  double? _progress;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _eligible =>
      mounted &&
      _supported &&
      _readyUid != null &&
      _auth?.isLoggedIn == true &&
      _auth!.uid == _readyUid &&
      !_auth!.isLoading &&
      !_auth!.isProfileLoading &&
      (_auth!.isGuest || _auth!.username != null) &&
      !widget.navigation.blocked;
  bool get _visible =>
      _eligible &&
      (WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.navigation.onChanged = _refresh;
    if (_supported) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'state' && mounted) {
          _revision++;
          _receive(call.arguments as Map<Object?, Object?>?);
        }
      });
    }
  }

  void _activate(AuthService auth, CollectionService collection) {
    if (!_supported || !mounted) return;
    if (_auth != auth) {
      _auth?.removeListener(_refresh);
      _auth = auth..addListener(_refresh);
    }
    _collection = collection;
    _readyUid = auth.isLoggedIn ? auth.uid : null;
    _refresh();
  }

  void _refresh() {
    if (!mounted) return;
    if (_auth?.isLoggedIn != true || _auth!.uid != _readyUid) {
      _readyUid = null;
    }
    final eligible = _eligible;
    final becameEligible = eligible && !_wasEligible;
    if (!eligible && _wasEligible) _revision++;
    _wasEligible = eligible;
    setState(() {});
    if (becameEligible) unawaited(_check());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_check());
  }

  Future<void> _check({bool userInitiated = false}) async {
    if (!_visible || _completing) return;
    if (_checking) {
      _checkPending = true;
      return;
    }
    _checking = true;
    _checkPending = false;
    var starting = userInitiated;
    try {
      final revision = _revision;
      final state = await _channel.invokeMapMethod<String, Object?>('check');
      if (!_visible || revision != _revision) return;
      _receive(state);
      final status = state?['status'];
      if (status == 'available' &&
          _stage != null &&
          _stage != _Stage.downloadFailed) {
        return;
      }
      if (status != 'available' &&
          !(userInitiated && (status == 'failed' || status == 'canceled'))) {
        return;
      }
      final code = state?['versionCode'] as int?;
      if (code == null || code <= 0) return;
      final prefs = await SharedPreferences.getInstance();
      final key = 'playUpdatePromptAt.$code';
      final now = DateTime.now().millisecondsSinceEpoch;
      final previous = prefs.getInt(key);
      if (!userInitiated &&
          previous != null &&
          now - previous < const Duration(days: 1).inMilliseconds) {
        return;
      }
      if (!_visible || revision != _revision) return;
      // Save before consent so dismissal and process death keep the cooldown.
      if (!await prefs.setInt(key, now)) return;
      if (!_visible || revision != _revision) return;
      starting = true;
      final accepted = await _channel.invokeMethod<bool>('start');
      if (!mounted) return;
      if (accepted != true) {
        _receive({'status': 'canceled'});
      } else if (_stage == null || _stage == _Stage.downloadFailed) {
        _receive({'status': 'pending'});
      }
    } catch (error) {
      debugPrint('Could not check Google Play updates: $error');
      if (starting && mounted) _receive({'status': 'failed'});
    } finally {
      _checking = false;
      if (_checkPending && _visible) unawaited(_check());
    }
  }

  void _receive(Map<Object?, Object?>? state) {
    if (!mounted) return;
    final code = state?['versionCode'] as int?;
    if (code != null &&
        code > 0 &&
        _versionCode != null &&
        code < _versionCode!) {
      return;
    }
    final newer = code != null && code > 0 && code != _versionCode;
    if (code != null && code > 0) _versionCode = code;
    final status = state?['status'];
    final next = switch (status) {
      'pending' || 'downloading' => _Stage.downloading,
      'downloaded' => _Stage.ready,
      'installing' => _Stage.installing,
      'failed' =>
        _completing || _stage == _Stage.installFailed
            ? _Stage.installFailed
            : _Stage.downloadFailed,
      _ => null,
    };
    if (!newer) {
      // Play can briefly report available before its download status catches up.
      if (status == 'available' && _stage == _Stage.downloading) return;
      final downloaded =
          _stage == _Stage.ready ||
          _stage == _Stage.installFailed ||
          _stage == _Stage.saveFailed ||
          _stage == _Stage.installing;
      if (downloaded && (next == _Stage.downloading || status == 'available')) {
        return;
      }
      if (_completing && _stage == _Stage.installing && next == _Stage.ready) {
        return;
      }
    }
    final total = state?['total'] as num? ?? 0;
    final downloaded = state?['downloaded'] as num? ?? 0;
    setState(() {
      if (status == 'failed' ||
          status == 'canceled' ||
          status == 'unavailable') {
        _completing = false;
      }
      if (newer || next != _stage) _hidden = false;
      _stage = next;
      _progress = total > 0 ? (downloaded / total).clamp(0.0, 1.0) : null;
    });
  }

  Future<void> _install() async {
    if (!_visible || _completing) return;
    setState(() {
      _completing = true;
      _stage = _Stage.installing;
    });
    var saved = false;
    try {
      await _collection!.flushLocalWrites().timeout(const Duration(seconds: 8));
      saved = true;
      if (!mounted || !_completing || _stage != _Stage.installing) return;
      if (!_visible) {
        if (mounted) {
          setState(() {
            _completing = false;
            _stage = _Stage.ready;
          });
        }
        return;
      }
      await _channel.invokeMethod<void>('complete');
    } catch (error) {
      debugPrint('Could not finish Google Play update: $error');
      if (mounted) {
        setState(() {
          _completing = false;
          _stage = saved ? _Stage.installFailed : _Stage.saveFailed;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.navigation.onChanged = null;
    _auth?.removeListener(_refresh);
    if (_supported) _channel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = _eligible && _stage != null && !_hidden;
    return Overlay.wrap(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side =
              constraints.maxWidth >= 600 &&
              constraints.maxWidth > constraints.maxHeight;
          final content = Expanded(
            child: ExcludeFocus(
              excluding: _completing,
              child: AbsorbPointer(absorbing: _completing, child: widget.child),
            ),
          );
          final card = show
              ? Material(
                  color: AppColors.brandBackground,
                  child: SafeArea(
                    top: side,
                    minimum: const EdgeInsets.all(12),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 560,
                          maxHeight: side
                              ? constraints.maxHeight - 24
                              : constraints.maxHeight * .45,
                        ),
                        child: SingleChildScrollView(child: _card(context)),
                      ),
                    ),
                  ),
                )
              : null;
          if (side) {
            return Row(
              children: [
                content,
                if (card != null)
                  SizedBox(
                    width: (constraints.maxWidth * .35).clamp(0.0, 360.0),
                    child: card,
                  ),
              ],
            );
          }
          return Column(children: [content, ?card]);
        },
      ),
    );
  }

  Widget _card(BuildContext context) {
    final downloading = _stage == _Stage.downloading;
    final installing = _stage == _Stage.installing;
    final failed =
        _stage == _Stage.downloadFailed ||
        _stage == _Stage.installFailed ||
        _stage == _Stage.saveFailed;
    final title = context.tr(switch (_stage!) {
      _Stage.downloading => 'Downloading update…',
      _Stage.ready => 'Update ready',
      _Stage.installing => 'Installing update…',
      _Stage.downloadFailed => 'Download interrupted',
      _Stage.installFailed => 'Could not install update',
      _Stage.saveFailed => 'Could not save your collection',
    });
    final detail = context.tr(switch (_stage!) {
      _Stage.downloading => 'You can keep collecting stickers.',
      _Stage.ready => 'Restart Stickr to finish updating.',
      _Stage.installing => 'Saving your collection and finishing the update.',
      _Stage.downloadFailed => 'Check your connection and try again.',
      _Stage.installFailed => 'Try restarting the app again.',
      _Stage.saveFailed =>
        'Your update is ready. Retry saving before restarting.',
    });
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.cardBorderUncollected),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                failed ? Icons.refresh_rounded : Icons.system_update_rounded,
                color: failed ? AppColors.error : AppColors.goalGold,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    title,
                    style: GoogleFonts.orbitron(
                      color: AppColors.brandCream,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (downloading)
                IconButton(
                  tooltip: context.tr('Hide update'),
                  onPressed: () => setState(() => _hidden = true),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          if (downloading || installing) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: installing ? null : _progress,
              minHeight: 4,
              color: AppColors.goalGold,
              backgroundColor: AppColors.surfaceLight,
              semanticsLabel: title,
            ),
            if (downloading && _progress != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('${(_progress! * 100).round()}%'),
                ),
              ),
          ] else ...[
            const SizedBox(height: 12),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => setState(() => _hidden = true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(context.tr('Later')),
                ),
                FilledButton.icon(
                  onPressed: () => unawaited(
                    _stage == _Stage.downloadFailed
                        ? _check(userInitiated: true)
                        : _install(),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.pitchGreenLight,
                    foregroundColor: AppColors.brandCream,
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    textStyle: GoogleFonts.orbitron(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: Icon(
                    _stage == _Stage.downloadFailed
                        ? Icons.refresh
                        : Icons.restart_alt,
                  ),
                  label: Text(
                    context.tr(
                      _stage == _Stage.downloadFailed ||
                              _stage == _Stage.saveFailed
                          ? 'Try again'
                          : 'Restart',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
