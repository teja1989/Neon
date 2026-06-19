---
name: neon-testing-standards
description: >
  Testing standards for the CipherGrid / Neon project. Use this skill whenever
  you are writing, editing, or reviewing tests. Triggers include: "write a test",
  "add tests for X", "how do I test Y", "check test coverage", "add a unit test",
  "write a widget test", or any time test files are being created or modified.
  Also use when asked to verify that a change is correct — tests are the first
  line of defense, not the last. Tests should be written alongside features, not
  as an afterthought.
---

# CipherGrid Testing Standards

## Guiding Principle

The `lib/logic/` layer is pure Dart — no Flutter, no Flame — and is therefore
100% unit-testable without spinning up a widget tree or game loop. Prioritize
testing here. Widget and integration tests are secondary and should cover
critical user flows only.

---

## Test Locations & Naming

```
test/
├── logic/
│   ├── sudoku_engine_test.dart       # existing
│   ├── sudoku_validator_test.dart    # existing (within engine test)
│   └── <new_logic>_test.dart        # mirror lib/logic/ structure
├── ui/
│   └── <screen>_test.dart           # widget tests for screens
└── widget_test.dart                  # app-level smoke test
```

Name test files `<subject>_test.dart`, matching the file they test.

---

## Framework & Imports

```dart
import 'package:ciphergrid/logic/sudoku_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() { ... }
```

- Use `flutter_test` for all tests (even pure Dart — it's a superset).
- Import the package by name (`package:ciphergrid/...`), not by relative path.
- No test-specific packages without user approval.

---

## Structure: groups, tests, assertions

```dart
void main() {
  // Shared setup — create objects once per group
  final SudokuEngine engine = SudokuEngine();

  group('SudokuEngine — generateSolved()', () {
    test('produces a 9×9 board', () {
      final List<List<int>> board = engine.generateSolved();
      expect(board.length, equals(9));
    });

    test('every row contains 1–9 exactly once', () {
      final List<List<int>> board = engine.generateSolved();
      for (final List<int> row in board) {
        expect(row.toSet(), equals(<int>{1, 2, 3, 4, 5, 6, 7, 8, 9}));
      }
    });
  });
}
```

**Rules:**
- Group by the class or method under test: `group('ClassName — methodName()', ...)`
- One assertion focus per `test()` — if you need to check 5 things about the
  same output, they can share a test block, but each `expect` should cover a
  distinct property.
- Test names are plain English descriptions of the expected behavior, not
  instructions ("produces a 9×9 board", not "test board is 9x9").

---

## What to Test

### Always test (pure logic layer)

| Class | What to cover |
|-------|--------------|
| `SudokuEngine` | Board dimensions, digit range 1–9, row/col/box uniqueness, blank count, randomness |
| `SudokuValidator` | Valid/invalid placements (row, col, box), board completeness, full validity |
| `PlayerStats` | `playerLevel`, `rankTitle`, `winRate` computed properties, `copyWith`, serialization round-trip |
| `GameState` | `GameState.idle()` initial values, `copyWith` correctness |
| New logic classes | Cover public API fully; edge cases for boundary inputs |

### Test when feasible (UI / integration)

- Critical navigation flows (hub → game → win/loss → hub)
- Provider state transitions (start game, place digit, win, lose)
- Widget rendering for key components (HUD overlay, achievement badge states)

### Don't test

- Flame rendering internals (canvas draw calls)
- SharedPreferences I/O in unit tests (mock at the provider boundary if needed)
- Private implementation details (`_backtrack`, internal helpers)
- Framework behavior (Riverpod's own reactivity, Flutter's layout engine)

---

## Matchers & Assertions

Use specific matchers — they produce better failure messages:

```dart
expect(board.length, equals(9));                    // not: expect(board.length == 9, isTrue)
expect(val, inInclusiveRange(1, 9));                // not: expect(val >= 1 && val <= 9, isTrue)
expect(row.toSet(), equals(<int>{1,2,3,4,5,6,7,8,9}));
expect(SudokuValidator.isBoardValid(board), isTrue);
expect(flat, isNot(equals(other)));                 // for randomness checks
```

Always add a `reason:` string when the assertion might not be self-explanatory
in a failure report:

```dart
expect(
  SudokuValidator.isValidPlacement(puzzle, r, c, puzzle[r][c]),
  isTrue,
  reason: 'Cell [$r][$c] = ${puzzle[r][c]} must be a valid placement',
);
```

---

## Tolerance for Non-Determinism

Some outputs are probabilistic (puzzle generation, randomness). Use range
assertions with documented tolerances:

```dart
// Allow ±10 due to symmetry and uniqueness constraints
expect(zeroes, inInclusiveRange(blanks - 10, blanks + 10));

// Statistically near-impossible for two random boards to be identical
expect(flatA, isNot(equals(flatB)));
```

Comment the tolerance reason when it isn't obvious.

---

## Running Tests

```bash
make test           # Run all tests (quiet)
make test-verbose   # Full output — use when debugging failures
```

Tests must pass before any PR or push. If `make lint` reports errors, fix them
before running tests — a lint failure often indicates a logic error that will
cause tests to fail anyway.

---

## Adding Tests for New Features

When you add a new class or method in `lib/logic/`:

1. Create `test/logic/<new_file>_test.dart` if it doesn't exist.
2. Add a `group` for each public method.
3. Cover: happy path, edge cases, invalid inputs (if the method has guards).
4. Run `make test` to confirm all existing tests still pass.

When you add a new UI screen or widget:

1. Add widget tests only if the screen has non-trivial conditional rendering
   (e.g., locked state, achievement unlocked badge, responsive layout).
2. Use `ProviderScope` with overrides to inject test state — don't reach into
   real SharedPreferences.

---

## Example: Testing a New Logic Class

```dart
// test/logic/game_result_test.dart
import 'package:ciphergrid/logic/models/game_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GameResult', () {
    test('won flag is true when player wins', () {
      final GameResult result = GameResult(
        mode: GameMode.stealth,
        won: true,
        durationSeconds: 120,
        fragmentsEarned: 100,
      );
      expect(result.won, isTrue);
    });

    test('serializes to map and back without data loss', () {
      final GameResult original = GameResult(
        mode: GameMode.escape,
        won: false,
        durationSeconds: 300,
        fragmentsEarned: 0,
      );
      final GameResult restored = GameResult.fromMap(original.toMap());
      expect(restored.mode, equals(original.mode));
      expect(restored.won, equals(original.won));
      expect(restored.durationSeconds, equals(original.durationSeconds));
    });
  });
}
```

---

## What NOT to Do

- No `sleep()` or `Future.delayed` in tests — use `pump()` / `pumpAndSettle()` for widgets
- No testing private methods directly — test through the public API
- No skipping tests with `// TODO: fix` — either fix them or delete them
- No assertions on `print` output — test return values and state
- No test files outside `test/` directory
- No new test dependencies without user approval
