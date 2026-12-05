insert into public.categories (id, slug, name, sort_order)
values
  ('00000000-0000-4000-8000-000000000001', 'plumbing', 'Plumbing', 10),
  ('00000000-0000-4000-8000-000000000002', 'electrical', 'Electrical', 20),
  ('00000000-0000-4000-8000-000000000003', 'heating', 'Heating', 30),
  ('00000000-0000-4000-8000-000000000004', 'carpentry', 'Carpentry', 40),
  ('00000000-0000-4000-8000-000000000005', 'painting', 'Painting', 50)
on conflict (slug) do update
set name = excluded.name,
    sort_order = excluded.sort_order,
    is_active = true;

insert into auth.users (
  id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  raw_app_meta_data,
  raw_user_meta_data,
  created_at,
  updated_at,
  is_sso_user,
  is_anonymous
)
values
  (
    '10000000-0000-4000-8000-000000000001',
    'authenticated',
    'authenticated',
    'customer.test@example.invalid',
    '',
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"account_type":"customer","display_name":"Test Customer"}'::jsonb,
    now(),
    now(),
    false,
    false
  ),
  (
    '10000000-0000-4000-8000-000000000002',
    'authenticated',
    'authenticated',
    'provider.test@example.invalid',
    '',
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"account_type":"provider","display_name":"Test Provider"}'::jsonb,
    now(),
    now(),
    false,
    false
  ),
  (
    '10000000-0000-4000-8000-000000000003',
    'authenticated',
    'authenticated',
    'other-customer.test@example.invalid',
    '',
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{"account_type":"customer","display_name":"Other Test Customer"}'::jsonb,
    now(),
    now(),
    false,
    false
  )
on conflict (id) do nothing;

insert into public.provider_profiles (
  user_id,
  business_name,
  bio,
  verification_status,
  is_active,
  service_location,
  service_radius_m
)
values (
  '10000000-0000-4000-8000-000000000002',
  'Local Test Plumbing',
  'Seeded provider profile for local development.',
  'verified',
  true,
  extensions.st_setsrid(extensions.st_makepoint(-0.1, 51.5), 4326)::extensions.geography,
  25000
)
on conflict (user_id) do update
set business_name = excluded.business_name,
    bio = excluded.bio,
    verification_status = excluded.verification_status,
    is_active = excluded.is_active,
    service_location = excluded.service_location,
    service_radius_m = excluded.service_radius_m;

insert into public.provider_categories (provider_id, category_id)
values
  (
    '10000000-0000-4000-8000-000000000002',
    '00000000-0000-4000-8000-000000000001'
  ),
  (
    '10000000-0000-4000-8000-000000000002',
    '00000000-0000-4000-8000-000000000003'
  )
on conflict do nothing;

insert into public.jobs (id, customer_id, title, description, status, location)
values
  (
    '20000000-0000-4000-8000-000000000001',
    '10000000-0000-4000-8000-000000000001',
    'Repair leaking kitchen tap',
    'The kitchen tap is leaking and needs inspection.',
    'open',
    extensions.st_setsrid(extensions.st_makepoint(-0.11, 51.51), 4326)::extensions.geography
  ),
  (
    '20000000-0000-4000-8000-000000000002',
    '10000000-0000-4000-8000-000000000003',
    'Draft bathroom renovation',
    'Private draft job used to check customer data isolation.',
    'draft',
    extensions.st_setsrid(extensions.st_makepoint(-0.12, 51.52), 4326)::extensions.geography
  ),
  (
    '20000000-0000-4000-8000-000000000003',
    '10000000-0000-4000-8000-000000000001',
    'Replace bathroom radiator',
    'Replace an old radiator and check the pipe connections.',
    'accepted',
    extensions.st_setsrid(extensions.st_makepoint(-0.13, 51.50), 4326)::extensions.geography
  )
on conflict (id) do nothing;

insert into public.job_categories (job_id, category_id)
values
  (
    '20000000-0000-4000-8000-000000000001',
    '00000000-0000-4000-8000-000000000001'
  ),
  (
    '20000000-0000-4000-8000-000000000003',
    '00000000-0000-4000-8000-000000000001'
  ),
  (
    '20000000-0000-4000-8000-000000000003',
    '00000000-0000-4000-8000-000000000003'
  )
on conflict do nothing;

insert into public.quotes (
  id,
  job_id,
  provider_id,
  amount_minor,
  currency,
  scope,
  status
)
values (
  '30000000-0000-4000-8000-000000000001',
  '20000000-0000-4000-8000-000000000003',
  '10000000-0000-4000-8000-000000000002',
  18500,
  'GBP',
  'Supply and fit one replacement radiator.',
  'accepted'
)
on conflict (id) do nothing;

insert into public.bookings (
  id,
  job_id,
  quote_id,
  customer_id,
  provider_id,
  agreed_amount_minor,
  currency,
  agreed_scope,
  status
)
values (
  '40000000-0000-4000-8000-000000000001',
  '20000000-0000-4000-8000-000000000003',
  '30000000-0000-4000-8000-000000000001',
  '10000000-0000-4000-8000-000000000001',
  '10000000-0000-4000-8000-000000000002',
  18500,
  'GBP',
  'Supply and fit one replacement radiator.',
  'confirmed'
)
on conflict (id) do nothing;

insert into public.booking_private_details (
  booking_id,
  address_line_1,
  city,
  postal_code,
  access_instructions
)
values (
  '40000000-0000-4000-8000-000000000001',
  '10 Test Street',
  'London',
  'SW1A 1AA',
  'Local-only fixture address; do not use for real work.'
)
on conflict (booking_id) do nothing;

insert into public.payments (booking_id, amount_minor, currency, status)
values (
  '40000000-0000-4000-8000-000000000001',
  18500,
  'GBP',
  'requires_payment'
)
on conflict (booking_id) do nothing;
