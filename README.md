# HotFix

HotFix is a two-sided mobile marketplace for customers and service providers.
This repository is a pnpm monorepo containing the Expo app, shared TypeScript
packages, Supabase resources, and project documentation.

## Prerequisites

- Node.js 20.19.4 or newer
- pnpm 10
- Supabase CLI (for local backend development)
- Expo Go or an iOS/Android simulator (to run the mobile app)

## Getting started

```sh
pnpm install
Copy-Item .env.example apps/mobile/.env
pnpm dev
```

The `Copy-Item` command is for PowerShell. On macOS/Linux, use:

```sh
cp .env.example apps/mobile/.env
```

Replace the example values with your local project settings. Never commit real
credentials. The app reads its public Expo variables from `apps/mobile/.env`.
`EXPO_PUBLIC_APP_ENV` selects the app configuration: use `dev` for development
(the default) or `prod` for production builds. You can also start the app
directly with `pnpm --filter mobile start` and typecheck it with
`pnpm --filter mobile typecheck`.
Supabase Edge Function secrets should be supplied through the Supabase CLI or
your deployment environment, not committed to `.env` files.

## Workspace commands

| Command                | Description                              |
| ---------------------- | ---------------------------------------- |
| `pnpm dev`             | Start the Expo development server        |
| `pnpm lint`            | Lint workspace source files              |
| `pnpm typecheck`       | Typecheck workspace packages             |
| `pnpm format`          | Format supported files with Prettier     |
| `pnpm format:check`    | Check formatting without modifying files |
| `pnpm supabase:start`  | Start the local Supabase stack           |
| `pnpm supabase:stop`   | Stop the local Supabase stack            |
| `pnpm supabase:status` | Show local Supabase service status       |

Supabase local configuration is in `supabase/config.toml`. Database migrations
belong in `supabase/migrations/`, and local seed data belongs in
`supabase/seed.sql`.

## Repository layout

- `apps/mobile/` — Expo React Native application
- `packages/shared/` — shared TypeScript types and Zod schemas
- `supabase/` — local configuration, migrations, seed data, and Edge Functions
- `docs/` — architecture and project notes

## Git hooks

Husky installs a pre-commit hook that formats staged files, then runs the
workspace lint and typecheck commands. Run `pnpm install` after cloning to
activate the hook.
