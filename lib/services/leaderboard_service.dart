import 'package:shared_preferences/shared_preferences.dart';

class LeaderboardEntry {
  final int gridSize, moves, seconds;
  final DateTime date;

  LeaderboardEntry({
    required this.gridSize,
    required this.moves,
    required this.seconds,
    required this.date,
  });

  String toStorage() => '$moves|$seconds|${date.millisecondsSinceEpoch}';

  static LeaderboardEntry fromStorage(int gridSize, String s) {
    final p = s.split('|');
    return LeaderboardEntry(
      gridSize: gridSize,
      moves: int.parse(p[0]),
      seconds: int.parse(p[1]),
      date: DateTime.fromMillisecondsSinceEpoch(int.parse(p[2])),
    );
  }
}

class LeaderboardService {
  static String _key(int size) => 'lb_$size';

  static Future<List<LeaderboardEntry>> getEntries(int gridSize) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key(gridSize)) ?? [];
    return raw.map((s) => LeaderboardEntry.fromStorage(gridSize, s)).toList()
      ..sort((a, b) => a.moves != b.moves ? a.moves.compareTo(b.moves) : a.seconds.compareTo(b.seconds));
  }

  static Future<bool> saveEntry({required int gridSize, required int moves, required int seconds}) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getEntries(gridSize);
    final entry = LeaderboardEntry(gridSize: gridSize, moves: moves, seconds: seconds, date: DateTime.now());
    existing.add(entry);
    existing.sort((a, b) => a.moves != b.moves ? a.moves.compareTo(b.moves) : a.seconds.compareTo(b.seconds));
    final top5 = existing.take(5).toList();
    await prefs.setStringList(_key(gridSize), top5.map((e) => e.toStorage()).toList());
    return top5.isNotEmpty && top5.first.date == entry.date;
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys().where((k) => k.startsWith('lb_'))) {
      await prefs.remove(k);
    }
  }
}
