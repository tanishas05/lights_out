import 'dart:math';

class GameModel {
  final int gridSize;
  late List<List<bool>> _grid;
  int moves = 0;
  bool _isSolved = false;
  final Stopwatch _stopwatch = Stopwatch();

  GameModel({required this.gridSize}) {
    _initGrid();
    _scramble();
  }

  GameModel.fromState({
    required this.gridSize,
    required List<List<bool>> grid,
    required this.moves,
  }) {
    _grid = List.generate(gridSize, (r) => List.generate(gridSize, (c) => grid[r][c]));
    _checkSolved();
  }

  void _initGrid() {
    _grid = List.generate(gridSize, (_) => List.generate(gridSize, (_) => false));
  }

  void _scramble() {
    final rng = Random();
    final count = gridSize * gridSize * 2 + rng.nextInt(gridSize * 3);
    for (int i = 0; i < count; i++) {
      _toggle(rng.nextInt(gridSize), rng.nextInt(gridSize));
    }
    if (isSolved) _scramble();
    moves = 0;
    _isSolved = false;
  }

  void _toggle(int row, int col) {
    for (final n in [[row, col], [row-1, col], [row+1, col], [row, col-1], [row, col+1]]) {
      final r = n[0], c = n[1];
      if (r >= 0 && r < gridSize && c >= 0 && c < gridSize) {
        _grid[r][c] = !_grid[r][c];
      }
    }
  }

  void tap(int row, int col) {
    if (!_stopwatch.isRunning) _stopwatch.start();
    _toggle(row, col);
    moves++;
    _checkSolved();
    if (_isSolved) _stopwatch.stop();
  }

  void _checkSolved() {
    _isSolved = _grid.every((row) => row.every((cell) => !cell));
  }

  void startTimer() => _stopwatch.start();

  void reset() {
    _stopwatch
      ..stop()
      ..reset();
    _initGrid();
    _scramble();
  }

  bool get isSolved => _isSolved;
  Duration get elapsed => _stopwatch.elapsed;
  bool cellState(int row, int col) => _grid[row][col];

  List<List<bool>> get gridSnapshot =>
      List.generate(gridSize, (r) => List.generate(gridSize, (c) => _grid[r][c]));

  ({int row, int col})? computeHint() {
    final n = gridSize;
    final total = n * n;

    final matrix = List.generate(total, (i) => List.generate(total + 1, (_) => 0));

    for (int r = 0; r < n; r++) {
      for (int c = 0; c < n; c++) {
        final cellIdx = r * n + c;
        for (final nb in [[r, c], [r-1, c], [r+1, c], [r, c-1], [r, c+1]]) {
          final nr = nb[0], nc = nb[1];
          if (nr >= 0 && nr < n && nc >= 0 && nc < n) {
            matrix[nr * n + nc][cellIdx] = 1;
          }
        }
        matrix[cellIdx][total] = _grid[r][c] ? 1 : 0;
      }
    }

    final pivotRow = List.filled(total, -1);
    int col = 0, row = 0;
    while (row < total && col < total) {
      int pivot = -1;
      for (int r = row; r < total; r++) {
        if (matrix[r][col] == 1) { pivot = r; break; }
      }
      if (pivot == -1) { col++; continue; }
      final tmp = matrix[row]; matrix[row] = matrix[pivot]; matrix[pivot] = tmp;
      pivotRow[col] = row;
      for (int r = 0; r < total; r++) {
        if (r != row && matrix[r][col] == 1) {
          for (int c2 = col; c2 <= total; c2++) matrix[r][c2] ^= matrix[row][c2];
        }
      }
      row++; col++;
    }

    final solution = List.filled(total, 0);
    for (int c2 = total - 1; c2 >= 0; c2--) {
      final pr = pivotRow[c2];
      if (pr == -1) continue;
      solution[c2] = matrix[pr][total];
      for (int c3 = c2 + 1; c3 < total; c3++) {
        if (matrix[pr][c3] == 1) solution[c2] ^= solution[c3];
      }
      solution[c2] &= 1;
    }

    for (int i = 0; i < total; i++) {
      if (solution[i] == 1) return (row: i ~/ n, col: i % n);
    }
    return null;
  }
}
