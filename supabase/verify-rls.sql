begin;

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
values (
  '10000000-0000-4000-8000-000000000004',
  'authenticated',
  'authenticated',
  'signup-trigger.test@example.invalid',
  '',
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  '{"account_type":"customer","display_name":"Signup Trigger Test"}'::jsonb,
  now(),
  now(),
  false,
  false
);
select exists (
  select 1 from public.profiles
  where id = '10000000-0000-4000-8000-000000000004'
    and account_type = 'customer'::public.account_type
    and display_name = 'Signup Trigger Test'
) as signup_creates_profile;

set local role authenticated;
select set_config(
  'request.jwt.claim.sub',
  '10000000-0000-4000-8000-000000000002',
  true
);
select
  (select count(*) = 1 from public.jobs
   where id = '20000000-0000-4000-8000-000000000001')
    as provider_can_read_open_job,
  (select count(*) = 0 from public.jobs
   where id = '20000000-0000-4000-8000-000000000002')
    as provider_cannot_read_other_customer_draft,
  (select count(*) = 1 from public.booking_private_details
   where booking_id = '40000000-0000-4000-8000-000000000001')
    as provider_can_read_own_booking_address;

reset role;
set local role authenticated;
select set_config(
  'request.jwt.claim.sub',
  '10000000-0000-4000-8000-000000000003',
  true
);
select
  (select count(*) = 0 from public.jobs
   where id = '20000000-0000-4000-8000-000000000001')
    as other_customer_cannot_read_job,
  (select count(*) = 0 from public.booking_private_details
   where booking_id = '40000000-0000-4000-8000-000000000001')
    as other_customer_cannot_read_booking_address;

with changed as (
  update public.jobs
  set title = 'Unauthorized update attempt'
  where id = '20000000-0000-4000-8000-000000000001'
  returning id
)
select count(*) = 0 as other_customer_cannot_update_foreign_job
from changed;

reset role;
set local role authenticated;
select set_config(
  'request.jwt.claim.sub',
  '10000000-0000-4000-8000-000000000001',
  true
);
select
  (select count(*) = 1 from public.jobs
   where id = '20000000-0000-4000-8000-000000000001')
    as customer_can_read_own_open_job,
  (select count(*) = 1 from public.booking_private_details
   where booking_id = '40000000-0000-4000-8000-000000000001')
    as booking_customer_can_read_exact_address;

update public.jobs
set location = extensions.st_setsrid(
  extensions.st_makepoint(-0.123456, 51.512345),
  4326
)::extensions.geography
where id = '20000000-0000-4000-8000-000000000001';

select
  extensions.st_x(location::extensions.geometry) = -0.12
  and extensions.st_y(location::extensions.geometry) = 51.51
    as job_location_is_coarsened
from public.jobs
where id = '20000000-0000-4000-8000-000000000001';

reset role;
set local role authenticated;
select set_config(
  'request.jwt.claim.sub',
  '10000000-0000-4000-8000-000000000002',
  true
);
select
  extensions.st_x(j.location::extensions.geometry) = -0.12
  and extensions.st_y(j.location::extensions.geometry) = 51.51
    as provider_sees_only_coarsened_job_location
from public.jobs j
where j.id = '20000000-0000-4000-8000-000000000001';

rollback;
