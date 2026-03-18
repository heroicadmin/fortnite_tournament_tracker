# CLAUDE.md - Fortnite Tournament Tracker

This file provides guidance for AI assistants working in this codebase.

## Project Overview

A client-side React SPA for tracking Fortnite tournament results. Users upload CSV files, the app parses them, auto-detects the game mode (Solo/Duo/Trio/Quad), applies FNCS-based scoring, and renders a leaderboard with standings, highlights, and trophy tracking.

**No backend. No database. No server.** Everything runs in the browser.

## Repository Layout

```
fortnite_tournament_tracker/
├── CLAUDE.md                      # This file
├── README.md                      # User-facing documentation
├── leaderboard.jsx                # Standalone copy of the main component
├── screenshot.png                 # UI preview
└── fortnite-leaderboard.tar.gz   # Compressed source (extract to develop)

# Extracted archive: fortnite-leaderboard/
├── index.html                    # HTML entry point (dark bg: #0a0e1a)
├── package.json                  # npm scripts & deps
├── vite.config.js                # Vite configuration
└── src/
    ├── main.jsx                  # ReactDOM.createRoot() entry
    └── App.jsx                   # All application logic & UI
```

> **Note:** `leaderboard.jsx` at the root is a standalone copy of `src/App.jsx`. They should stay in sync. The primary development file is `src/App.jsx` inside the extracted archive.

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | React 18.3 (functional components + hooks) |
| Build Tool | Vite 6.0 |
| Styling | CSS-in-JS (inline `style={{}}` objects only) |
| State | React hooks (`useState`, `useMemo`, `useCallback`, `useRef`) |
| Package Manager | npm |
| JS Modules | ES6 (`"type": "module"`) |
| Data Persistence | None (all in-browser memory) |

## Development Workflow

### Setup

```bash
tar -xzf fortnite-leaderboard.tar.gz
cd fortnite-leaderboard
npm install
npm run dev        # Dev server at http://localhost:5173
```

### Scripts

```bash
npm run dev        # Start dev server with HMR
npm run build      # Production build → dist/
npm run preview    # Preview production build locally
```

### No Test Runner

There is no automated test suite. Manual testing uses the built-in "Load Test Data" button (`🧪 Load Test Data`) which triggers `generateTestData()` to populate the app with randomized tournament data.

## Architecture

### Data Flow

```
CSV Upload (FileReader API)
  → parseCSV()          # Splits lines, trims whitespace
  → detectMode()        # Counts placement frequency → Solo/Duo/Trio/Quad
  → calculateScores()   # Applies DEFAULT_SCORING placement + kill points
  → groupTeams()        # Groups rows sharing the same placement into teams
  → aggregateGames()    # Merges multi-game data into cumulative totals
  → buildTrophyMap()    # Tracks 1st/2nd/3rd finishes per player/team
  → Render UI
```

### React Components (all in `src/App.jsx`)

| Component | Purpose |
|---|---|
| `FortniteLeaderboard` | Root component — owns all state and data logic |
| `TrophyBadges` | Renders gold/silver/bronze trophy icons for a player |
| `RankBadge` | Colored rank chip (#1 = gold gradient, #2 = silver, #3 = bronze, rest = blue) |
| `PodiumCard` | Top-3 podium display card used in the highlights section |

### State (inside `FortniteLeaderboard`)

| State | Type | Purpose |
|---|---|---|
| `games` | `array` | Parsed game data (one entry per uploaded CSV) |
| `gameNames` | `array` | Display names for each game |
| `scoring` | `object` | Scoring tables per mode (editable in UI) |
| `activeTab` | `string` | `'leaderboard'` or `'highlights'` |
| `showAdmin` | `boolean` | Toggles admin controls panel |
| `showScoring` | `boolean` | Toggles scoring config panel |
| `teamMode` | `string` | `'solo'`, `'duo'`, `'trio'`, or `'quad'` |
| `fileInputRef` | `ref` | Hidden file input element |

### Memoized Computations

- `processedGames` — scored/grouped data per game
- `leaderboardData` — aggregated across all games
- `highlightsData` — top performers, trophy maps

## Key Conventions

### Naming

- Variables & functions: `camelCase` (`parseCSV`, `calculateScores`)
- Constants: `UPPER_SNAKE_CASE` (`DEFAULT_SCORING`, `TEST_NAMES`)
- Components: `PascalCase` (`FortniteLeaderboard`, `PodiumCard`)

### Styling

- **No CSS files.** All styles are inline `style={{}}` objects.
- **No UI libraries** (no Tailwind, MUI, Chakra, etc.).
- Dark theme color palette:
  - Background: `#0a0e1a`, `#0d1117`, `#161b22`
  - Accent blue: `#00b4ff`, `#0078ff`
  - Gold: `#ffd700`, `#ffb800`
  - Success/Kill: `#ff4d4d` (red for eliminations)
- CSS animations (`slideIn`, `fadeUp`) are injected via a `<style>` tag inside the component.
- Fluid typography uses `clamp()` for responsive sizing.

### CSV Format

```
PlayerName,Placement,Kills
```

- No header row.
- UTF-8 or UTF-16 encoded.
- Game mode is **auto-detected** from placement frequencies:
  - 1 row per placement → Solo
  - 2 rows per placement → Duo
  - 3 rows per placement → Trio
  - 4 rows per placement → Quad

### Scoring System (FNCS-based, fully customizable in UI)

`DEFAULT_SCORING` constant holds placement point tables per mode. Kill points are always 1pt/kill. All values can be overridden at runtime via the Scoring panel.

## Deployment

### Vercel (recommended)

Connect GitHub repo → Vercel auto-detects Vite and deploys automatically.

### GitHub Pages

```js
// vite.config.js
export default defineConfig({
  base: '/fortnite-leaderboard/',
  plugins: [react()],
})
```

Then deploy the `dist/` folder to the `gh-pages` branch.

### Manual

```bash
npm run build
# Upload dist/ to any static file host (Netlify, S3, Cloudflare Pages, etc.)
```

## Important Notes for AI Assistants

1. **Single source of truth is `src/App.jsx`** inside the extracted archive. `leaderboard.jsx` at the repo root is a standalone copy — keep them in sync when making changes.
2. **No backend to add routes to.** All features must be client-side.
3. **No CSS files.** Add all styles as inline objects. Do not introduce CSS files or class-based styling without explicit user request.
4. **No test framework.** Do not add test files unless explicitly asked. Manual testing uses the built-in test data generator.
5. **Minimal dependencies.** The project intentionally has zero runtime dependencies beyond React. Avoid adding new packages unless strictly necessary.
6. **`useMemo` is important for performance.** Any new data processing logic should be wrapped in `useMemo` with appropriate dependency arrays.
7. **The app processes data on every render trigger.** Avoid adding side effects that modify state inside `useMemo` callbacks.
8. **File encoding:** The CSV parser handles both UTF-8 and UTF-16 (BOM stripping). Preserve this when modifying `parseCSV`.
