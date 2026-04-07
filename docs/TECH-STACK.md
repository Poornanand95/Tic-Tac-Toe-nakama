# Tech stack: React, TypeScript, Node.js, Nakama

## Why these pieces fit together

| Technology | Responsibility |
|------------|----------------|
| **React** | UI: board, status, player labels, responsive layout. |
| **TypeScript** | Type-safe client code; shared types for wire payloads (optional shared package). |
| **Node.js** | **Not** the authoritative game server. Used for **npm**, **Vite** (or CRA) dev/build, linting, and environment injection at build time. |
| **Nakama** | **Authoritative** multiplayer: authentication, realtime socket, matchmaking, **match runtime** (Lua/Go) for Tic-Tac-Toe rules and broadcasts. |
| **PostgreSQL + Redis** | Typically deployed with Nakama for persistence and realtime scaling (exact layout depends on hosting). |

## Client ↔ server boundary

```
┌─────────────────────┐         WSS/HTTPS          ┌──────────────────────┐
│  React + TypeScript │ ◄──────────────────────► │  Nakama Server       │
│  (Node builds this) │   session, socket, RPC,   │  + runtime modules   │
│                     │   match, matchmaker      │  (game rules)        │
└─────────────────────┘                          └──────────────────────┘
```

- **React** sends: login, matchmaker tickets, match join, **move attempts**.
- **Nakama** returns: errors, match data, **broadcast game state**—never rely on client-side-only updates for truth.

## Node.js: what it is *not*

- It is **not** where the board or turn order is decided in production.
- If you add a small **Node BFF** later for non-Nakama concerns, that is **outside** this PRD; the PRD is satisfied entirely by **Nakama + React**.

## Version pinning (when you implement)

Document in the root `README` or `package.json` engines:

- Node LTS for the frontend toolchain
- Nakama version compatible with your module API
- Docker Compose file version for local parity with production

This avoids “works on my machine” drift between developers and cloud.
