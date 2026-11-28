import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'settings_service.dart';

enum Sfx { tap, pop, correct, wrong, star, success, whoosh, magic }

/// Sound effects, xylophone/bell notes and background music.
/// Every sound is a local asset; nothing streams from the internet.
class AudioService extends GetxService with WidgetsBindingObserver {
  static AudioService get to => Get.find();

  final Map<Sfx, AudioPool> _sfx = {};
  final Map<int, AudioPool> _notes = {};
  final AudioPlayer _music = AudioPlayer(playerId: 'music');
  String? _musicAsset;
  bool _musicWanted = false;

  static const noteFiles = ['note_c4', 'note_d4', 'note_e4', 'note_f4', 'note_g4', 'note_a4', 'note_b4', 'note_c5'];

  Future<AudioService> init() async {
    WidgetsBinding.instance.addObserver(this);
    try {
      await AudioPlayer.global.setAudioContext(AudioContextConfig(
        focus: AudioContextConfigFocus.mixWithOthers,
        respectSilence: false,
      ).build());
      for (final s in Sfx.values) {
        _sfx[s] = await AudioPool.createFromAsset(path: 'audio/${s.name}.wav', maxPlayers: 3, playerMode: PlayerMode.lowLatency);
      }
      for (var i = 0; i < noteFiles.length; i++) {
        _notes[i] = await AudioPool.createFromAsset(path: 'audio/${noteFiles[i]}.wav', maxPlayers: 3, playerMode: PlayerMode.lowLatency);
      }
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(0.28);
    } catch (e) {
      debugPrint('Audio init failed: $e');
    }
    ever(SettingsService.to.music, (on) => on ? _resumeMusic() : _safe(_music.pause));
    return this;
  }

  /// Audio must never crash a game (missing plugin, busy audio focus...).
  Future<void> _safe(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      debugPrint('Audio: $e');
    }
  }

  void play(Sfx s, {double volume = 0.9}) {
    if (!SettingsService.to.sfx.value) return;
    final pool = _sfx[s];
    if (pool != null) _safe(() => pool.start(volume: volume));
  }

  void note(int index) {
    final pool = _notes[index.clamp(0, noteFiles.length - 1)];
    if (pool != null) _safe(() => pool.start(volume: 1));
  }

  /// Start (or switch) the looping background track for the current theme.
  Future<void> playMusic(String asset) async {
    _musicWanted = true;
    if (_musicAsset == asset && _music.state == PlayerState.playing) return;
    _musicAsset = asset;
    if (!SettingsService.to.music.value) return;
    try {
      await _music.stop();
      await _music.play(AssetSource(asset));
    } catch (e) {
      debugPrint('Music failed: $e');
    }
  }

  /// Games with their own sounds (music planet, stories) pause the track.
  Future<void> pauseMusic() async {
    _musicWanted = false;
    await _safe(_music.pause);
  }

  Future<void> resumeMusic() async {
    _musicWanted = true;
    await _resumeMusic();
  }

  Future<void> _resumeMusic() async {
    if (!_musicWanted || !SettingsService.to.music.value || _musicAsset == null) return;
    try {
      if (_music.state == PlayerState.paused) {
        await _music.resume();
      } else if (_music.state != PlayerState.playing) {
        await _music.play(AssetSource(_musicAsset!));
      }
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resumeMusic();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _safe(_music.pause);
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _safe(_music.dispose);
    for (final p in [..._sfx.values, ..._notes.values]) {
      p.dispose();
    }
    super.onClose();
  }
}
