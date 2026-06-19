# Global Standards for "Neon Grid"

## 1. UI/UX & Thematic Design
- Theme: Cyberpunk/Hacker Terminal.
- Color Palette: 
  - Background: Deep Black (#0a0a0a) to Dark Charcoal (#121212).
  - Primary Accent: Neon Green (#39ff14) or Cyan (#00f3ff).
  - Error/Strike State: Neon Red (#ff003c).
- Typography: Use monospace fonts strictly (e.g., 'Fira Code', 'Roboto Mono', or 'Space Mono').
- Animations: Keep them sharp and fast. Glitch effects on errors; smooth typing effects for text loading. No bouncy or "playful" animations.

## 2. Game Logic Rules
- Board Generation: Sudoku grids must be mathematically valid (unique solution). Do not hardcode boards; use an algorithm to generate seeds.
- Input Handling: Mobile-first touch targets. Tapping a cell selects it; tapping a number on the bottom keypad fills it. 
- State: The game state (current board, timer, strikes) must persist if the user accidentally refreshes the browser.

## 3. Code Quality 
- Modular Components: Do not write massive monolithic files. Separate the UI (board drawing) from the logic (Sudoku solving/validation algorithm).
- No Placeholder Code: Do not write `// TODO: add logic here`. If a function is needed, implement it or ask me for clarification.
- Error Handling: Fail gracefully. If board generation fails, show a thematic error: "Connection to mainframe lost. Retrying..."