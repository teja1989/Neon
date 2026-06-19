# ─────────────────────────────────────────────────────────────────────────────
#  CipherGrid — Developer Command Shortcuts
#  Run `make help` to see all available commands
# ─────────────────────────────────────────────────────────────────────────────

.PHONY: help setup codegen dev-web dev-wasm dev-android build-web build-apk test clean lint

help:
	@echo ""
	@echo "  ╔══════════════════════════════════════╗"
	@echo "  ║     CIPHERGRID :: COMMAND CENTER     ║"
	@echo "  ╚══════════════════════════════════════╝"
	@echo ""
	@echo "  make setup         — Install deps & generate code"
	@echo "  make codegen       — Re-run build_runner (Freezed)"
	@echo "  make dev-web       — Run on Chrome (CanvasKit, fast)"
	@echo "  make dev-wasm      — Run on Chrome with WebAssembly"
	@echo "  make dev-android   — Run on connected Android device"
	@echo "  make build-web     — Production Wasm build → build/web"
	@echo "  make build-apk     — Production APK → build/app/outputs"
	@echo "  make test          — Run all unit tests"
	@echo "  make lint          — Analyse for lint issues"
	@echo "  make clean         — Clean all build artefacts"
	@echo ""

## ── Setup ──────────────────────────────────────────────────────────────────

setup:
	flutter pub get
	dart run build_runner build --delete-conflicting-outputs

codegen:
	dart run build_runner build --delete-conflicting-outputs

codegen-watch:
	dart run build_runner watch --delete-conflicting-outputs

## ── Development servers ────────────────────────────────────────────────────

dev-web:
	flutter run -d chrome

dev-wasm:
	flutter run -d chrome --wasm

dev-android:
	flutter run -d android

## ── Production builds ──────────────────────────────────────────────────────

build-web:
	flutter build web --wasm --release

build-apk:
	flutter build apk --release

build-aab:
	flutter build appbundle --release

## ── Quality ─────────────────────────────────────────────────────────────────

test:
	flutter test

test-verbose:
	flutter test --reporter expanded

lint:
	flutter analyze

## ── Housekeeping ────────────────────────────────────────────────────────────

clean:
	flutter clean
	flutter pub get
