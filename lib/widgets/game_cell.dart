import 'package:flutter/material.dart';
import '../providers/theme_provider.dart';

class GameCell extends StatelessWidget {
  final double size;
  final bool isOn, isLastTapped, isHint;
  final ThemeConfig cfg;
  final VoidCallback onTap;

  const GameCell({
    super.key,
    required this.size,
    required this.isOn,
    required this.isLastTapped,
    required this.isHint,
    required this.cfg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = size > 40 ? 10.0 : 6.0;

    Color borderColor = Colors.transparent;
    double borderWidth = 2;
    if (isHint) {
      borderColor = Colors.orangeAccent;
      borderWidth = 3;
    } else if (isLastTapped) {
      borderColor = cfg.accentPurple;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isOn ? cfg.accentOn : cfg.accentOff,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: isHint
              ? [BoxShadow(color: Colors.orangeAccent.withOpacity(0.7), blurRadius: 16, spreadRadius: 2)]
              : isOn
                  ? [
                      BoxShadow(color: cfg.accentGlow.withOpacity(0.55), blurRadius: 12, spreadRadius: 1),
                      BoxShadow(color: cfg.accentGlow.withOpacity(0.25), blurRadius: 24, spreadRadius: 4),
                    ]
                  : [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: isHint
            ? Center(child: Icon(Icons.lightbulb_outline, color: Colors.orangeAccent.withOpacity(0.8), size: size * 0.4))
            : isOn
                ? Center(child: Container(
                    width: size * 0.3, height: size * 0.3,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), shape: BoxShape.circle),
                  ))
                : null,
      ),
    );
  }
}
