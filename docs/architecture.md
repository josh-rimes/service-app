# Architecture

## Workspace boundaries

- `apps/mobile` is the Expo React Native client for customers and providers.
- `packages/shared` contains TypeScript types and Zod schemas shared by the app
  and backend-facing code.
- `supabase` owns Postgres migrations, local seed data, project configuration,
  and Edge Functions.
- `docs` contains architecture and operational notes.

## Service integrations

Supabase provides authentication, Postgres data, file storage, realtime updates,
and Edge Functions. The approved marketplace model and local setup are described
in [data-model.md](./data-model.md) and [local-supabase.md](./local-supabase.md).
Stripe Connect is planned for marketplace payments. TanStack Query and Zustand
are reserved for server and local client state respectively. React Hook Form
and Zod will handle form validation. Sentry and PostHog are planned for error
reporting and product analytics.
