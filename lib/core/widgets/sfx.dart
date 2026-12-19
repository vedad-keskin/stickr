import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Preloaded low-latency sound effects from `assets/sounds/`. Uses Android's
/// SoundPool (`PlayerMode.lowLatency`) so cues stay tight to animations. Errors
/// are swallowed so a missing or unsupported audio backend just means silence.
class Sfx {
  Sfx._(List<String> names, {int voices = 2}) {
    final context = AudioContext(
      android: const AudioContextAndroid(
        contentType: AndroidContentType.sonification,
        usageType: AndroidUsageType.game,
        audioFocus: AndroidAudioFocus.none,
      ),
      // Ambient honors the silent switch and mixes with the user's music.
      iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
    );
    for (final name in names) {
      final future = _createRing(name, voices, context);
      _rings[name] = future;
      _quietly(() async {
        final ring = await future;
        if (_disposed) {
          await ring.dispose();
        } else {
          _ready[name] = ring;
        }
      });
    }
  }

  /// Widget tests have no audio plugin.
  @visibleForTesting
  static bool enabled = true;

  static Sfx? create(List<String> names, {int voices = 2}) =>
      enabled ? Sfx._(names, voices: voices) : null;

  final _rings = <String, Future<_VoiceRing>>{};
  final _ready = <String, _VoiceRing>{};
  var _disposed = false;

  static Future<_VoiceRing> _createRing(
    String name,
    int voices,
    AudioContext context,
  ) async {
    final source = AssetSource('sounds/$name.mp3');
    final players = <AudioPlayer>[];
    for (var i = 0; i < voices; i++) {
      final player = AudioPlayer();
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setAudioContext(context);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(source);
      players.add(player);
    }
    return _VoiceRing(players);
  }

  /// Plays [name] immediately if preloaded. If still initializing, waits
  /// briefly (up to [maxDelay]) and skips rather than playing out of sync.
  void play(
    String name, {
    double volume = 1,
    Duration maxDelay = const Duration(milliseconds: 120),
  }) {
    if (_disposed) return;
    final ready = _ready[name];
    if (ready != null) {
      _quietly(() => ready.play(volume));
      return;
    }
    final pending = _rings[name];
    if (pending == null) return;
    _quietly(() async {
      final ring = await pending.timeout(maxDelay);
      if (!_disposed) await ring.play(volume);
    });
  }

  void dispose() {
    _disposed = true;
    for (final ring in _ready.values) {
      _quietly(ring.dispose);
    }
    _ready.clear();
  }

  static void _quietly(Future<void> Function() action) {
    unawaited(action().catchError((Object _) {}));
  }
}

class _VoiceRing {
  _VoiceRing(this.players) : _used = List<bool>.filled(players.length, false);

  final List<AudioPlayer> players;
  final List<bool> _used;
  var _next = 0;

  Future<void> play(double volume) async {
    final i = _next;
    _next = (_next + 1) % players.length;
    final player = players[i];
    if (_used[i]) {
      await player.stop();
    } else {
      _used[i] = true;
    }
    await player.setVolume(volume);
    await player.resume();
  }

  Future<void> dispose() => Future.wait(players.map((p) => p.dispose()));
}
