create extension if not exists postgis with schema extensions;
create extension if not exists pg_trgm with schema extensions;

create type public.account_type as enum ('customer', 'provider');
create type public.provider_verification_status as enum (
  'pending',
  'verified',
  'rejected'
);
create type public.job_status as enum (
  'draft',
  'open',
  'quoted',
  'accepted',
  'in_progress',
  'completed',
  'cancelled',
  'expired'
);
create type public.quote_status as enum (
  'pending',
  'accepted',
  'declined',
  'withdrawn',
  'expired'
);
create type public.booking_status as enum (
  'confirmed',
  'in_progress',
  'completed',
  'cancelled',
  'disputed'
);
create type public.review_status as enum ('pending', 'published', 'hidden');
create type public.payment_status as enum (
  'requires_payment',
  'processing',
  'held',
  'released',
  'failed',
  'requires_refund',
  'refunded',
  'disputed'
);

create table public.profiles (
  id uuid primary key references auth.users (id) on delete restrict,
  account_type public.account_type not null,
  display_name text not null check (length(trim(display_name)) > 0),
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.provider_profiles (
  user_id uuid primary key references public.profiles (id) on delete restrict,
  business_name text not null check (length(trim(business_name)) > 0),
  bio text,
  verification_status public.provider_verification_status not null default 'pending',
  is_active boolean not null default true,
  service_location extensions.geography(point, 4326),
  service_radius_m integer check (service_radius_m is null or service_radius_m > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid references public.categories (id) on delete restrict,
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name text not null check (length(trim(name)) > 0),
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.jobs (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles (id) on delete restrict,
  title text not null check (length(trim(title)) > 0),
  description text not null check (length(trim(description)) > 0),
  status public.job_status not null default 'draft',
  location extensions.geography(point, 4326),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, customer_id)
);

create table public.job_categories (
  job_id uuid not null references public.jobs (id) on delete cascade,
  category_id uuid not null references public.categories (id) on delete restrict,
  created_at timestamptz not null default now(),
  primary key (job_id, category_id)
);

create table public.provider_categories (
  provider_id uuid not null references public.provider_profiles (user_id) on delete cascade,
  category_id uuid not null references public.categories (id) on delete restrict,
  created_at timestamptz not null default now(),
  primary key (provider_id, category_id)
);

create table public.quotes (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs (id) on delete restrict,
  provider_id uuid not null references public.provider_profiles (user_id) on delete restrict,
  amount_minor bigint not null check (amount_minor > 0),
  currency text not null check (currency ~ '^[A-Z]{3}$'),
  scope text not null check (length(trim(scope)) > 0),
  expires_at timestamptz,
  status public.quote_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (job_id, provider_id),
  unique (id, job_id, provider_id)
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null unique,
  quote_id uuid not null unique,
  customer_id uuid not null,
  provider_id uuid not null,
  agreed_amount_minor bigint not null check (agreed_amount_minor > 0),
  currency text not null check (currency ~ '^[A-Z]{3}$'),
  agreed_scope text not null check (length(trim(agreed_scope)) > 0),
  status public.booking_status not null default 'confirmed',
  scheduled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (job_id, customer_id)
    references public.jobs (id, customer_id) on delete restrict,
  foreign key (quote_id, job_id, provider_id)
    references public.quotes (id, job_id, provider_id) on delete restrict
);

create table public.booking_private_details (
  booking_id uuid primary key references public.bookings (id) on delete restrict,
  address_line_1 text not null check (length(trim(address_line_1)) > 0),
  address_line_2 text,
  city text not null check (length(trim(city)) > 0),
  postal_code text not null check (length(trim(postal_code)) > 0),
  access_instructions text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.booking_evidence (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings (id) on delete restrict,
  uploaded_by uuid not null references public.profiles (id) on delete restrict,
  storage_path text not null unique,
  mime_type text not null check (mime_type like 'image/%'),
  caption text,
  created_at timestamptz not null default now(),
  check (
    split_part(storage_path, '/', 1) = booking_id::text
    and split_part(storage_path, '/', 2) = uploaded_by::text
    and split_part(storage_path, '/', 3) <> ''
    and split_part(storage_path, '/', 4) = ''
  )
);

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings (id) on delete restrict,
  reviewer_id uuid not null references public.profiles (id) on delete restrict,
  reviewee_id uuid not null references public.profiles (id) on delete restrict,
  rating smallint not null check (rating between 1 and 5),
  body text,
  status public.review_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (reviewer_id <> reviewee_id),
  unique (booking_id, reviewer_id)
);

create table public.conversations (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null,
  customer_id uuid not null,
  provider_id uuid not null references public.provider_profiles (user_id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (job_id, customer_id)
    references public.jobs (id, customer_id) on delete restrict,
  unique (job_id, provider_id),
  unique (id, job_id, provider_id)
);

create table public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations (id) on delete restrict,
  sender_id uuid not null references public.profiles (id) on delete restrict,
  body text,
  attachment_path text,
  created_at timestamptz not null default now(),
  read_at timestamptz,
  check (
    (body is not null and length(trim(body)) > 0)
    or attachment_path is not null
  ),
  check (
    attachment_path is null
    or (
      split_part(attachment_path, '/', 1) = conversation_id::text
      and split_part(attachment_path, '/', 2) = sender_id::text
      and split_part(attachment_path, '/', 3) <> ''
      and split_part(attachment_path, '/', 4) = ''
    )
  )
);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings (id) on delete restrict,
  payment_intent_id text unique,
  transfer_id text unique,
  amount_minor bigint not null check (amount_minor > 0),
  platform_fee_minor bigint not null default 0
    check (platform_fee_minor >= 0 and platform_fee_minor <= amount_minor),
  currency text not null check (currency ~ '^[A-Z]{3}$'),
  status public.payment_status not null default 'requires_payment',
  completion_confirmed_at timestamptz,
  release_after timestamptz,
  disputed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index provider_profiles_service_location_gist
  on public.provider_profiles using gist (service_location);
create index jobs_location_gist on public.jobs using gist (location);
create index jobs_title_trgm on public.jobs using gin (title extensions.gin_trgm_ops);
create index jobs_description_trgm
  on public.jobs using gin (description extensions.gin_trgm_ops);
create index jobs_customer_status on public.jobs (customer_id, status);
create index job_categories_category on public.job_categories (category_id);
create index provider_categories_category on public.provider_categories (category_id);
create index quotes_provider_status on public.quotes (provider_id, status);
create index bookings_customer_status on public.bookings (customer_id, status);
create index bookings_provider_status on public.bookings (provider_id, status);
create index booking_evidence_booking_created
  on public.booking_evidence (booking_id, created_at);
create index reviews_reviewee_status on public.reviews (reviewee_id, status);
create index conversations_customer on public.conversations (customer_id);
create index conversations_provider on public.conversations (provider_id);
create index messages_conversation_created
  on public.messages (conversation_id, created_at);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create or replace function public.coarsen_marketplace_location(p_location extensions.geography)
returns extensions.geography
language sql
immutable
set search_path = ''
as $$
  select case
    when p_location is null then null
    else extensions.st_setsrid(
      extensions.st_makepoint(
        round(extensions.st_x(p_location::extensions.geometry)::numeric, 2)::double precision,
        round(extensions.st_y(p_location::extensions.geometry)::numeric, 2)::double precision
      ),
      4326
    )::extensions.geography
  end;
$$;

create or replace function public.coarsen_job_location()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.location := public.coarsen_marketplace_location(new.location);
  return new;
end;
$$;

create or replace function public.coarsen_provider_location()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.service_location := public.coarsen_marketplace_location(new.service_location);
  return new;
end;
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_account_type text := coalesce(new.raw_user_meta_data ->> 'account_type', 'customer');
  v_display_name text;
begin
  if v_account_type not in ('customer', 'provider') then
    raise exception 'Invalid account_type in signup metadata';
  end if;

  v_display_name := coalesce(
    nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
    nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
    'HotFix user'
  );

  insert into public.profiles (id, account_type, display_name)
  values (new.id, v_account_type::public.account_type, v_display_name)
  on conflict (id) do nothing;

  return new;
end;
$$;

create or replace function public.is_customer(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = p_user_id
      and p.account_type = 'customer'::public.account_type
  );
$$;

create or replace function public.is_provider(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = p_user_id
      and p.account_type = 'provider'::public.account_type
  );
$$;

create or replace function public.can_read_job(p_job_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.jobs j
    where j.id = p_job_id
      and (
        j.customer_id = auth.uid()
        or (
          public.is_provider(auth.uid())
          and j.status in ('open'::public.job_status, 'quoted'::public.job_status)
        )
        or exists (
          select 1 from public.bookings b
          where b.job_id = j.id
            and auth.uid() in (b.customer_id, b.provider_id)
        )
      )
  );
$$;

create or replace function public.can_manage_job(p_job_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.jobs j
    where j.id = p_job_id
      and j.customer_id = auth.uid()
      and j.status in ('draft'::public.job_status, 'open'::public.job_status)
  );
$$;

create or replace function public.is_booking_participant(p_booking_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.bookings b
    where b.id = p_booking_id
      and auth.uid() in (b.customer_id, b.provider_id)
  );
$$;

create or replace function public.is_booking_participant_user(
  p_booking_id uuid,
  p_user_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() in (
    select b.customer_id from public.bookings b
    where b.id = p_booking_id
    union
    select b.provider_id from public.bookings b
    where b.id = p_booking_id
  )
  and exists (
    select 1 from public.bookings b
    where b.id = p_booking_id
      and p_user_id in (b.customer_id, b.provider_id)
  );
$$;

create or replace function public.is_booking_customer(p_booking_id uuid, p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.bookings b
    where b.id = p_booking_id
      and b.customer_id = p_user_id
      and p_user_id = auth.uid()
  );
$$;

create or replace function public.is_booking_completed(p_booking_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.bookings b
    where b.id = p_booking_id
      and auth.uid() in (b.customer_id, b.provider_id)
      and b.status = 'completed'::public.booking_status
  );
$$;

create or replace function public.is_conversation_participant(p_conversation_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.conversations c
    where c.id = p_conversation_id
      and auth.uid() in (c.customer_id, c.provider_id)
  );
$$;

create or replace function public.sync_job_quote_status()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_job_id uuid := coalesce(new.job_id, old.job_id);
begin
  if tg_op = 'INSERT' then
    update public.jobs
    set status = 'quoted'::public.job_status
    where id = new.job_id and status = 'open'::public.job_status;
  elsif new.status <> 'pending'::public.quote_status then
    update public.jobs
    set status = 'open'::public.job_status
    where id = v_job_id
      and status = 'quoted'::public.job_status
      and not exists (
        select 1 from public.quotes q
        where q.job_id = v_job_id
          and q.status = 'pending'::public.quote_status
      );
  end if;

  return null;
end;
$$;

create or replace function public.guard_payment_status()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.status = old.status then
    return new;
  end if;

  if not (
    (old.status = 'requires_payment' and new.status in (
      'processing', 'failed', 'requires_refund', 'disputed'
    ))
    or (old.status = 'processing' and new.status in (
      'held', 'failed', 'requires_refund', 'disputed'
    ))
    or (old.status = 'held' and new.status in (
      'released', 'requires_refund', 'disputed'
    ))
    or (old.status = 'disputed' and new.status in (
      'held', 'released', 'requires_refund', 'refunded'
    ))
    or (old.status = 'requires_refund' and new.status in (
      'refunded', 'failed'
    ))
    or (old.status = 'failed' and new.status in (
      'processing', 'requires_refund'
    ))
  ) then
    raise exception 'Invalid payment status transition: % -> %', old.status, new.status;
  end if;

  if new.status = 'released' then
    if new.release_after is null or new.release_after > now() then
      raise exception 'Payment cannot be released before its release_after time';
    end if;
    if exists (
      select 1 from public.bookings b
      where b.id = new.booking_id
        and b.status = 'disputed'::public.booking_status
    ) then
      raise exception 'Payment cannot be released while its booking is disputed';
    end if;
    if new.transfer_id is null then
      raise exception 'A Stripe transfer ID is required before release';
    end if;
  end if;

  return new;
end;
$$;

create or replace function public.publish_job(p_job_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.jobs j
  set status = 'open'::public.job_status
  where j.id = p_job_id
    and j.customer_id = auth.uid()
    and j.status = 'draft'::public.job_status
    and exists (
      select 1 from public.job_categories jc
      join public.categories c on c.id = jc.category_id and c.is_active
      where jc.job_id = j.id
    );

  if not found then
    raise exception 'Job must be your draft and have at least one active category';
  end if;
end;
$$;

create or replace function public.cancel_job(p_job_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.jobs
  set status = 'cancelled'::public.job_status
  where id = p_job_id
    and customer_id = auth.uid()
    and status in (
      'draft'::public.job_status,
      'open'::public.job_status,
      'quoted'::public.job_status
    );

  if not found then
    raise exception 'Job cannot be cancelled by this user';
  end if;

  update public.quotes
  set status = 'withdrawn'::public.quote_status
  where job_id = p_job_id
    and status = 'pending'::public.quote_status;
end;
$$;

create or replace function public.withdraw_quote(p_quote_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.quotes
  set status = 'withdrawn'::public.quote_status
  where id = p_quote_id
    and provider_id = auth.uid()
    and status = 'pending'::public.quote_status;

  if not found then
    raise exception 'Quote cannot be withdrawn by this user';
  end if;
end;
$$;

create or replace function public.accept_quote(p_quote_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_job_id uuid;
  v_customer_id uuid;
  v_provider_id uuid;
  v_amount_minor bigint;
  v_currency text;
  v_scope text;
  v_quote_status public.quote_status;
  v_job_status public.job_status;
  v_booking_id uuid;
begin
  select q.job_id, j.customer_id, q.provider_id, q.amount_minor, q.currency,
         q.scope, q.status, j.status
  into v_job_id, v_customer_id, v_provider_id, v_amount_minor, v_currency,
       v_scope, v_quote_status, v_job_status
  from public.quotes q
  join public.jobs j on j.id = q.job_id
  where q.id = p_quote_id
  for update of q, j;

  if not found or v_customer_id <> auth.uid() then
    raise exception 'Quote not found or not owned by this customer';
  end if;
  if v_quote_status <> 'pending'::public.quote_status
    or (v_job_status not in ('open'::public.job_status, 'quoted'::public.job_status))
    or (select q.expires_at from public.quotes q where q.id = p_quote_id) <= now()
  then
    raise exception 'Quote is no longer available';
  end if;

  update public.jobs
  set status = 'accepted'::public.job_status
  where id = v_job_id;

  update public.quotes
  set status = case
    when id = p_quote_id then 'accepted'::public.quote_status
    else 'declined'::public.quote_status
  end
  where job_id = v_job_id
    and status = 'pending'::public.quote_status;

  insert into public.bookings (
    job_id, quote_id, customer_id, provider_id,
    agreed_amount_minor, currency, agreed_scope
  )
  values (
    v_job_id, p_quote_id, v_customer_id, v_provider_id,
    v_amount_minor, v_currency, v_scope
  )
  returning id into v_booking_id;

  insert into public.payments (
    booking_id, amount_minor, currency, status
  )
  values (
    v_booking_id, v_amount_minor, v_currency,
    'requires_payment'::public.payment_status
  );

  return v_booking_id;
end;
$$;

create or replace function public.start_booking(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.bookings b
  set status = 'in_progress'::public.booking_status
  where b.id = p_booking_id
    and b.provider_id = auth.uid()
    and b.status = 'confirmed'::public.booking_status
    and exists (
      select 1 from public.payments p
      where p.booking_id = b.id
        and p.status = 'held'::public.payment_status
    );

  if not found then
    raise exception 'Booking cannot be started by this provider';
  end if;

  update public.jobs j
  set status = 'in_progress'::public.job_status
  from public.bookings b
  where b.id = p_booking_id and j.id = b.job_id;
end;
$$;

create or replace function public.confirm_booking_completion(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.bookings
  set status = 'completed'::public.booking_status
  where id = p_booking_id
    and customer_id = auth.uid()
    and status = 'in_progress'::public.booking_status;

  if not found then
    raise exception 'Only the customer can confirm an in-progress booking';
  end if;

  update public.jobs j
  set status = 'completed'::public.job_status
  from public.bookings b
  where b.id = p_booking_id and j.id = b.job_id;

  update public.payments
  set completion_confirmed_at = now(),
      release_after = now() + interval '3 days'
  where booking_id = p_booking_id
    and status = 'held'::public.payment_status;

  if not found then
    raise exception 'Payment must be held before completion can be confirmed';
  end if;
end;
$$;

create or replace function public.raise_booking_dispute(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.bookings
  set status = 'disputed'::public.booking_status
  where id = p_booking_id
    and auth.uid() in (customer_id, provider_id)
    and status in (
      'confirmed'::public.booking_status,
      'in_progress'::public.booking_status,
      'completed'::public.booking_status
    )
    and exists (
      select 1 from public.payments p
      where p.booking_id = p_booking_id
        and p.status in (
          'requires_payment'::public.payment_status,
          'processing'::public.payment_status,
          'held'::public.payment_status
        )
    );

  if not found then
    raise exception 'Booking cannot be disputed by this user';
  end if;

  update public.payments
  set status = 'disputed'::public.payment_status,
      disputed_at = now()
  where booking_id = p_booking_id
    and status in (
      'requires_payment'::public.payment_status,
      'processing'::public.payment_status,
      'held'::public.payment_status
    );
end;
$$;

create or replace function public.cancel_booking(p_booking_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.bookings
  set status = 'cancelled'::public.booking_status
  where id = p_booking_id
    and auth.uid() in (customer_id, provider_id)
    and status = 'confirmed'::public.booking_status;

  if not found then
    raise exception 'Only a participant can cancel before work starts';
  end if;

  update public.payments
  set status = 'requires_refund', release_after = null
  where booking_id = p_booking_id
    and status in (
      'requires_payment'::public.payment_status,
      'processing'::public.payment_status,
      'held'::public.payment_status
    );
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create trigger coarsen_job_location_before_write
  before insert or update of location on public.jobs
  for each row execute function public.coarsen_job_location();
create trigger coarsen_provider_location_before_write
  before insert or update of service_location on public.provider_profiles
  for each row execute function public.coarsen_provider_location();

do $$
declare
  v_table text;
begin
  foreach v_table in array array[
    'profiles',
    'provider_profiles',
    'categories',
    'jobs',
    'quotes',
    'bookings',
    'booking_private_details',
    'reviews',
    'conversations',
    'payments'
  ]
  loop
    execute format(
      'create trigger set_updated_at before update on public.%I '
      'for each row execute function public.set_updated_at()',
      v_table
    );
  end loop;
end;
$$;

create trigger sync_job_quote_status_after_insert
  after insert on public.quotes
  for each row execute function public.sync_job_quote_status();
create trigger sync_job_quote_status_after_update
  after update of status on public.quotes
  for each row execute function public.sync_job_quote_status();
create trigger guard_payment_status_before_update
  before update of status on public.payments
  for each row execute function public.guard_payment_status();

alter table public.profiles enable row level security;
alter table public.provider_profiles enable row level security;
alter table public.categories enable row level security;
alter table public.jobs enable row level security;
alter table public.job_categories enable row level security;
alter table public.provider_categories enable row level security;
alter table public.quotes enable row level security;
alter table public.bookings enable row level security;
alter table public.booking_private_details enable row level security;
alter table public.booking_evidence enable row level security;
alter table public.reviews enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.payments enable row level security;

revoke all on all tables in schema public from anon, authenticated;
grant all on all tables in schema public to service_role;

grant select on public.profiles to authenticated;
grant update (display_name, avatar_url) on public.profiles to authenticated;
create policy profiles_read_authenticated
  on public.profiles for select to authenticated
  using (auth.uid() is not null);
create policy profiles_update_self
  on public.profiles for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

grant select (
  user_id, business_name, bio, is_active, service_location,
  service_radius_m, created_at, updated_at
) on public.provider_profiles to authenticated;
grant insert (user_id, business_name, bio, is_active, service_location, service_radius_m)
  on public.provider_profiles to authenticated;
grant update (business_name, bio, is_active, service_location, service_radius_m)
  on public.provider_profiles to authenticated;
create policy provider_profiles_read
  on public.provider_profiles for select to authenticated
  using (
    user_id = auth.uid()
    or (is_active and verification_status = 'verified'::public.provider_verification_status)
  );
create policy provider_profiles_insert_self
  on public.provider_profiles for insert to authenticated
  with check (user_id = auth.uid() and public.is_provider(auth.uid()));
create policy provider_profiles_update_self
  on public.provider_profiles for update to authenticated
  using (user_id = auth.uid() and public.is_provider(auth.uid()))
  with check (user_id = auth.uid() and public.is_provider(auth.uid()));

grant select on public.categories to authenticated;
create policy categories_read_active
  on public.categories for select to authenticated
  using (is_active);

grant select, insert, delete on public.job_categories to authenticated;
create policy job_categories_read
  on public.job_categories for select to authenticated
  using (public.can_read_job(job_id));
create policy job_categories_insert
  on public.job_categories for insert to authenticated
  with check (
    public.can_manage_job(job_id)
    and exists (
      select 1 from public.categories c
      where c.id = category_id and c.is_active
    )
  );
create policy job_categories_delete
  on public.job_categories for delete to authenticated
  using (public.can_manage_job(job_id));

grant select, insert, delete on public.provider_categories to authenticated;
create policy provider_categories_read
  on public.provider_categories for select to authenticated
  using (
    exists (
      select 1 from public.provider_profiles pp
      where pp.user_id = provider_id and pp.is_active
    )
  );
create policy provider_categories_insert_self
  on public.provider_categories for insert to authenticated
  with check (
    provider_id = auth.uid()
    and public.is_provider(auth.uid())
    and exists (
      select 1 from public.categories c
      where c.id = category_id and c.is_active
    )
  );
create policy provider_categories_delete_self
  on public.provider_categories for delete to authenticated
  using (provider_id = auth.uid() and public.is_provider(auth.uid()));

grant select, insert on public.jobs to authenticated;
grant update (title, description, location) on public.jobs to authenticated;
create policy jobs_read
  on public.jobs for select to authenticated
  using (public.can_read_job(id));
create policy jobs_insert_customer
  on public.jobs for insert to authenticated
  with check (
    customer_id = auth.uid()
    and public.is_customer(auth.uid())
    and status = 'draft'::public.job_status
  );
create policy jobs_update_own_unaccepted
  on public.jobs for update to authenticated
  using (
    customer_id = auth.uid()
    and status in ('draft'::public.job_status, 'open'::public.job_status)
  )
  with check (
    customer_id = auth.uid()
    and status in ('draft'::public.job_status, 'open'::public.job_status)
  );

grant select, insert on public.quotes to authenticated;
grant update (amount_minor, currency, scope, expires_at) on public.quotes to authenticated;
create policy quotes_read_participants
  on public.quotes for select to authenticated
  using (
    provider_id = auth.uid()
    or exists (
      select 1 from public.jobs j
      where j.id = job_id and j.customer_id = auth.uid()
    )
  );
create policy quotes_insert_provider
  on public.quotes for insert to authenticated
  with check (
    provider_id = auth.uid()
    and public.is_provider(auth.uid())
    and exists (
      select 1 from public.jobs j
      where j.id = job_id
        and j.customer_id <> auth.uid()
        and j.status in ('open'::public.job_status, 'quoted'::public.job_status)
    )
  );
create policy quotes_update_own_pending
  on public.quotes for update to authenticated
  using (
    provider_id = auth.uid()
    and status = 'pending'::public.quote_status
    and exists (
      select 1 from public.jobs j
      where j.id = job_id
        and j.status in ('open'::public.job_status, 'quoted'::public.job_status)
    )
  )
  with check (
    provider_id = auth.uid()
    and status = 'pending'::public.quote_status
  );

grant select on public.bookings to authenticated;
create policy bookings_read_participants
  on public.bookings for select to authenticated
  using (auth.uid() in (customer_id, provider_id));

grant select, insert on public.booking_private_details to authenticated;
grant update (
  address_line_1, address_line_2, city, postal_code, access_instructions
) on public.booking_private_details to authenticated;
create policy booking_private_details_read_participants
  on public.booking_private_details for select to authenticated
  using (public.is_booking_participant(booking_id));
create policy booking_private_details_insert_customer
  on public.booking_private_details for insert to authenticated
  with check (public.is_booking_customer(booking_id, auth.uid()));
create policy booking_private_details_update_customer
  on public.booking_private_details for update to authenticated
  using (public.is_booking_customer(booking_id, auth.uid()))
  with check (public.is_booking_customer(booking_id, auth.uid()));

grant select, insert on public.booking_evidence to authenticated;
create policy booking_evidence_read_participants
  on public.booking_evidence for select to authenticated
  using (public.is_booking_participant(booking_id));
create policy booking_evidence_insert_participant
  on public.booking_evidence for insert to authenticated
  with check (
    uploaded_by = auth.uid()
    and public.is_booking_participant(booking_id)
  );

grant select, insert on public.reviews to authenticated;
create policy reviews_read_participants
  on public.reviews for select to authenticated
  using (
    public.is_booking_participant(booking_id)
    and (
      status <> 'hidden'::public.review_status
      or reviewer_id = auth.uid()
      or reviewee_id = auth.uid()
    )
  );
create policy reviews_insert_completed_participant
  on public.reviews for insert to authenticated
  with check (
    reviewer_id = auth.uid()
    and reviewee_id <> auth.uid()
    and public.is_booking_participant(booking_id)
    and public.is_booking_participant_user(booking_id, reviewee_id)
    and public.is_booking_completed(booking_id)
  );

grant select, insert on public.conversations to authenticated;
create policy conversations_read_participants
  on public.conversations for select to authenticated
  using (auth.uid() in (customer_id, provider_id));
create policy conversations_insert_participant
  on public.conversations for insert to authenticated
  with check (
    auth.uid() in (customer_id, provider_id)
    and public.is_customer(customer_id)
    and public.is_provider(provider_id)
    and exists (
      select 1 from public.jobs j
      where j.id = job_id
        and j.customer_id = conversations.customer_id
        and j.status in ('open'::public.job_status, 'quoted'::public.job_status)
    )
  );

grant select, insert on public.messages to authenticated;
grant update (read_at) on public.messages to authenticated;
create policy messages_read_participants
  on public.messages for select to authenticated
  using (public.is_conversation_participant(conversation_id));
create policy messages_insert_sender
  on public.messages for insert to authenticated
  with check (
    sender_id = auth.uid()
    and public.is_conversation_participant(conversation_id)
  );
create policy messages_mark_read
  on public.messages for update to authenticated
  using (
    sender_id <> auth.uid()
    and public.is_conversation_participant(conversation_id)
  )
  with check (
    sender_id <> auth.uid()
    and public.is_conversation_participant(conversation_id)
  );

grant select on public.payments to authenticated;
create policy payments_read_participants
  on public.payments for select to authenticated
  using (public.is_booking_participant(booking_id));

revoke all on function public.set_updated_at() from public, anon, authenticated;
revoke all on function public.coarsen_marketplace_location(extensions.geography)
  from public, anon, authenticated;
revoke all on function public.coarsen_job_location() from public, anon, authenticated;
revoke all on function public.coarsen_provider_location() from public, anon, authenticated;
revoke all on function public.handle_new_user() from public, anon, authenticated;
revoke all on function public.sync_job_quote_status() from public, anon, authenticated;
revoke all on function public.guard_payment_status() from public, anon, authenticated;
revoke all on function public.is_customer(uuid) from public, anon;
revoke all on function public.is_provider(uuid) from public, anon;
revoke all on function public.can_read_job(uuid) from public, anon;
revoke all on function public.can_manage_job(uuid) from public, anon;
revoke all on function public.is_booking_participant(uuid) from public, anon;
revoke all on function public.is_booking_participant_user(uuid, uuid) from public, anon;
revoke all on function public.is_booking_customer(uuid, uuid) from public, anon;
revoke all on function public.is_booking_completed(uuid) from public, anon;
revoke all on function public.is_conversation_participant(uuid) from public, anon;
grant execute on function public.is_customer(uuid) to authenticated;
grant execute on function public.is_provider(uuid) to authenticated;
grant execute on function public.can_read_job(uuid) to authenticated;
grant execute on function public.can_manage_job(uuid) to authenticated;
grant execute on function public.is_booking_participant(uuid) to authenticated;
grant execute on function public.is_booking_participant_user(uuid, uuid) to authenticated;
grant execute on function public.is_booking_customer(uuid, uuid) to authenticated;
grant execute on function public.is_booking_completed(uuid) to authenticated;
grant execute on function public.is_conversation_participant(uuid) to authenticated;

revoke all on function public.publish_job(uuid) from public, anon;
revoke all on function public.cancel_job(uuid) from public, anon;
revoke all on function public.withdraw_quote(uuid) from public, anon;
revoke all on function public.accept_quote(uuid) from public, anon;
revoke all on function public.start_booking(uuid) from public, anon;
revoke all on function public.confirm_booking_completion(uuid) from public, anon;
revoke all on function public.raise_booking_dispute(uuid) from public, anon;
revoke all on function public.cancel_booking(uuid) from public, anon;
grant execute on function public.publish_job(uuid) to authenticated;
grant execute on function public.cancel_job(uuid) to authenticated;
grant execute on function public.withdraw_quote(uuid) to authenticated;
grant execute on function public.accept_quote(uuid) to authenticated;
grant execute on function public.start_booking(uuid) to authenticated;
grant execute on function public.confirm_booking_completion(uuid) to authenticated;
grant execute on function public.raise_booking_dispute(uuid) to authenticated;
grant execute on function public.cancel_booking(uuid) to authenticated;

insert into storage.buckets (id, name, public, allowed_mime_types, file_size_limit)
values
  ('booking-evidence', 'booking-evidence', false,
   array['image/jpeg', 'image/png', 'image/webp', 'image/heic'], 10485760),
  ('message-attachments', 'message-attachments', false,
   array['image/jpeg', 'image/png', 'image/webp', 'image/heic'], 10485760)
on conflict (id) do update
set public = false,
    allowed_mime_types = excluded.allowed_mime_types,
    file_size_limit = excluded.file_size_limit;

create policy booking_evidence_storage_read
  on storage.objects for select to authenticated
  using (
    bucket_id = 'booking-evidence'
    and case
      when (storage.foldername(name))[1] ~*
        '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then public.is_booking_participant((storage.foldername(name))[1]::uuid)
      else false
    end
  );
create policy booking_evidence_storage_insert
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'booking-evidence'
    and (storage.foldername(name))[2] = auth.uid()::text
    and case
      when (storage.foldername(name))[1] ~*
        '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then public.is_booking_participant((storage.foldername(name))[1]::uuid)
      else false
    end
  );

create policy message_attachments_storage_read
  on storage.objects for select to authenticated
  using (
    bucket_id = 'message-attachments'
    and case
      when (storage.foldername(name))[1] ~*
        '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then public.is_conversation_participant((storage.foldername(name))[1]::uuid)
      else false
    end
  );
create policy message_attachments_storage_insert
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'message-attachments'
    and (storage.foldername(name))[2] = auth.uid()::text
    and case
      when (storage.foldername(name))[1] ~*
        '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      then public.is_conversation_participant((storage.foldername(name))[1]::uuid)
      else false
    end
  );
