import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

import 'settings_service.dart';

/// Spoken instructions so children who can't read yet can play alone.
/// Uses the device's built-in voice (works offline once installed).
class TtsService extends GetxService {
  static TtsService get to => Get.find();

  final FlutterTts _tts = FlutterTts();
  final speaking = false.obs;

  /// Character range of the word currently spoken (for read-along).
  final wordStart = (-1).obs;
  final wordEnd = (-1).obs;

  static const _cheers = ['Great job!', 'Awesome!', 'You did it!', 'Super!', 'Wonderful!', 'Fantastic!', 'Hooray!'];
  static const _tryAgain = ['Try again!', 'Almost! Try again.', 'Oops! Have another go.', 'Hmm, try another one!'];
  final _rnd = math.Random();

  Future<TtsService> init() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          [IosTextToSpeechAudioCategoryOptions.mixWithOthers, IosTextToSpeechAudioCategoryOptions.duckOthers],
          IosTextToSpeechAudioMode.defaultMode,
        );
      }
      await _applyVoice(SettingsService.to.accent.value);
      _tts.setStartHandler(() => speaking.value = true);
      _tts.setCompletionHandler(_done);
      _tts.setCancelHandler(_done);
      _tts.setErrorHandler((_) => _done());
      _tts.setProgressHandler((text, start, end, word) {
        wordStart.value = start;
        wordEnd.value = end;
      });
    } catch (e) {
      debugPrint('TTS init failed: $e');
    }
    ever(SettingsService.to.accent, _applyVoice);
    return this;
  }

  void _done() {
    speaking.value = false;
    wordStart.value = -1;
    wordEnd.value = -1;
  }

  Future<void> _applyVoice(String lang) async {
    try {
      await _tts.setLanguage(lang);
      // Slightly slow and bright: friendlier for young children.
      await _tts.setSpeechRate(defaultTargetPlatform == TargetPlatform.iOS ? 0.42 : 0.82);
      await _tts.setPitch(1.12);
      await _tts.setVolume(1.0);
    } catch (_) {}
  }

  Future<void> say(String text, {bool interrupt = true}) async {
    if (!SettingsService.to.voice.value || text.trim().isEmpty) return;
    try {
      if (interrupt) await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    _done();
  }

  void cheer([String? extra]) => say(extra == null ? _pick(_cheers) : '${_pick(_cheers)} $extra');
  void tryAgain() => say(_pick(_tryAgain));
  String _pick(List<String> l) => l[_rnd.nextInt(l.length)];

  @override
  void onClose() {
    _tts.stop();
    super.onClose();
  }
}
