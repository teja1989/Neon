---
name: neon-coding-standards
description: >
  Coding and architecture standards for the CipherGrid / Neon Flutter project.
  Use this skill for any implementation task: adding features, refactoring,
  writing providers, creating models, wiring state, building game logic, or
  reviewing code. Triggers include: "add a new provider", "create a model",
  "write the logic for X", "how should I structure Y", "refactor this", or any
  time you're writing Dart code in this repo. These conventions keep the codebase
  consistent, safe, and easy to extend — read them before writing a line of code.
---

# CipherGrid Coding Standards

## Guiding Principles

1. **Separation of concerns** — game logic lives in `lib/logic/` (pure Dart, zero
   Flutter/Flame imports). UI state lives in providers. Rendering lives in
   Flame components or Flutter widgets. Don't mix layers.
2. **Immutable state** — state objects are never mutated in place. Use `copyWith`
   or Freezed-generated helpers.
3. **Explicit types** — always annotate types. `always_specify_types` lint is
   enforced. No `var`, no `dynamic` unless unavoidable.
4. **No over-engineering** — implement what the task needs. Don't add abstractions
   for hypothetical futures. Three similar lines beats a premature helper.

---

## Dart Language Rules

### Types
```dart
// Good
final List<_HexNode> _nodes = <_HexNode>[];
final PlayerStats stats = ref.watch(playerStatsProvider);

// Bad
var nodes = [];
final stats = ref.watch(playerStatsProvider);
```

### Classes
Use `final class` for everything that isn't a Freezed model or an abstract
interface. This signals the class isn't meant to be extended.

```dart
final class SudokuEngine { ... }          // service
final class DataFragmentsNotifier ...     // provider
final class _HexNode extends Component   // private component
```

### Constructors
Use `const` constructors wherever possible (Widgets, data classes without
mutable state). Name constructors with descriptive names for factories:
`GameState.idle()`, not `GameState.empty()` or `GameState()`.

### Collections
Use collection literals with explicit type:
```dart
<int>[1, 2, 3]       // not [1, 2, 3]
<String, int>{}      // not {}
```

### Strings
No string interpolation for single values:
```dart
'LVL ${stats.playerLevel.toString().padLeft(2, '0')}'  // fine
```

---

## File & Import Ordering

Follow Dart import ordering (enforced by `directives_ordering` lint):

```dart
// 1. dart: imports
import 'dart:math' as math;

// 2. package: imports (alphabetical within section)
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 3. Relative imports (alphabetical within section)
import '../../core/constants.dart';
import '../../logic/models/game_state.dart';
import '../providers/game_providers.dart';
```

Each section is separated by a blank line. Never mix sections.

---

## State Management (Riverpod)

### Provider declarations
Always use typed provider variables at the top of the file before the notifier class:

```dart
final NotifierProvider<GameStateNotifier, GameState> gameStateProvider =
    NotifierProvider<GameStateNotifier, GameState>(GameStateNotifier.new);

final class GameStateNotifier extends Notifier<GameState> { ... }
```

For async state (SharedPreferences, network):
```dart
final AsyncNotifierProvider<DataFragmentsNotifier, int> dataFragmentsProvider =
    AsyncNotifierProvider<DataFragmentsNotifier, int>(DataFragmentsNotifier.new);

final class DataFragmentsNotifier extends AsyncNotifier<int> { ... }
```

### Reading state in widgets
```dart
// Watch (rebuilds on change):
final PlayerStats stats = ref.watch(playerStatsProvider);

// Read (one-shot, actions):
ref.read(gameStateProvider.notifier).startGame(GameMode.stealth);
```

### State updates
Always emit a new state object — never mutate:
```dart
state = state.copyWith(mistakeCount: state.mistakeCount + 1);
```

---

## Immutable Models

### Freezed (for models with codegen needs)
Use when you need: value equality, `copyWith`, union types, or JSON serialization.

