# Architecture and design decisions

## Goal

A **server-authoritative** Tic-Tac-Toe game: the client is a **thin view** over Nakama; the server is the **single source of truth** for rules and state.

## High-level architecture

```mermaid
flowchart TB
  subgraph client [Browser / Mobile Web]
    UI[React UI]
    NKClient[Nakama JS Client]
    UI --> NKClient
  end

  subgraph nakama [Nakama]
    API[HTTP API - Auth RPC]
    RT[Realtime - Socket]
    MM[Matchmaker]
    MH[Match Handler Module]
    API --> MH
    RT --> MH
    MM --> MH
  end

  subgraph data [Data layer]
    PG[(PostgreSQL)]
    RD[(Redis)]
  end

  NKClient --> API
  NKClient --> RT
  MH --> PG
  MH --> RD
```

## Trust model

| Component | Trust level |
|-----------|-------------|
| React UI | **Untrusted** — can be modified in DevTools. |
| Nakama match module | **Trusted** — validates every move, owns state. |
| Network | **Untrusted** — treat every message as an attempt; validate. |

## State ownership

- **Authoritative state** lives in the **match handler** (in-memory per active match), updated only by validated events.
- **Persistence** (if you save finished games for history) uses Nakama **storage** or DB via server APIs—not direct client writes to “win” records without validation.

## Key design decisions (simple rationale)

1. **Nakama Match runtime for rules**  
   Keeps all rule logic in one place, same process as realtime—low latency, clear lifecycle (`match_init` → `match_loop` → leave).

2. **Broadcast after mutation**  
   Both players always receive the **same** structured state from the server after a valid move—no client-side merge of conflicting updates.

3. **Matchmaker for auto pairing**  
   Nakama’s built-in matchmaker satisfies “pair two strangers” without a custom queue service.

4. **React only renders server truth**  
   Optimistic UI (e.g. show X immediately) is optional polish; **authoritative** update still comes from the server broadcast—if rejected, UI rolls back.

5. **Node.js only on the client build**  
   Avoids duplicating game logic in two languages; reduces cheating surface and maintenance.

## Scalability (PRD: concurrent games)

- Each match is independent; Nakama can run **multiple processes** behind a load balancer with **sticky** realtime connections or compatible deployment patterns (see Nakama clustering docs for your version).
- **Isolation**: no global static board in your module—state keyed by `match_id` / match context only.

## Security notes (minimal PRD set)

- Use **server key** only on server-side tooling if ever needed; client uses **public** defaults appropriate for game clients (Nakama documents key usage).
- **Never** expose admin API keys in the frontend bundle.
- Use **HTTPS/WSS** in production.

This document stays aligned with the PRD; operational hardening beyond that is optional.
