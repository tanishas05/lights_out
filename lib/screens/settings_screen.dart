import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final cfg = themeProvider.config;

    return Scaffold(
      backgroundColor: cfg.bgDeep,
      appBar: AppBar(
        backgroundColor: cfg.bgDeep,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: cfg.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Settings',
            style: TextStyle(color: cfg.textPrimary, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel(label: 'THEME', cfg: cfg),
            ...GameTheme.values.map((t) {
              final tc = kThemes[t]!;
              final selected = themeProvider.current == t;
              return GestureDetector(
                onTap: () => themeProvider.setTheme(t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selected ? tc.accentOn.withOpacity(0.12) : cfg.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: selected ? tc.accentOn : Colors.transparent, width: 2),
                  ),
                  child: Row(
                    children: [
                      Text(tc.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 14),
                      Expanded(child: Text(tc.name, style: TextStyle(
                          color: selected ? tc.accentOn : cfg.textPrimary,
                          fontWeight: FontWeight.w700, fontSize: 16))),
                      Row(
                        children: [tc.bgDeep, tc.accentOn, tc.accentPurple]
                            .map((c) => Container(
                                  width: 16, height: 16,
                                  margin: const EdgeInsets.only(left: 4),
                                  decoration: BoxDecoration(
                                    color: c, shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white24, width: 0.5),
                                  ),
                                ))
                            .toList(),
                      ),
                      if (selected)
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Icon(Icons.check_circle, color: tc.accentOn, size: 20),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final ThemeConfig cfg;
  const _SectionLabel({required this.label, required this.cfg});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(label, style: TextStyle(
            color: cfg.textSecondary, fontSize: 11,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
      );
}