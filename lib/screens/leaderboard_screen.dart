import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/leaderboard_service.dart';

class LeaderboardScreen extends StatefulWidget {
  final int gridSize;
  const LeaderboardScreen({super.key, required this.gridSize});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late int _selectedSize;
  late Future<List<LeaderboardEntry>> _entriesFuture;

  @override
  void initState() {
    super.initState();
    _selectedSize = widget.gridSize;
    _load();
  }

  void _load() {
    setState(() => _entriesFuture = LeaderboardService.getEntries(_selectedSize));
  }

  String _fmt(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  String _date(DateTime d) => '${d.day}/${d.month}/${d.year.toString().substring(2)}';

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ThemeProvider>().config;

    return Scaffold(
      backgroundColor: cfg.bgDeep,
      appBar: AppBar(
        backgroundColor: cfg.bgDeep,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: cfg.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Leaderboard', style: TextStyle(color: cfg.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: cfg.textSecondary),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: cfg.bgCard,
                  title: Text('Clear All Scores?', style: TextStyle(color: cfg.textPrimary)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false),
                        child: Text('Cancel', style: TextStyle(color: cfg.textSecondary))),
                    TextButton(onPressed: () => Navigator.pop(context, true),
                        child: const Text('Clear', style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (ok == true) { await LeaderboardService.clearAll(); _load(); }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [3, 4, 5, 6, 7, 8].map((s) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () { _selectedSize = s; _load(); },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: _selectedSize == s ? cfg.accentOn : cfg.bgSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${s}×$s', style: TextStyle(
                      color: _selectedSize == s ? cfg.bgDeep : cfg.textPrimary,
                      fontWeight: FontWeight.w700,
                    )),
                  ),
                ),
              )).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<LeaderboardEntry>>(
              future: _entriesFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: cfg.accentOn));
                }
                final entries = snap.data ?? [];
                if (entries.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.emoji_events_outlined, color: cfg.textSecondary, size: 48),
                        const SizedBox(height: 16),
                        Text('No scores yet for ${_selectedSize}×$_selectedSize',
                            style: TextStyle(color: cfg.textSecondary)),
                        const SizedBox(height: 8),
                        Text('Beat a puzzle to set a record!',
                            style: TextStyle(color: cfg.textSecondary, fontSize: 12)),
                      ],
                    ),
                  );
                }
                final medals = ['🥇', '🥈', '🥉'];
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final e = entries[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: i == 0 ? cfg.accentOn.withOpacity(0.12) : cfg.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: i == 0 ? Border.all(color: cfg.accentOn.withOpacity(0.4)) : null,
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 36, child: Text(i < 3 ? medals[i] : '${i+1}.', style: const TextStyle(fontSize: 22))),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${e.moves} moves', style: TextStyle(
                                color: i == 0 ? cfg.accentOn : cfg.textPrimary,
                                fontWeight: FontWeight.w700, fontSize: 18,
                              )),
                              Text(_fmt(e.seconds), style: TextStyle(color: cfg.textSecondary, fontSize: 13)),
                            ]),
                          ),
                          Text(_date(e.date), style: TextStyle(color: cfg.textSecondary, fontSize: 12)),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
