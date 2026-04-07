# Deployment (Nakama + frontend)

## Overview

| Piece | Typical approach |
|-------|------------------|
| **Nakama** | Docker on a VM (AWS EC2, GCP Compute, Azure VM, DigitalOcean Droplet) or Kubernetes (EKS/GKE/AKS). |
| **PostgreSQL** | Managed DB or container next to Nakama (not publicly exposed). |
| **Redis** | Managed or container; required for many Nakama deployments. |
| **Frontend (React)** | Static hosting with HTTPS: S3+CloudFront, Netlify, Vercel, Cloudflare Pages, etc. |

## Endpoints you must expose

- **HTTPS**: Nakama API (default **7350** in dev; use **443** with reverse proxy in prod).
- **Secure WebSocket (WSS)**: Same host/port as API for realtime (client uses `secure: true` in production).

Document for reviewers:

- **Public base URL** of Nakama, e.g. `https://nakama.yourdomain.com`
- Whether you use a **path prefix** or root (keep client config in sync)

## Configuration (high level)

Values typically set via environment or `config.yml` (exact keys depend on Nakama version):

- Database connection string (Postgres)
- Redis address
- Console / API keys (protect **server** keys; never commit secrets)
- **Domain / TLS** via reverse proxy (Caddy, nginx, ALB)

## Frontend deployment

1. Build: `npm run build` (or `pnpm build`) producing static assets.
2. Upload to host; set **environment variables** at build time for:
   - Nakama **host**
   - **Server key** usage: follow Nakama docs—usually **do not** embed privileged keys in the browser; use patterns intended for game clients.

## CORS and WebSocket

- Configure Nakama / proxy so the **browser origin** of your React app is allowed for API and socket, per Nakama documentation for your version.

## Health and operations

- Monitor Nakama process, Postgres, Redis.
- Backups: Postgres snapshots for user data and optional storage.

## What to put in the README for assessors

- Exact **cloud provider** and **region**
- **URL** of deployed game
- **Nakama API/WebSocket URL**
- How to create a test account or use anonymous auth (if applicable)

This document intentionally avoids vendor-specific click paths; use your provider’s Docker/Kubernetes guides alongside [Nakama’s deployment docs](https://heroiclabs.com/docs/nakama/getting-started/install/docker/).
