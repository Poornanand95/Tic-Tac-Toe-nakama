# Nakama: server-authoritative Tic-Tac-Toe

## Where logic lives

Implement a **Nakama runtime module** (Lua or Go) that registers a **Match** handler for Tic-Tac-Toe.

Typical lifecycle hooks (names vary slightly by runtime API version):

| Phase | Purpose |
|-------|---------|
| Match init | Create empty 3×3 grid, set player slots, pick first turn (e.g. X). |
| Join attempt | Allow only two participants (or your chosen rule). |
| Match loop | Receive messages, **validate**, update state, **broadcast**. |
| Terminate | When win/draw/forfeit; optional persistence of result. |

## Message protocol (conceptual)

Define a small JSON envelope for moves, e.g.:

- `type`: `"move"`
- `cell`: `0–8` (or `row`, `col`)

The **module** checks:

1. Sender is a participant in this match.
2. Game status is `playing` (not already finished).
3. It is this player’s turn.
4. Cell is empty.
5. Cell index is in range.

If any check fails: **do not** mutate board; optionally send **rejected** message to sender only.

If success: update board, switch turn or set `winner`/`draw`, then **broadcast** full or delta state to all presences.

## Broadcasting

- After each valid update, call the match **broadcast** API with a payload every client understands, e.g.:

  - `board`: array of 9 cells (`"empty" | "X" | "O"` or `0|1|2`)
  - `next_turn`: user id or seat index
  - `status`: `playing` | `x_wins` | `o_wins` | `draw`
  - `last_move`: optional, for animation

- Clients **replace** local view from this payload (or merge deterministically from a known previous state—simplest is full snapshot each time for Tic-Tac-Toe).

## Cheating prevention (PRD)

| Attack | Mitigation |
|--------|------------|
| Client sends move out of turn | Server checks turn in `match_loop`. |
| Client sends same move twice | Idempotent: second time cell non-empty → reject. |
| Client claims win | Server computes win only from **server board**. |
| Modified JavaScript | Irrelevant; server does not trust client state. |

## RPC vs match messages

- **Match messages**: natural fit for **in-game moves** during an active match.
- **RPC**: optional for **pre-match** actions (e.g. fetch rules) or admin; not required for core two-player flow if match messages suffice.

Stick to the minimal path: **match messages for moves** keeps everything inside the authoritative match context.
