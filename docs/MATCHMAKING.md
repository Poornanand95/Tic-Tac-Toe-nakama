# Matchmaking, rooms, discovery, and disconnects

This describes **Nakama-native** ways to satisfy the PRD without extra services.

## 1. Automatic matchmaking (pair two players)

**Flow (conceptual):**

1. Both clients call **create matchmaker** with the same **properties** (e.g. `game: "ttt"`, `mode: "classic"`).
2. Nakama forms a match when compatible tickets exist.
3. Clients receive a **match id** and join the **authoritative match** over the socket.

**PRD:** “Implement automatic matchmaking to pair players” — satisfied by matchmaker tickets + shared properties.

## 2. Create / join game rooms

Two common patterns (pick one for clarity in implementation):

| Pattern | Behaviour | PRD fit |
|---------|-----------|---------|
| **Matchmaker-only** | No persistent “room name”; pairing is opaque. | Satisfies auto matchmaking; “create room” is interpreted as **enqueue for match**. |
| **Named / listed matches** | Host creates a **party** or uses **storage** to advertise an open slot; friend joins with a code. | Satisfies “create room” + “join” + discovery in a simple form. |

Document the chosen pattern in the app UI (“Quick Play” vs “Play with code”).

## 3. Game room discovery and joining

Minimal PRD-compliant options:

- **Discovery via matchmaker**: no global list—players click “Find match”.
- **Discovery via code**: Player A shares a **short code** or **deep link** that maps to a matchmaking property or party id; Player B enters code to join the same ticket/party.

Avoid building a full lobby browser unless required—the PRD asks for discovery/joining, not a full Steam-style lobby.

## 4. Player connections and disconnections

**Connection:**

- On successful join, match handler lists **presences**; when two are present, transition from `waiting` → `playing` (or start on first move—your rule, but document it).

**Disconnection:**

Handle in the match module:

- **Presence leave** / disconnect event: mark player as disconnected.
- **Policy (choose one and document in UI):**
  - **Immediate forfeit**: other player wins (simplest for assessment).
  - **Grace period**: short timer; if absent player returns, resume.

The PRD asks to handle disconnections **gracefully**—meaning no crashes, clear match status, and defined outcome—not necessarily infinite wait.

## 5. Concurrent games and isolation

- Each **match** has its own **match id** and isolated state in the handler.
- Matchmaker creates **new** matches per pairing—no cross-talk between tables.

## 6. What we do not add (PRD scope)

- Global chat rooms unrelated to the match
- Cross-game matchmaking with unrelated titles
- Node.js–based custom matchmaking queue (Nakama matchmaker is sufficient)
