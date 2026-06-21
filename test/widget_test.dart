import 'package:flutter_test/flutter_test.dart';
import 'package:lights_out/models/game_model.dart';

void main() {
  group('GameModel — scramble', () {
    test('new game starts unsolved', () {
      final model = GameModel(gridSize: 5);
      expect(model.isSolved, isFalse);
    });

    test('new game starts with 0 moves', () {
      final model = GameModel(gridSize: 5);
      expect(model.moves, 0);
    });
  });

  group('GameModel — tap', () {
    test('tap increments move count', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      grid[0][0] = true; // make it unsolved
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      model.tap(0, 0);
      expect(model.moves, 1);
    });

    test('tap toggles cross pattern — center cell', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      grid[0][0] = true;
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      model.tap(1, 1); // center tap
      expect(model.cellState(1, 1), isTrue);  // center toggled
      expect(model.cellState(0, 1), isTrue);  // above toggled
      expect(model.cellState(2, 1), isTrue);  // below toggled
      expect(model.cellState(1, 0), isTrue);  // left toggled
      expect(model.cellState(1, 2), isTrue);  // right toggled
      expect(model.cellState(0, 0), isTrue);  // corner NOT toggled by tap — still on from init
      expect(model.cellState(2, 2), isFalse); // far corner untouched
    });

    test('tap on corner only affects 3 cells', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      grid[0][0] = true;
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      model.tap(0, 0); // top-left corner
      // Should toggle (0,0), (1,0), (0,1) — no out-of-bounds
      expect(model.cellState(0, 0), isFalse); // was true, now off
      expect(model.cellState(1, 0), isTrue);
      expect(model.cellState(0, 1), isTrue);
      expect(model.cellState(1, 1), isFalse); // diagonals untouched
    });
  });

  group('GameModel — solved detection', () {
    test('all OFF grid is solved', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      expect(model.isSolved, isTrue);
    });

    test('grid with one ON cell is not solved', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      grid[2][2] = true;
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      expect(model.isSolved, isFalse);
    });
  });

  group('GameModel — elapsed / fromState', () {
    test('fromState restores elapsed time', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      grid[0][0] = true;
      const restored = Duration(seconds: 42);
      final model = GameModel.fromState(
          gridSize: 3, grid: grid, moves: 7, elapsed: restored);
      // Before timer resumes, elapsed should equal the offset.
      expect(model.elapsed.inSeconds, restored.inSeconds);
      expect(model.moves, 7);
    });
  });

  group('GameModel — hint', () {
    test('hint returns a valid cell on an unsolved board', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      grid[0][0] = true;
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      final hint = model.computeHint();
      expect(hint, isNotNull);
      expect(hint!.row, inInclusiveRange(0, 2));
      expect(hint.col, inInclusiveRange(0, 2));
    });

    test('hint returns null on a solved board', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      final hint = model.computeHint();
      // All OFF = already solved, no press needed.
      expect(hint, isNull);
    });
  });

  group('GameModel — gridSnapshot', () {
    test('snapshot is a deep copy — mutations do not affect original', () {
      final grid =
          List.generate(3, (_) => List.generate(3, (_) => false));
      grid[0][0] = true;
      final model =
          GameModel.fromState(gridSize: 3, grid: grid, moves: 0, elapsed: Duration.zero);
      final snap = model.gridSnapshot;
      snap[0][0] = false; // mutate snapshot
      expect(model.cellState(0, 0), isTrue); // original unchanged
    });
  });
}
