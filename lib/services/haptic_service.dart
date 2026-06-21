import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HapticService {
  static final HapticService _instance = HapticService._();
  factory HapticService() => _instance;
  HapticService._();

  bool _enabled = true;
  bool get enabled => _enabled;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool('vibration') ?? true;
  }

  Future<void> setEnabled(bool val) async {
    _enabled = val;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration', val);
  }

  Future<void> tap() async {
    if (!_enabled) return;
    await HapticFeedback.lightImpact();
  }

  Future<void> win() async {
    if (!_enabled) return;
    await HapticFeedback.heavyImpact();
  }
}
