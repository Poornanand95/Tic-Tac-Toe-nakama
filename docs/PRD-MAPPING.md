# PRD mapping (requirements → solution)

This document ties each **Product Requirements Document (PRD)** item to a **concrete, minimal** solution. Anything not listed in the PRD is intentionally out of core scope (see [OPTIONAL-FEATURES.md](OPTIONAL-FEATURES.md) for bonuses only).

---

## Frontend

| PRD | How we solve it |
|-----|-----------------|
| Preferred stack (React, etc.) | **React + TypeScript** SPA. |
| Responsive, mobile-optimized UI | CSS layout with mobile-first breakpoints; touch-friendly controls; no desktop-only assumptions. |
| Real-time game state updates | **Nakama socket**: subscribe to match / receive **authoritative state** pushed from server after each valid move. |
| Player information & match status | UI reads **user display name / id** from Nakama session; match status (waiting, your turn, opponent turn, finished, draw) derived from **server messages** only. |

**Rule:** The UI never “trusts” local board clicks as final; it sends **intent** (move request); the server applies or rejects and sends the new state.

---

## Backend (Nakama)

### Server-authoritative game logic

| PRD | How we solve it |
|-----|-----------------|
| All game state on server | Board, current player, winner, draw stored in **match state** inside Nakama’s **Match** handler (runtime module). |
| Validate moves server-side | On `match_loop` / move message: check turn, cell empty, game not over; reject invalid messages. |
| Prevent cheating | Clients cannot write game state directly; only **RPC or match messages** the module validates. |
| Broadcast validated updates | After a valid mutation, call match **broadcast** so both participants receive the same payload. |

### Matchmaking system

| PRD | How we solve it |
|-----|-----------------|
| Create new game rooms | **Authoritative match** created when two players are paired, or **named match** / party flow per Nakama patterns (documented in [MATCHMAKING.md](MATCHMAKING.md)). |
| Automatic matchmaking | **Matchmaker** API: two players submit requests with same properties → Nakama pairs them → match starts. |
| Room discovery & joining | **Match listing** or **matchmaker** with ticket; optional **storage** or **channel** for “open rooms” if you expose a simple list (still server-mediated). |
| Connections & disconnections | **Match leave / presence** events in the match handler: mark player disconnected; optional auto-forfeit after timeout (core: graceful handling; detailed policy in [MATCHMAKING.md](MATCHMAKING.md)). |

### Concurrent games & isolation

| PRD | How we solve it |
|-----|-----------------|
| Multiple simultaneous sessions | Each **match id** is isolated; state is per-match in the handler. Nakama scales with horizontal pods + shared DB (deployment in [DEPLOYMENT.md](DEPLOYMENT.md)). |
| Room isolation | No shared mutable state between matches in application logic. |

---

## Deployment

| PRD | How we solve it |
|-----|-----------------|
| Nakama on a cloud provider | VM, Kubernetes, or managed path; **Docker** image for Nakama + Postgres + Redis (reference layout in [DEPLOYMENT.md](DEPLOYMENT.md)). |
| Frontend publicly accessible | Static hosting (S3+CloudFront, Netlify, Vercel, etc.) with env for **Nakama URL** and keys. |
| Documentation | This repo: setup, architecture, deployment, config, testing. |

---

## Optional (bonus only)

Not required for “core” PRD sign-off. See [OPTIONAL-FEATURES.md](OPTIONAL-FEATURES.md):

- Leaderboard (storage + leaderboard APIs)
- Timer mode + forfeit on timeout + mode selection in matchmaker
- Extra polish on concurrent load (same as core isolation + infra scaling)

---

## Out of scope (not in PRD)

- Custom Node.js **game** server replacing Nakama logic
- Unrelated social features, chat beyond what’s needed for match status
- Non–Tic-Tac-Toe game modes

This keeps the project reviewable against a single clear PRD.
