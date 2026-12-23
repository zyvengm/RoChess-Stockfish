# RoChess Stockfish Starter

Prototype overlay for Roblox **post-game** chess analysis. It intentionally does not inspect another game's internal state, draw live best-move arrows, or provide engine hints during a public match.

## Contents
- `loader.lua`: draggable dark Roblox GUI; paste a completed game's PGN and analyze it after the match.
- `backend/`: adapted version of the supplied Flask + python-chess + Stockfish project.

## Backend deployment
1. Push the `backend/` directory as the root of a repository, or configure your host's root directory to `backend`.
2. Deploy with Docker using `backend/Dockerfile`.
3. Confirm `https://YOUR-BACKEND/health` returns `{"status":"ok","engine":"stockfish"}`.
4. Keep the service private to your own use where possible. The prototype has no authentication or rate limiting and must not be treated as a hardened public API.

## Loader setup
1. Replace `https://YOUR-BACKEND.onrender.com` in `loader.lua` with your deployed HTTPS backend URL.
2. Host the edited `loader.lua` at a URL you control.
3. Run it in your own test environment using your executor's supported Lua loader. Executor HTTP APIs differ; the script checks `request`, `http_request`, and `syn.request`.
4. After the public match ends, export/copy its PGN from the chess game if available, paste it into RoChess, and press **Analyze completed game**.

## Important limitations
- The selected Roblox experience must expose an official PGN export or provide a permitted way to copy the move list. This script does not scrape hidden game state.
- If the game does not expose PGN, this prototype cannot automatically reconstruct the game. Manual PGN entry is required.
- Stockfish analysis is deliberately post-game only for public matches.
- Do not put secrets in `loader.lua`; client-side code is visible to its users.
