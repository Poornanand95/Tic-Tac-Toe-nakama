# Optional features (bonus / out of core PRD)

Implement **only** if explicitly required for bonus points. Core delivery does **not** depend on this file.

## 1. Concurrent game support

**Already core:** Multiple matches run concurrently with isolated match ids (see [ARCHITECTURE.md](ARCHITECTURE.md)).

**Bonus polish:** Load testing, autoscaling policies, monitoring dashboards—document if you do them; not required for minimal PRD.

## 2. Leaderboard system

**Goal (if enabled):** Wins, losses, streaks; global ranking; top players; persisted stats.

**Nakama direction:**

- **Leaderboard** APIs for ranked values (e.g. wins or Elo).
- **Hooks** in match handler: on `terminate`, submit scores only for **server-validated** results.
- **Storage** for extra stats if leaderboards alone are insufficient.

**Client:** Leaderboard view page calling Nakama leaderboard APIs.

## 3. Timer-based game mode

**Goal (if enabled):** Per-turn limit (e.g. 30s), auto-forfeit on timeout, matchmaker **mode** = `classic` vs `timed`, UI countdown.

**Direction:**

- Match state includes `turn_deadline_ms` or server-side timer in `match_loop`.
- On timeout: apply forfeit; broadcast end state.
- Matchmaker properties include `mode: timed` and optional `turn_seconds`.

**Client:** Countdown synced from server timestamps to avoid clock skew issues.

---

None of the above is required to mark the **core PRD** as complete; they are **extensions** only.
