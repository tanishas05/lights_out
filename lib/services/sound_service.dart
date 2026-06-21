import 'package:audioplayers/audioplayers.dart';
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
      final url = lightOn
          ? 'https://www.soundjay.com/buttons/sounds/button-09.mp3'
          : 'https://www.soundjay.com/buttons/sounds/button-10.mp3';
      await _player.play(UrlSource(url), volume: 0.5);
    } catch (_) {}
  }

  Future<void> playWin() async {
    if (!_enabled) return;
    try {
      await _player.play(
        UrlSource('https://www.soundjay.com/misc/sounds/bell-ringing-05.mp3'),
        volume: 0.6,
      );
    } catch (_) {}
  }
}
