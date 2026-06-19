---
name: neon-ui-standards
description: >
  UI/UX experience standards for the CipherGrid / Neon project. Use this skill
  whenever you are building, editing, or reviewing any Flutter UI screen, widget,
  game component, or visual element in this codebase. Triggers include: adding a
  new screen, updating the hub, changing colors or fonts, building a new game
  overlay, adding animations, designing a new component, or any task where "how
  should this look or behave?" is a relevant question. Also triggers when someone
  asks whether a framework, library, or visual pattern should be changed. User
  experience always comes first — read this skill before touching any UI file.
---

# CipherGrid UI/UX Standards

## Guiding Principle

**User experience is the product.** Every visual and interaction decision should
make the game feel more alive, more immersive, and more satisfying to play. The
cyberpunk-terminal aesthetic is load-bearing — it's not decoration, it's the
identity. Consistency within that identity is more important than cleverness.

---

## Framework & Technology Constraints

| Layer | Approved tool | Change policy |
|-------|--------------|---------------|
| UI framework | Flutter (Material 3 dark) | **Never change without explicit user approval** |
| Game rendering | Flame 1.37+ | **Never change without explicit user approval** |
| State | Riverpod 3.x | **Never change without explicit user approval** |
| Fonts | Google Fonts — JetBrains Mono | Only add fonts with user approval |
| Icons | Flutter `Icons.*` (Material) | OK to use; no icon libraries without approval |
| Animations | Flutter `AnimationController` or Flame `update(dt)` | Prefer existing patterns |

