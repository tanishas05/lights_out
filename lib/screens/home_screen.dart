import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/glow_button.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ThemeProvider>().config;
    return Scaffold(
      backgroundColor: cfg.bgDeep,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 56),
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, child) => Opacity(opacity: _pulseAnim.value, child: child),
                child: _MiniGrid(cfg: cfg),
              ),
              const SizedBox(height: 20),
              Text('LIGHTS\nOUT', style: TextStyle(
                fontSize: 56, fontWeight: FontWeight.w900,
                color: cfg.textPrimary, height: 0.9, letterSpacing: -2,
              )),
              const SizedBox(height: 12),
              Text('Toggle the grid.\nExtinguish the light.',
                  style: TextStyle(color: cfg.textSecondary, fontSize: 15, height: 1.6)),
              const Spacer(),
              GlowButton(label: 'PLAY', cfg: cfg, onTap: () => _showGridPicker(context, cfg)),
              const SizedBox(height: 14),
              GlowButton(
                label: 'HOW TO PLAY', cfg: cfg, variant: GlowButtonVariant.secondary,
                onTap: () => _showHowToPlay(context, cfg),
              ),
              const SizedBox(height: 14),
              GlowButton(
                label: 'SETTINGS', cfg: cfg, variant: GlowButtonVariant.ghost,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
              const SizedBox(height: 52),
            ],
          ),
        ),
      ),
    );
  }

  void _showGridPicker(BuildContext context, ThemeConfig cfg) {
    showModalBottomSheet(
      context: context,
      backgroundColor: cfg.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _GridPicker(
        cfg: cfg,
        onSelected: (size) {
          Navigator.pop(context);
          Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(gridSize: size)));
        },
      ),
    );
  }

  void _showHowToPlay(BuildContext context, ThemeConfig cfg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cfg.bgCard,
        title: Text('How to Play',
            style: TextStyle(color: cfg.textPrimary, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Step(icon: Icons.touch_app, text: 'Tap a cell to toggle it and its neighbors.', cfg: cfg),
            const SizedBox(height: 10),
            _Step(icon: Icons.lightbulb_outline, text: 'Yellow = ON.  Dark = OFF.', cfg: cfg),
            const SizedBox(height: 10),
            _Step(icon: Icons.check_circle_outline, text: 'Turn ALL lights off to win!', cfg: cfg),
            const SizedBox(height: 10),
            _Step(icon: Icons.tips_and_updates_outlined, text: 'Tap HINT to reveal the best next move.', cfg: cfg),
            const SizedBox(height: 10),
            _Step(icon: Icons.grid_4x4, text: 'Choose grid sizes from 2×2 up to 10×10.', cfg: cfg),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('GOT IT', style: TextStyle(color: cfg.accentOn)),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final IconData icon;
  final String text;
  final ThemeConfig cfg;
  const _Step({required this.icon, required this.text, required this.cfg});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: cfg.accentOn, size: 18),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: TextStyle(color: cfg.textPrimary))),
    ],
  );
}

class _MiniGrid extends StatefulWidget {
  final ThemeConfig cfg;
  const _MiniGrid({required this.cfg});
  @override
  State<_MiniGrid> createState() => _MiniGridState();
}

class _MiniGridState extends State<_MiniGrid> {
  List<bool> _cells = [true, false, true, false, true, false, true, false, true];

  @override
  void initState() {
    super.initState();
    _loop();
  }

  void _loop() async {
    while (mounted) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) break;
      setState(() => _cells = _cells.map((c) => !c).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.cfg;
    return SizedBox(
      width: 60, height: 60,
      child: GridView.count(
        crossAxisCount: 3,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 3, crossAxisSpacing: 3,
        children: _cells.map((on) => AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          decoration: BoxDecoration(
            color: on ? cfg.accentOn : cfg.accentOff,
            borderRadius: BorderRadius.circular(2),
            boxShadow: on ? [BoxShadow(color: cfg.accentGlow.withOpacity(0.7), blurRadius: 6)] : null,
          ),
        )).toList(),
      ),
    );
  }
}

class _GridPicker extends StatefulWidget {
  final ValueChanged<int> onSelected;
  final ThemeConfig cfg;
  const _GridPicker({required this.onSelected, required this.cfg});
  @override
  State<_GridPicker> createState() => _GridPickerState();
}

class _GridPickerState extends State<_GridPicker> {
  int _size = 5;

  @override
  Widget build(BuildContext context) {
    final cfg = widget.cfg;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose Grid Size',
              style: TextStyle(color: cfg.textPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10, runSpacing: 10,
            children: [3, 4, 5, 6, 7, 8].map((s) => GestureDetector(
              onTap: () => setState(() => _size = s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: _size == s ? cfg.accentOn : cfg.bgSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('${s}×$s', style: TextStyle(
                  color: _size == s ? cfg.bgDeep : cfg.textPrimary,
                  fontWeight: FontWeight.w700,
                )),
              ),
            )).toList(),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Text('Custom: ', style: TextStyle(color: cfg.textSecondary)),
            Text('$_size × $_size',
                style: TextStyle(color: cfg.accentOn, fontWeight: FontWeight.w700, fontSize: 18)),
          ]),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: cfg.accentOn,
              thumbColor: cfg.accentOn,
              inactiveTrackColor: cfg.bgSurface,
              overlayColor: cfg.accentOn.withOpacity(0.2),
            ),
            child: Slider(
              value: _size.toDouble(), min: 2, max: 10, divisions: 8,
              onChanged: (v) => setState(() => _size = v.round()),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: cfg.accentOn, foregroundColor: cfg.bgDeep),
              onPressed: () => widget.onSelected(_size),
              child: Text('START $_size×$_size'),
            ),
          ),
        ],
      ),
    );
  }
}