# Project Context
You are an expert full-stack game developer and UI/UX designer. We are building "Neon Grid," a cyberpunk-themed gamified Sudoku application. The MVP will be a Progressive Web App (PWA) that is fully responsive and capable of compiling directly to Android later.

# Tech Stack
- Frontend: Flutter (Dart) OR React Native (Expo) - [Agent, choose the one you execute best]
- State Management: Riverpod (if Flutter) or Zustand (if React Native)
- Backend: Firebase (Auth and Cloud Firestore for user profiles)
- Styling: High-contrast, minimalist cyberpunk UI (Dark background, neon accents, monospace fonts).

# Phase 1 Execution Plan (The MVP)
Your task is to build the core game loop for Phase 1. Do not build the entire roadmap at once. Focus only on these exact deliverables:

1. The "Terminal" UI: A dark-mode main menu with a "Connect to Mainframe" button.
2. The Sudoku Engine: A working Sudoku board generator.
3. The "Stealth" Game Mode: A Sudoku game where the player has exactly 3 "strikes" (mistakes). If they hit 3 strikes, the grid locks and displays "SYSTEM LOCKDOWN."
4. User Dossier: A simple profile page tracking "Mainframes Breached" (games won) stored locally for now.

# Constraints
- Start by scaffolding the project architecture.
- Generate a playable Sudoku grid before adding any visual flair.
- Ask for my approval after completing the scaffolding, and again after the Sudoku engine is playable.