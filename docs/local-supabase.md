# Local Supabase development

Supabase is already initialized for this repository in `supabase/config.toml`.
These commands use the Supabase CLI ephemerally, so no project dependency is
added:

```powershell
npx --yes supabase start
npx --yes supabase db reset
```

`start` launches the local stack with Docker Desktop. `db reset` recreates the
local database, applies every migration, and loads `supabase/seed.sql`. Seeded
users use reserved `.invalid` email addresses and are local fixtures, not
accounts with working credentials.

Generate the shared TypeScript database types after starting or resetting the
stack:

```powershell
npx --yes supabase gen types typescript --schema public |
  Set-Content -Encoding utf8 packages/shared/src/database.types.ts
pnpm exec prettier --write packages/shared/src/database.types.ts
```

## RLS smoke test

After `db reset`, run the multi-statement RLS test through the local Postgres
container:

```powershell
Get-Content -Raw supabase/verify-rls.sql |
  docker exec -i supabase_db_hotfix psql -U postgres -d postgres -v ON_ERROR_STOP=1
```

The script switches to the `authenticated` database role with each seeded
user's local JWT subject claim and returns boolean checks. All checks should be
`true`:

- A new Auth user creates its matching profile with the selected account type.
- Provider can read an open job, but not another customer's draft.
- Provider can read the exact address only for their own booking.
- An unrelated customer cannot read another customer's job or booking address,
  or update that customer's job.
- The booking customer can read their own open job and exact address.
- Job coordinates are coarsened before storage and remain coarsened to providers.

The test transaction rolls back its attempted update and all role/claim changes.