```dart
// game_state.dart
@freezed
abstract class GameState with _$GameState {
  const factory GameState({
    required List<List<int>> activeBoard,
    @Default(false) bool isLocked,
  }) = _GameState;

  factory GameState.idle() => const GameState(activeBoard: <List<int>>[], ...);
}
```

Run `make codegen` after any Freezed model change.

### Manual copyWith (for simpler models)
Use when codegen isn't worth it (`PlayerStats` pattern):

```dart
PlayerStats copyWith({String? hackerHandle, int? gamesPlayed}) =>
    PlayerStats(
      hackerHandle: hackerHandle ?? this.hackerHandle,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
    );
```

### SharedPreferences persistence pattern
```dart
// Keys use prefixed snake_case
static const String _key = 'ps_hacker_handle';

// Serialize: toMap() → store each field under its key
// Deserialize: fromMap(Map<String, dynamic>) → factory constructor
```

---

## Pure Logic Layer (`lib/logic/`)

Everything in `lib/logic/` must be importable in a plain Dart test with no
Flutter or Flame dependency. Rules:
- No `import 'package:flutter/...'`
- No `import 'package:flame/...'`
- No `BuildContext`, no `Widget`, no `Component`
- All methods are either pure functions or operate on explicit inputs
- Static methods on classes are fine (`SudokuValidator.isValidPlacement(...)`)

---

## Naming Conventions

| Thing | Convention | Example |
|-------|-----------|---------|
| Files | `snake_case.dart` | `player_stats.dart` |
| Classes | `PascalCase` | `GameStateNotifier` |
| Private classes | `_PascalCase` | `_HexNode` |
| Variables / params | `camelCase` | `timerSeconds` |
| Private fields | `_camelCase` | `_nodes`, `_timer` |
| Constants | `camelCase` in `abstract final class` | `CipherColors.accentGreen` |
| SharedPreferences keys | `snake_case` with prefix | `'ps_games_played'`, `'game_mode'` |
| Providers | `<noun>Provider` | `gameStateProvider` |
| Notifiers | `<Noun>Notifier` | `GameStateNotifier` |

---

## Comments

Write no comments unless the **why** is non-obvious. Good reasons:
- A hidden constraint ("timer must tick before state update to avoid flicker")
- A subtle invariant ("board index = row * 9 + col")
- A workaround for a framework bug

Bad reasons:
- Explaining what the code does ("// increments mistake count")
- Labeling a section ("// Build method")
- Restating the method name

Section dividers in long files are OK when they help navigation:
```dart
// ─────────────────────────────────────────────────────────────────────────────
// Timer logic
// ─────────────────────────────────────────────────────────────────────────────
```

---

## Error Handling

- Only validate at boundaries: user input (digit placement), external storage
  (SharedPreferences load/save), navigation events.
- Don't add try/catch inside pure logic — let it throw and fix the root cause.
- For async providers, let Riverpod surface `AsyncError` states naturally.
- Don't add null checks for values that the type system guarantees are non-null.

---

## Constants

All magic numbers go in `lib/core/constants.dart`:

```dart
abstract final class CipherConstants {
  static const int maxStrikes = 3;
  static const int dataFragmentsPerWin = 100;
  static const int escapeModeSeconds = 600;
  // Add new constants here, never inline in logic/UI
}
```

---

## Makefile Commands

Always use these — don't run flutter commands directly:

```bash
make codegen        # Re-run build_runner (after model changes)
make lint           # dart analyze
make test           # Run unit tests
make dev-web        # Flutter run on Chrome (fastest iteration)
make dev-wasm       # WebAssembly (production-like web)
make build-web      # Production web build → build/web/
make build-apk      # Android APK
```

---

## What NOT to Do

- No `var` or `dynamic` — always annotate types
- No mutation of state objects — always `copyWith`
- No Flutter/Flame imports in `lib/logic/`
- No inline hex colors — use `CipherColors.*`
- No new pub packages without user approval
- No half-finished implementations — if a feature isn't complete, don't commit it
- No backwards-compat shims for removed code — delete cleanly
- No error handling for scenarios that can't happen (trust internal guarantees)
- No feature flags or toggles unless the user asks for them
