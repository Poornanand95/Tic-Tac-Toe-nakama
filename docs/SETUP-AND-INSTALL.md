# Setup and installation

## Prerequisites

- **Docker** and **Docker Compose** (for Nakama + PostgreSQL)
- **Node.js** LTS + npm (for the React client)
- **Git**

## Repository layout

```
/
  client/              # React + TypeScript (Vite)
  nakama/modules/      # Lua runtime loaded by Nakama (--runtime.path)
  docker-compose.yml   # postgres + nakama (+ optional client profile)
  docs/
  README.md
```

## Local development

### 1. Start Nakama

From the repository root:

```bash
docker compose up -d
```

- HTTP API: `http://127.0.0.1:7350`
- Console: `http://127.0.0.1:7351` (default credentials are often `admin` / `password` — change for any shared environment)

Runtime modules are mounted from `./nakama` into the container; Lua files live under `nakama/modules/`.

### 2. Configure the client (optional)

```bash
cp client/.env.example client/.env
```

Edit `client/.env` if Nakama is not on `127.0.0.1:7350` (e.g. LAN IP for phone testing).

### 3. Install and run the client

```bash
cd client
npm install
npm run dev
```

Use **Connect**, then **Find match**. For a two-player test, open a second window (or incognito) and repeat so two players queue together.

### 4. Optional: build client only

```bash
cd client
npm run build
```

Output: `client/dist/`.

### 5. Optional: client container

From the repo root:

```bash
docker compose --profile client up -d --build
```

Serves the built SPA on port **3000**. Rebuild with build-args if the Nakama host/port in the bundle must change.

## Verifying the stack

- Nakama health: `docker compose ps` shows `gaming-nakama` healthy.
- Client: no console errors after **Connect**; matchmaking returns a match and the board updates from server messages (opcode 1).

## Production parity

- Use the **same major Nakama version** locally and in production.
- Build the client with production `VITE_NAKAMA_*` values (HTTPS/WSS in production).
- Do not embed privileged server keys in the frontend bundle.
