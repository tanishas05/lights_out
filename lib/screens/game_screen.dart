import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../models/game_model.dart';
import '../providers/theme_provider.dart';
import '../services/sound_service.dart';
import '../services/haptic_service.dart';
import '../widgets/game_cell.dart';
import '../widgets/glow_button.dart';

class GameScreen extends StatefulWidget {
  final int gridSize;
  const GameScreen({super.key, required this.gridSize});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameModel _model;
  late ConfettiController _confetti;
  late AnimationController _solvedAnim;

  // Undo stack now stores grid snapshot + moves + elapsed so timer rewinds.
  final List<({List<List<bool>> grid, int moves, Duration elapsed})>
      _undoStack = [];

  int? _lastRow, _lastCol;
  ({int row, int col})? _hintCell;
  bool _showingHint = false;
  Timer? _uiTimer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _model = GameModel(gridSize: widget.gridSize);
    _confetti =
        ConfettiController(duration: const Duration(seconds: 3));
    _solvedAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed = _model.elapsed);
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    _solvedAnim.dispose();
    _uiTimer?.cancel();
    super.dispose();
  }

  void _onCellTap(int row, int col) {
    if (_model.isSolved) return;

    // Save full state including elapsed BEFORE the tap.
    _undoStack.add((
      grid: _model.gridSnapshot,
      moves: _model.moves,
      elapsed: _model.elapsed,
    ));

    final wasOn = _model.cellState(row, col);
    setState(() {
      _lastRow = row;
      _lastCol = col;
      _hintCell = null;
      _showingHint = false;
      _model.tap(row, col);
      _elapsed = _model.elapsed;
    });

    // Haptic on every tap.
    HapticService().tap();
    SoundService().playToggle(lightOn: !wasOn);

    if (_model.isSolved) {
      _confetti.play();
      _solvedAnim.forward();
      HapticService().win();
      SoundService().playWin();
      _showWinDialog();
    }
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    final prev = _undoStack.removeLast();
    setState(() {
      // Reconstruct model WITH the saved elapsed — timer rewinds correctly.
      _model = GameModel.fromState(
        gridSize: widget.gridSize,
        grid: prev.grid,
        moves: prev.moves,
        elapsed: prev.elapsed,
      );
      _model.resumeTimer();
      _elapsed = _model.elapsed;
      _lastRow = null;
      _lastCol = null;
      _hintCell = null;
      _showingHint = false;
    });
  }

  void _newGame() {
    setState(() {
      _model = GameModel(gridSize: widget.gridSize);
      _undoStack.clear();
      _lastRow = null;
      _lastCol = null;
      _hintCell = null;
      _showingHint = false;
      _elapsed = Duration.zero;
    });
    _solvedAnim.reset();
  }

  void _toggleHint() {
    if (_showingHint) {
      setState(() {
        _showingHint = false;
        _hintCell = null;
      });
      return;
    }
    final hint = _model.computeHint();
    // Show snackbar if no hint could be computed.
    if (hint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No hint available for this board state.'),
          backgroundColor:
              context.read<ThemeProvider>().config.bgCard,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      _hintCell = hint;
      _showingHint = true;
    });
  }

  Future<void> _showWinDialog() async {
    final seconds = _model.elapsed.inSeconds;
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _WinDialog(
        gridSize: widget.gridSize,
        moves: _model.moves,
        seconds: seconds,
        onPlayAgain: () {
          Navigator.pop(context);
          _newGame();
        },
        onMenu: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final cfg = context.watch<ThemeProvider>().config;
    final w = MediaQuery.of(context).size.width;
    final spacing = widget.gridSize > 6 ? 4.0 : 6.0;

    // Enforce a minimum cell size of 36px for touch accuracy.
    final rawCellSize =
        (w - 48.0 - spacing * (widget.gridSize - 1)) / widget.gridSize;
    final cellSize = max(36.0, rawCellSize);

    return Scaffold(
      backgroundColor: cfg.bgDeep,
      appBar: AppBar(
        backgroundColor: cfg.bgDeep,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: cfg.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('${widget.gridSize} × ${widget.gridSize}',
            style: TextStyle(
                color: cfg.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: cfg.textPrimary),
            onPressed: _newGame,
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Stat(
                          label: 'MOVES',
                          value: '${_model.moves}',
                          color: cfg.accentOn),
                      _Stat(
                          label: 'TIME',
                          value: _fmt(_elapsed),
                          color: cfg.accentPurple),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Wrap grid in SingleChildScrollView so very large grids
                // don't overflow on small screens.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _buildGrid(cellSize, spacing, cfg),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                          child: GlowButton(
                              label: 'UNDO',
                              cfg: cfg,
                              variant: GlowButtonVariant.secondary,
                              onTap: _undoStack.isNotEmpty ? _undo : null)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: GlowButton(
                              label: _showingHint ? 'HIDE' : 'HINT',
                              cfg: cfg,
                              variant: GlowButtonVariant.ghost,
                              onTap: _toggleHint)),
                      const SizedBox(width: 10),
                      Expanded(
                          child:
                              GlowButton(label: 'NEW', cfg: cfg, onTap: _newGame)),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
              colors: [
                cfg.accentOn,
                cfg.success,
                cfg.accentPurple,
                Colors.white
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(double cellSize, double spacing, ThemeConfig cfg) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
            widget.gridSize,
            (row) => Padding(
                  padding: EdgeInsets.only(
                      bottom: row < widget.gridSize - 1 ? spacing : 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                        widget.gridSize,
                        (col) => Padding(
                              padding: EdgeInsets.only(
                                  right: col < widget.gridSize - 1
                                      ? spacing
                                      : 0),
                              child: GameCell(
                                size: cellSize,
                                isOn: _model.cellState(row, col),
                                isLastTapped:
                                    _lastRow == row && _lastCol == col,
                                isHint: _hintCell != null &&
                                    _hintCell!.row == row &&
                                    _hintCell!.col == col,
                                cfg: cfg,
                                onTap: () => _onCellTap(row, col),
                              ),
                            )),
                  ),
                )),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Stat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label,
              style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2)),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Text(value,
                key: ValueKey(value),
                style: TextStyle(
                    color: color,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1)),
          ),
        ],
      );
}

class _WinDialog extends StatelessWidget {
  final int gridSize, moves, seconds;
  final VoidCallback onPlayAgain, onMenu;

  const _WinDialog({
    required this.gridSize,
    required this.moves,
    required this.seconds,
    required this.onPlayAgain,
    required this.onMenu,
  });

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final cfg = context.read<ThemeProvider>().config;
    return AlertDialog(
      backgroundColor: cfg.bgCard,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('🎉 Solved!',
          style: TextStyle(
              color: cfg.success,
              fontSize: 26,
              fontWeight: FontWeight.w800)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${gridSize}×$gridSize puzzle',
              style: TextStyle(color: cfg.textSecondary)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _Badge(
                  label: 'MOVES',
                  value: '$moves',
                  color: cfg.accentOn),
              _Badge(
                  label: 'TIME',
                  value: _fmt(seconds),
                  color: cfg.accentPurple),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: onMenu,
            child: Text('MENU',
                style: TextStyle(color: cfg.textSecondary))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: cfg.accentOn,
              foregroundColor: cfg.bgDeep),
          onPressed: onPlayAgain,
          child: const Text('AGAIN'),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Badge(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label,
              style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600)),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.w800)),
        ],
      );
}
