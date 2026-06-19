# CipherGrid

> **Cyberpunk-themed gamified Sudoku — PWA + Android**  
> *Break the mainframe. Don't get caught.*

```
  ██████╗██╗██████╗ ██╗  ██╗███████╗██████╗  ██████╗ ██████╗ ██╗██████╗
 ██╔════╝██║██╔══██╗██║  ██║██╔════╝██╔══██╗██╔════╝ ██╔══██╗██║██╔══██╗
 ██║     ██║██████╔╝███████║█████╗  ██████╔╝██║  ███╗██████╔╝██║██║  ██║
 ██║     ██║██╔═══╝ ██╔══██║██╔══╝  ██╔══██╗██║   ██║██╔══██╗██║██║  ██║
 ╚██████╗██║██║     ██║  ██║███████╗██║  ██║╚██████╔╝██║  ██║██║██████╔╝
  ╚═════╝╚═╝╚═╝     ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝╚═╝╚═════╝
```

---

## Overview

CipherGrid is a gamified Sudoku Progressive Web App built with:

| Technology | Role |
|---|---|
| **Flutter 3.44** | UI framework + PWA/Android target |
| **Flame 1.37** | 60fps Sudoku grid canvas rendering |
| **Riverpod 3.3** | Reactive state management |
| **Freezed 3.1** | Immutable state models |
| **SharedPreferences** | Local game + profile persistence |
| **WebAssembly (Wasm)** | Production web renderer |
| **Impeller** | Android GPU renderer (default on API 29+) |

---

## Game Modes

| Mode | Rules |
|---|---|
| **STEALTH MODE** | No timer. 3 strikes max. Hit 3 and it's SYSTEM LOCKDOWN. |
| **ESCAPE MODE** | 10-minute countdown. One wrong answer ends the run. |

**Currency**: Win a game → earn **100 Data Fragments**. Balance persists locally.

---

## Prerequisites

- [Flutter SDK 3.44+](https://docs.flutter.dev/get-started/install) with Dart 3.12+
- Chrome (with WasmGC support — Chrome 119+) for web development
- Android SDK + a connected device/emulator for Android development
- `make` (pre-installed on macOS/Linux)

Verify your setup:
```bash
flutter doctor
flutter --version  # Should be 3.44+
```

---

## Quick Start (Local Development)

### 1. Install dependencies & generate code

```bash
cd ciphergrid
make setup
```

This runs:
- `flutter pub get` — installs all packages
- `dart run build_runner build` — generates Freezed models (`.freezed.dart` files)

### 2. Run locally

```bash
# Fast dev loop — Chrome with default renderer (recommended for daily dev)
make dev-web

# Run with WebAssembly (matches production, slightly slower to compile)
make dev-wasm

# Run on Android device/emulator
make dev-android
```

---

## All Commands

```
make help           — Show all commands
make setup          — Install deps & generate Freezed code
make codegen        — Re-run build_runner (after model changes)
make codegen-watch  — Watch mode for continuous codegen
make dev-web        — Chrome (default renderer, fast dev)
make dev-wasm       — Chrome with WebAssembly
make dev-android    — Connected Android device
make build-web      — Production Wasm build → build/web/
make build-apk      — Production APK → build/app/outputs/
make build-aab      — Production Android App Bundle
make test           — Run all unit tests
make test-verbose   — Tests with full output
make lint           — Run flutter analyze
make clean          — Clean + reinstall deps
```

---

## Production Builds

### Web (PWA — WebAssembly)

```bash
make build-web
# Output: build/web/
# Deploy the contents of build/web/ to any static host (Firebase Hosting, Netlify, etc.)
```

> **Note**: Wasm builds require a browser with WasmGC support (Chrome 119+, Firefox 120+).  
> iOS Safari has limited WasmGC support — consider a JS fallback for iOS if needed.

### Android (APK)

```bash
make build-apk
# Output: build/app/outputs/flutter-apk/app-release.apk
```

```bash
make build-aab
# Output: build/app/outputs/bundle/release/app-release.aab
# Upload to Google Play Console
```

---

## Deploying to Firebase Hosting

```bash
# Install Firebase CLI (if needed)
npm install -g firebase-tools

# Login + initialize
firebase login
firebase init hosting   # set public dir to: build/web

# Build + deploy
make build-web
firebase deploy --only hosting
```

---

## Project Structure

```
lib/
├── core/           # Theme, constants, GameMode enum
├── logic/          # Pure Dart: SudokuEngine, Validator, GameState (Freezed)
├── game/           # Flame canvas: CipherGridGame, Cell, GridBackground, Cursor
└── ui/             # Flutter widgets: SafehouseScreen, GameScreen, HUD, Providers

test/
└── logic/          # Unit tests for SudokuEngine & SudokuValidator
```

---

## Running Tests

```bash
make test
# or verbose output:
make test-verbose
```

Tests cover:
- Valid 9×9 board generation (rows, cols, 3×3 boxes)
- Board uniqueness after cell removal
- Correct blank cell count per difficulty
- Validator: duplicate detection, completion check

---

## Architecture

```
SafehouseScreen ──(push)──> GameScreen
      │                          │
Riverpod Providers          GameWidget (Flame)
  gameStateProvider   <──>  CipherGridGame
  dataFragmentsProvider       ├── GridBackground  (pre-rendered Picture)
      │                       ├── CellComponent   (per-cell, TapCallbacks)
SharedPreferences              └── SelectionCursor (pulsing glow)
```

**Bridge pattern**: `GameBridge` uses `ValueNotifier` to pass cell tap events  
from Flame → Riverpod without coupling the game engine to the state layer.

---

## License

MIT © CipherGrid 2026
