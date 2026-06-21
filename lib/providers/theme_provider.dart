import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum GameTheme { classic, neon, pastel, midnight }

class ThemeConfig {
  final String name;
  final String emoji;
  final Color bgDeep, bgCard, bgSurface;
  final Color accentOn, accentOff, accentGlow, accentPurple;
  final Color textPrimary, textSecondary, success;

  const ThemeConfig({
    required this.name,
    required this.emoji,
    required this.bgDeep,
    required this.bgCard,
    required this.bgSurface,
    required this.accentOn,
    required this.accentOff,
    required this.accentGlow,
    required this.accentPurple,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
  });
}

const Map<GameTheme, ThemeConfig> kThemes = {
  GameTheme.classic: ThemeConfig(
    name: 'Classic', emoji: '⭐',
    bgDeep: Color(0xFF0A0A0F), bgCard: Color(0xFF13131A), bgSurface: Color(0xFF1C1C27),
    accentOn: Color(0xFFFFE566), accentOff: Color(0xFF1E1E2E), accentGlow: Color(0xFFFFD700),
    accentPurple: Color(0xFF7C5CBF), textPrimary: Color(0xFFF2F2F2),
    textSecondary: Color(0xFF888899), success: Color(0xFF4ADE80),
  ),
  GameTheme.neon: ThemeConfig(
    name: 'Neon', emoji: '⚡',
    bgDeep: Color(0xFF050510), bgCard: Color(0xFF0D0D20), bgSurface: Color(0xFF141430),
    accentOn: Color(0xFF00FF88), accentOff: Color(0xFF0A0A20), accentGlow: Color(0xFF00FF88),
    accentPurple: Color(0xFFFF00FF), textPrimary: Color(0xFFE0FFE0),
    textSecondary: Color(0xFF558855), success: Color(0xFF00FF88),
  ),
  GameTheme.pastel: ThemeConfig(
    name: 'Pastel', emoji: '🌸',
    bgDeep: Color(0xFFF8F0F8), bgCard: Color(0xFFEDE0F0), bgSurface: Color(0xFFE0D0E8),
    accentOn: Color(0xFFFF85A1), accentOff: Color(0xFFD4B8E0), accentGlow: Color(0xFFFF85A1),
    accentPurple: Color(0xFF9B5DE5), textPrimary: Color(0xFF2D1B3D),
    textSecondary: Color(0xFF8B6A9B), success: Color(0xFF06D6A0),
  ),
  GameTheme.midnight: ThemeConfig(
    name: 'Midnight', emoji: '🌙',
    bgDeep: Color(0xFF0D1117), bgCard: Color(0xFF161B22), bgSurface: Color(0xFF21262D),
    accentOn: Color(0xFF58A6FF), accentOff: Color(0xFF1C2128), accentGlow: Color(0xFF58A6FF),
    accentPurple: Color(0xFFBC8CFF), textPrimary: Color(0xFFF0F6FC),
    textSecondary: Color(0xFF8B949E), success: Color(0xFF3FB950),
  ),
};

class ThemeProvider extends ChangeNotifier {
  GameTheme _current = GameTheme.classic;
  GameTheme get current => _current;
  ThemeConfig get config => kThemes[_current]!;

  ThemeProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final idx = prefs.getInt('theme') ?? 0;
    _current = GameTheme.values[idx.clamp(0, GameTheme.values.length - 1)];
    notifyListeners();
  }

  Future<void> setTheme(GameTheme theme) async {
    _current = theme;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme', theme.index);
  }
}
