import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundService {
  static final SoundService _instance = SoundService._();
  factory SoundService() => _instance;
  SoundService._();

  bool _enabled = true;
  bool get enabled => _enabled;

  final AudioPlayer _player = AudioPlayer();

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool('sound') ?? true;
  }

  Future<void> setEnabled(bool val) async {
    _enabled = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound', val);
  }

  Future<void> playToggle({bool lightOn = true}) async {
    if (!_enabled) return;
    try {
      // Bundled assets — no internet required.
      await _player.play(
        AssetSource(lightOn ? 'sounds/button_on.mp3' : 'sounds/button_off.mp3'),
        volume: 0.5,
      );
    } catch (e) {
      debugPrint('[SoundService] playToggle failed: $e');
    }
  }

  Future<void> playWin() async {
    if (!_enabled) return;
    try {
      await _player.play(AssetSource('sounds/win.mp3'), volume: 0.6);
    } catch (e) {
      debugPrint('[SoundService] playWin failed: $e');
    }
  }
}