If a task seems to require swapping a framework (e.g., "use a canvas library
instead of Flame"), stop and ask the user first. Never introduce a new pub
package for UI without checking with the user.

---

## Color Palette

All colors live in `lib/core/constants.dart` → `CipherColors`. Use only these.
Do not hard-code hex values anywhere else.

| Token | Value | Meaning |
|-------|-------|---------|
| `bgDeep` | `#0A0E17` | Main scaffold background |
| `bgCharcoal` | `#121212` | Card/panel fills |
| `bgCell` | `#0D1117` | Sudoku cell background |
| `bgCellGiven` | `#141A24` | Pre-filled cell tint |
| `bgBox` | `#0F1419` | 3×3 box background |
| `accentGreen` | `#39FF14` | Primary neon — player actions, success |
| `accentCyan` | `#00F3FF` | Secondary neon — data, given clues |
| `accentGlow` | `#00FFA3` | Selection glow only |
| `accentDim` | `#1A3A2A` | Dimmed green tint (backgrounds) |
| `strikeRed` | `#FF003C` | Errors, strikes |
| `strikeRedDim` | `#3A0010` | Error cell background |
| `textPrimary` | `#E0FFE8` | Body text |
| `textSecondary` | `#5A7A60` | Labels, captions, terminal log |
| `textGiven` | `#00F3FF` | Clue digit color |
| `textPlayer` | `#39FF14` | Player-entered digit color |
| `textError` | `#FF003C` | Wrong digit color |
| `borderCell` | `#1E2D22` | Cell grid lines |
| `borderBox` | `#00F3FF` | 3×3 box outlines |
| `borderGrid` | `#2A3F2E` | Outer grid border |

**Rules:**
- Never call `.withOpacity()` — use `.withValues(alpha: x)` (Flutter 3.27+).
- Never use `Colors.white`, `Colors.black`, or raw `Color(0xFF...)` outside `constants.dart`.
- To add a new token, add it to `CipherColors` and explain why to the user.

---

## Typography

All text must use `JetBrains Mono`. Two ways to apply:

```dart
// Preferred for body/labels (already loaded by google_fonts):
style: GoogleFonts.jetBrainsMono(fontSize: 14, fontWeight: FontWeight.w700)

// Acceptable shorthand (font name already in pubspec):
style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 14)
```

**Scale reference:**

| Role | Size | Weight | Letter spacing |
|------|------|--------|----------------|
| Hero title (CIPHERGRID) | 38px | w900 | 10 |
| Section heading | 18–22px | w700–w900 | 2 |
| Card subtitle / badge | 10–12px | w700 | 2–3 |
| Body / description | 10px | w400 | 0 |
| Tiny label / caption | 7–9px | w400 | 1–2 |

All caps for labels and headings. Sentence case only for description text.

---

## Layout Patterns

### Responsive breakpoint
```dart
final bool isWide = MediaQuery.sizeOf(context).width > 800;
isWide ? _WideLayout(...) : _NarrowLayout(...)
```
Wide = web/tablet (side-by-side panels). Narrow = mobile (stacked column). Every
screen must handle both.

### Common structural pattern
Screens use a `Stack` with layers ordered bottom → top:
1. Animated background (`GameWidget` or `CustomPaint`) — wrapped in `IgnorePointer`
2. Scanline overlay (`_ScanlineOverlay`) — wrapped in `IgnorePointer`
3. `SafeArea` → scrollable content

### Spacing
Use `SizedBox(height: N)` or `SizedBox(width: N)` for gaps — not `Padding` for
spacing between siblings. Use `Padding` only for insets on a single widget.

Standard gaps: 4, 8, 10, 12, 16, 20, 24, 28, 32.

### Containers / cards
Bordered flat rectangles — no rounded corners, no shadows. That's the aesthetic.

```dart
Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    border: Border.all(color: CipherColors.accentGreen.withValues(alpha: 0.8)),
    color: CipherColors.accentGreen.withValues(alpha: 0.08),
  ),
  child: ...,
)
```

---

## Interaction & Animation

### Buttons
Use `Material` + `InkWell` (not `GestureDetector`) so hover/splash states work
on web. Never use `ElevatedButton` or `TextButton` — they break the aesthetic.

```dart
Material(
  color: Colors.transparent,
  child: InkWell(
    onTap: onTap,
    splashColor: color.withValues(alpha: 0.15),
    hoverColor: color.withValues(alpha: 0.08),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(border: Border.all(color: color)),
      child: Text('[ LABEL ]', ...),
    ),
  ),
)
```

Button labels follow the `[ VERB ]` convention with brackets.

### Page transitions
Fade transitions at 400 ms via `PageRouteBuilder`:

```dart
PageRouteBuilder<void>(
  transitionDuration: const Duration(milliseconds: 400),
  pageBuilder: (_, __, ___) => TargetScreen(),
  transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
      FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeInOut), child: child),
)
```

### Flame animations
Flame components animate in `update(double dt)`. Use `dt`-based math only —
never `Future.delayed` or wall-clock time inside a component.

---

## Flame / Game Component Patterns

### When to use Flame vs Flutter
- **Flame** — anything that animates every frame (game grid, selection cursor,
  background particles, radar sweeps, moving entities).
- **Flutter** — static UI (menus, HUD overlays, dashboards, score cards).

### Mounting Flame inside Flutter
```dart
// In a screen Stack, background game behind Flutter UI:
Positioned.fill(
  child: IgnorePointer(
    child: GameWidget<MyGame>(game: MyGame()),
  ),
)
```

### Performance rules
- Pre-rasterize static visuals to `Picture` (see `GridBackground` pattern).
- Use `HasGameReference<T>` mixin, not the deprecated `HasGameRef<T>`.
- Use `.withValues(alpha: x)` not `.withOpacity(x)` on `Color` objects.
- Never re-compute layout inside `render()` — do it once in `onGameResize` or `onLoad`.

### New game module folder structure
```
lib/<game_name>/
├── <game_name>_game.dart          # FlameGame subclass
├── <game_name>_screen.dart        # Flutter ConsumerWidget wrapping GameWidget
├── <game_name>_state.dart         # Immutable state model (copyWith or Freezed)
├── components/
│   ├── <component_a>.dart
│   └── <component_b>.dart
└── providers/
    └── <game_name>_provider.dart  # Riverpod Notifier
```

---

## Folder Structure (full lib/)

```
lib/
├── core/
│   ├── constants.dart     # CipherColors, CipherConstants, CipherFonts
│   ├── game_mode.dart     # GameMode enum
│   └── theme.dart         # MaterialApp theme
├── logic/
│   ├── models/            # Freezed immutable models
│   └── *.dart             # Pure Dart — no Flutter/Flame imports
├── game/
│   ├── bridge/            # Flame ↔ Riverpod ValueNotifier bridge
│   ├── components/        # Flame components for Cipher Sudoku
│   └── cipher_grid_game.dart
├── signal_intercept/      # Signal Intercept game (mirrors structure above)
├── ui/
│   ├── hub_background_game.dart   # Ambient hub animation
│   ├── providers/         # Riverpod providers for UI state
│   ├── screens/           # Full-screen Flutter widgets
│   └── widgets/           # Reusable sub-widgets (HUD, overlays)
└── main.dart
```

New features follow this structure. Do not create top-level files in `lib/` other
than `main.dart`.

---

## What NOT to Do

- No `withOpacity()` (deprecated — use `withValues(alpha:)`)
- No `HasGameRef` (deprecated — use `HasGameReference`)
- No `ElevatedButton`, `TextButton`, `FilledButton`, `OutlinedButton`
- No rounded corners (`BorderRadius`) — flat rectangles only
- No `Colors.white` or `Colors.black` outside `constants.dart`
- No emojis in UI text
- No comments explaining WHAT the code does — only WHY (non-obvious constraints)
- No new framework/library without explicit user approval
- No hard-coded strings for labels — keep them in the widget that owns them (no separate l10n needed yet)
