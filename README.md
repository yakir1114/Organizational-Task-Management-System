# Organizational Task Management System

Hierarchy-based organizational task management (MVP). Managers create, assign, and
monitor tasks for their subordinates, with a visual org tree, hierarchy-derived
permissions, and a full append-only audit log.

See the planning docs:

- `מסמך_תכנון_מערכת_ניהול_משימות.md` — full design (Hebrew).
- `CLAUDE_CODE_הנחיות_פתיחה.md` — build brief / core rules.
- `schema.sql` — reference PostgreSQL schema (the Prisma schema mirrors it).

## Stack

- **Monorepo:** pnpm workspaces — `apps/api`, `apps/web`, `packages/shared`.
- **Backend:** NestJS (TypeScript) + Prisma + PostgreSQL.
- **Frontend:** React + Vite (full RTL, Hebrew) — added in a later milestone.
- **Auth:** username + password + JWT (pluggable, isolated `modules/auth`).

## Prerequisites

- Node.js >= 20
- pnpm (`npm install -g pnpm`)
- Docker (for local PostgreSQL)

## Getting started

```bash
# 1. Install dependencies
pnpm install

# 2. Configure env
cp .env.example .env                  # root: docker-compose (POSTGRES_*) + web
cp apps/api/.env.example apps/api/.env # API: DATABASE_URL, JWT, super_admin seed

# 3. Start PostgreSQL
pnpm db:up

# 4. Build shared types
pnpm --filter @tms/shared build

# 5. Generate Prisma client + run migrations
pnpm --filter @tms/api prisma:generate
pnpm --filter @tms/api db:migrate

# 6. Seed the initial super_admin
pnpm --filter @tms/api db:seed

# 7. Run the API (http://localhost:3000/api)
pnpm api:dev
```

Health check: `GET http://localhost:3000/api/health`.

## Build order (milestones)

1. **Infrastructure** — monorepo, docker Postgres, shared enums/types, NestJS + Prisma + migrations. ✅
2. Auth + Users (JWT, super_admin seed, user CRUD, deactivation).
3. Hierarchy (`HierarchyService`: subtree / ancestors / isInSubtree, scope guards).
4. Tasks + Comments (CRUD, status changes by permission).
5. Assignment requests + Transfers (request → approval flows).
6. Audit interceptor (auto-log every action).
7. Frontend (login, interactive tree view, task cards, request flows).
