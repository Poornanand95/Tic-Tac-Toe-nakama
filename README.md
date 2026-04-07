# Multiplayer Tic-Tac-Toe (Nakama)

Server-authoritative multiplayer Tic-Tac-Toe using **Nakama** for realtime, matchmaking, and game logic. The **web client** is **React + TypeScript** (Vite). Game rules live in **Lua** under `nakama/modules/`.

## Monorepo layout

| Path | Purpose |
|------|---------|
| `client/` | React app (`npm run dev`) |
| `nakama/modules/` | Lua runtime (`main.lua`, `tic_tac_toe.lua`) |
| `docker-compose.yml` | PostgreSQL + Nakama (loads `./nakama` as `/nakama/data`) |

## Quick start (local)

1. **Nakama stack** (from repo root):

   ```bash
   docker compose up -d
   ```

   - API: `http://127.0.0.1:7350`
   - Console: `http://127.0.0.1:7351` (default `admin` / `password`)

2. **Client** (separate terminal):

   ```bash
   cd client && npm install && npm run dev
   ```

   Open the printed URL, click **Connect**, then **Find match** (use two browsers or an incognito window to test both players).

3. **Env** (optional): copy `client/.env.example` to `client/.env` and adjust if Nakama is not on `127.0.0.1:7350`.

### Optional: client in Docker

```bash
docker compose --profile client up -d --build
```

UI: `http://127.0.0.1:3000` — the app still expects Nakama at `127.0.0.1:7350` unless you rebuild with different `VITE_NAKAMA_*` build args.

Root shortcuts: `npm run dev:client`, `npm run docker:up`, `npm run docker:up:all`.

---

## Documentation index

| Document | Purpose |
|----------|---------|
| [docs/PRD-MAPPING.md](docs/PRD-MAPPING.md) | PRD → implementation |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | System design |
| [docs/TECH-STACK.md](docs/TECH-STACK.md) | Stack roles |
| [docs/NAKAMA-GAME-LOGIC.md](docs/NAKAMA-GAME-LOGIC.md) | Server moves & broadcasts |
| [docs/MATCHMAKING.md](docs/MATCHMAKING.md) | Matchmaking & disconnects |
| [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) | Production deployment |
| [docs/SETUP-AND-INSTALL.md](docs/SETUP-AND-INSTALL.md) | Detailed setup |

---

## Deliverables (PRD checklist)

- [x] Source code (client + Nakama modules)
- [ ] Deployed game URL
- [ ] Public Nakama endpoint documented
- [x] README + docs baseline

---

## License / usage

Add a license when you publish the repository.
