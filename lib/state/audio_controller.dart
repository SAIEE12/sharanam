import 'dart:async';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'settings_provider.dart';

class AudioController with WidgetsBindingObserver {
  AudioController(this._ref) {
    WidgetsBinding.instance.addObserver(this);
    _initSession();
  }

  final Ref _ref;
  final AudioPlayer _playerA = AudioPlayer();
  final AudioPlayer _playerB = AudioPlayer();
  bool _usingA = true;
  String? _currentTrack;
  bool _wasPlayingBeforePause = false;
  Timer? _fadeTimer;

  AudioPlayer get _activePlayer => _usingA ? _playerA : _playerB;
  AudioPlayer get _inactivePlayer => _usingA ? _playerB : _playerA;

  Future<void> _initSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {
      // Ignore audio session init errors in headless/test environments.
    }
  }

  Future<void> playTrack(String assetPath, {bool forceRestart = false}) async {
    final settings = _ref.read(settingsProvider);
    if (!settings.musicEnabled) {
      _currentTrack = assetPath;
      return;
    }
    if (_currentTrack == assetPath && !forceRestart && _activePlayer.playing) {
      return;
    }

    final previousPlayer = _activePlayer;
    final nextPlayer = _inactivePlayer;
    final hadPrevious = _currentTrack != null && previousPlayer.playing;
    _currentTrack = assetPath;
    _usingA = !_usingA;

    try {
      await nextPlayer.setAsset('assets/$assetPath');
      await nextPlayer.setLoopMode(LoopMode.one);
      final targetVol = settings.volume;

      if (hadPrevious) {
        await nextPlayer.setVolume(0.0);
        unawaited(nextPlayer.play());
        _crossfade(from: previousPlayer, to: nextPlayer, targetVolume: targetVol);
      } else {
        await nextPlayer.setVolume(targetVol);
        unawaited(nextPlayer.play());
      }
    } catch (_) {
      // Gracefully ignore missing/unplayable audio assets.
    }
  }

  void _crossfade({
    required AudioPlayer from,
    required AudioPlayer to,
    required double targetVolume,
  }) {
    _fadeTimer?.cancel();
    const steps = 15;
    const stepDuration = Duration(milliseconds: 100); // 1.5s total
    var currentStep = 0;

    _fadeTimer = Timer.periodic(stepDuration, (timer) {
      currentStep++;
      final progress = (currentStep / steps).clamp(0.0, 1.0);
      to.setVolume(targetVolume * progress);
      from.setVolume(targetVolume * (1.0 - progress));
      if (currentStep >= steps) {
        timer.cancel();
        from.pause();
      }
    });
  }

  Future<void> setEnabled(bool enabled) async {
    _ref.read(settingsProvider.notifier).setMusicEnabled(enabled);
    if (enabled) {
      final track = _currentTrack ?? 'audio/home.mp3';
      await playTrack(track, forceRestart: true);
    } else {
      _fadeTimer?.cancel();
      await _playerA.pause();
      await _playerB.pause();
    }
  }

  Future<void> setVolume(double volume) async {
    _ref.read(settingsProvider.notifier).setVolume(volume);
    if (_ref.read(settingsProvider).musicEnabled) {
      await _activePlayer.setVolume(volume);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _wasPlayingBeforePause = _activePlayer.playing;
      if (_wasPlayingBeforePause) {
        _activePlayer.pause();
      }
    } else if (state == AppLifecycleState.resumed) {
      final enabled = _ref.read(settingsProvider).musicEnabled;
      if (_wasPlayingBeforePause && enabled) {
        _activePlayer.play();
      }
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fadeTimer?.cancel();
    _playerA.dispose();
    _playerB.dispose();
  }
}

final audioControllerProvider = Provider<AudioController>((ref) {
  final controller = AudioController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});
