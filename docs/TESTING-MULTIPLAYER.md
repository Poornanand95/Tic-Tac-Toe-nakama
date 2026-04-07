# How to test multiplayer functionality

## Principles

- **Two participants** are required for realtime behaviour (or one human + automated test client).
- **Source of truth** is always the server; tests should assert **both clients** converge to the same state after each valid move.

## Local testing (once implemented)

1. Start **Nakama** (e.g. Docker Compose) with your **module** loaded.
2. Start **two browser windows** (or normal + incognito) pointing at the React app.
3. Log in as **two different users** (or two devices if testing mobile web).
4. Use **matchmaking** or **room code** flow to land both in the **same match id**.
5. Verify:
   - Moves appear on **both** sides only after server acceptance.
   - Invalid moves (wrong turn, occupied cell) do **not** change authoritative state.
   - Win/draw stops further moves.
   - Disconnect one tab: match status follows your documented policy (forfeit or grace).

## Automated testing (optional layers)

| Layer | What to test |
|-------|----------------|
| **Unit (module)** | Win detection, turn alternation, rejections—if extracted as pure functions in Lua/Go tests or harness. |
| **Integration** | Nakama test runtime or API-level scripts that simulate two sockets (heavier setup). |
| **E2E** | Playwright/Cypress: two contexts, two logins, same match—best signal for “multiplayer works” in CI (flakiness managed with retries). |

For the PRD, **manual two-browser verification** with a short **test checklist** in the README is usually enough if automated E2E is not required.

## Test checklist (copy into README later)

- [ ] User A and User B both see “match started” with correct symbols.
- [ ] A plays centre; B sees update without refreshing.
- [ ] B cannot move on A’s turn.
- [ ] Win on top row registers for both; no extra moves accepted.
- [ ] Draw registers when board full.
- [ ] Disconnect: outcome matches stated rules.

## What not to treat as “multiplayer proof”

- Single-player clicking both sides in one tampered client (does not prove two sessions).
- Only unit tests with mocked socket (useful, but not a substitute for two presences).
