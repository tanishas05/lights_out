import 'package:flutter/material.dart';
import '../providers/theme_provider.dart';

enum GlowButtonVariant { primary, secondary, ghost }

class GlowButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final GlowButtonVariant variant;
  final ThemeConfig cfg;

  const GlowButton({
    super.key,
    required this.label,
    required this.cfg,
    this.onTap,
    this.variant = GlowButtonVariant.primary,
  });

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _bg {
    final c = widget.cfg;
    if (widget.onTap == null) return c.bgSurface.withOpacity(0.4);
    return switch (widget.variant) {
      GlowButtonVariant.primary => c.accentOn,
      GlowButtonVariant.secondary => c.bgSurface,
      GlowButtonVariant.ghost => Colors.transparent,
    };
  }

  Color get _fg {
    final c = widget.cfg;
    if (widget.onTap == null) return c.textSecondary;
    return switch (widget.variant) {
      GlowButtonVariant.primary => c.bgDeep,
      GlowButtonVariant.secondary => c.textPrimary,
      GlowButtonVariant.ghost => c.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cfg;
    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => _ctrl.forward() : null,
      onTapUp: widget.onTap != null ? (_) { _ctrl.reverse(); widget.onTap!(); } : null,
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(12),
            border: widget.variant != GlowButtonVariant.primary
                ? Border.all(color: c.bgSurface)
                : null,
            boxShadow: widget.variant == GlowButtonVariant.primary && widget.onTap != null
                ? [BoxShadow(color: c.accentGlow.withOpacity(0.35), blurRadius: 16)]
                : null,
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(color: _fg, fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 1.2),
          ),
        ),
      ),
    );
  }
}
