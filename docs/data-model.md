# HotFix data model (approved)

This document defines the approved baseline data model for the quote-based
marketplace on Supabase Postgres. IDs are UUIDs; timestamps are `timestamptz`;
money is stored as integer minor units plus an ISO 4217 currency code. Supabase
Auth remains the source of user identity.

## Entities and relationships

- **profiles** — one row per `auth.users.id` (`id` PK/FK); public display name,
  avatar, `account_type` (`customer` or `provider`), and timestamps. Enforce
  exactly one account type. Keep email and other account-sensitive fields in
  Auth or otherwise private.
- **provider_profiles** — optional one-to-one provider details (`user_id` PK/FK
  to profiles; require `account_type = provider`); business name, bio,
  verification state, active flag, approximate service location, service
  radius, and timestamps.
- **categories** — service taxonomy (`id`, nullable `parent_id`, unique slug,
  name, active flag, sort order). Jobs may have multiple categories through
  **job_categories** (`job_id`, `category_id`, composite PK); providers can
  offer multiple categories through **provider_categories** (`provider_id`,
  `category_id`, composite PK).
- **jobs** — customer-posted work (`id`, `customer_id`, title, description,
  status, approximate `location`, timestamps). A customer owns many jobs; a job
  receives quotes from many providers. Keep the precise job address in
  **booking_private_details**, not in a broadly readable job row.
- **quotes** — provider offers (`id`, `job_id`, `provider_id`, amount in minor
  units, currency, scope, optional expiry, status, timestamps). A provider can
  have one current quote per job, enforced by unique `(job_id, provider_id)`;
  revisions update that quote in place. Add a separate revision history only if
  retaining prior offers is required. Amount must be positive.
- **bookings** — accepted work (`id`, `job_id`, `quote_id`, customer/provider
  IDs, agreed amount/currency, status, scheduled time, timestamps). Enforce one
  booking per job and one booking per accepted quote. Store agreed terms here
  so later quote edits cannot change the booking.
- **booking_private_details** — exact address/access instructions (`booking_id`
  PK/FK, customer-editable address fields, timestamps). Visible only to the
  customer and the provider with the accepted booking.
- **booking_evidence** — booking-scoped image evidence (`id`, `booking_id`,
  `uploaded_by`, private storage object path, MIME type, optional caption,
  created time). Either booking participant can upload evidence; only those
  participants can view it. Store image files in a private bucket with matching
  storage policies; never accept an arbitrary client-supplied object path.
- **reviews** — one review per participant per booking (`id`, `booking_id`,
  `reviewer_id`, `reviewee_id`, rating 1–5, text, status, timestamps); unique
  `(booking_id, reviewer_id)`. Reviewer and reviewee must be the two different
  booking participants. Only allow after completion.
- **conversations** — one customer/provider thread per job (`id`, `job_id`,
  `customer_id`, `provider_id`, timestamps); unique `(job_id, provider_id)`.
  This supports pre-acceptance questions and quotes. Ensure the customer is the
  job owner.
- **messages** — conversation messages (`id`, `conversation_id`, `sender_id`,
  body, optional attachment reference, created time, optional `read_at`). A
  sender must be one of the conversation participants; attachments should use
  private storage with matching access rules.
- **payments** — Stripe-backed payment record (`id`, `booking_id`, Stripe
  PaymentIntent ID, amount/currency, platform fee, status, timestamps). Collect
  payment when the customer accepts the quote. The customer confirms
  completion; then start a three-calendar-day dispute window before releasing
  the funds to the provider. A dispute pauses release for support resolution.
  Constrain the Stripe ID as unique and amounts as non-negative.
  Payment state and Stripe identifiers are written by trusted server/webhook
  code, not clients. This describes a Stripe Connect delayed-transfer flow, not
  a guarantee of legally regulated escrow; validate the applicable Stripe
  Connect flow before implementation.

All foreign keys should use deliberate delete behavior: preserve completed
transaction history rather than cascading deletes through jobs, bookings,
payments, and reviews. Prefer status changes or anonymization for account
removal. Enforce consistency (for example, job customer matches booking
customer and quote provider matches booking provider) with constraints or
trusted transactional functions.

```mermaid
erDiagram
    PROFILES ||--o| PROVIDER_PROFILES : has
    PROFILES ||--o{ JOBS : posts
    JOBS ||--o{ JOB_CATEGORIES : categorized_as
    CATEGORIES ||--o{ JOB_CATEGORIES : includes
    PROVIDER_PROFILES ||--o{ PROVIDER_CATEGORIES : offers
    CATEGORIES ||--o{ PROVIDER_CATEGORIES : includes
    JOBS ||--o{ QUOTES : receives
    PROVIDER_PROFILES ||--o{ QUOTES : submits
    JOBS ||--o| BOOKINGS : results_in
    QUOTES ||--o| BOOKINGS : accepted_as
    BOOKINGS ||--o| BOOKING_PRIVATE_DETAILS : protects
    BOOKINGS ||--o{ BOOKING_EVIDENCE : documents
    BOOKINGS ||--o{ REVIEWS : reviewed_by
    JOBS ||--o{ CONVERSATIONS : discusses
    PROFILES ||--o{ CONVERSATIONS : customer
    PROVIDER_PROFILES ||--o{ CONVERSATIONS : provider
    CONVERSATIONS ||--o{ MESSAGES : contains
    PROFILES ||--o{ MESSAGES : sends
    BOOKINGS ||--o{ PAYMENTS : paid_by
```

## Location and spatial indexes

Enable PostGIS. Use `geography(Point, 4326)` for:

- `provider_profiles.service_location`: approximate provider base/service
  location for nearby-provider matching.
- `jobs.location`: approximate job location for provider discovery.

Add a GiST spatial index to each. Keep an optional service radius in meters and
use spatial distance/radius queries for matching. Do not expose raw coordinates
or the customer's exact address in public job queries; return coarse location
or distance only. Before storing either marketplace point, a database trigger
rounds both coordinates to two decimal degrees (roughly a 1 km grid in the UK).
Exact address belongs in `booking_private_details` and is available only after
acceptance. No spatial index is needed on the exact address unless a later
feature has a specific spatial query requirement.

## Row Level Security (RLS)

Enable RLS on every exposed table; deny access by default.

| Table                     | Plain-English policy                                                                                                                                                                                                                                                                      |
| ------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `profiles`                | A user can read and update their own profile. Public profile fields may be readable to signed-in marketplace users; never expose private account data here. Users cannot change account type themselves.                                                                                  |
| `provider_profiles`       | Provider-role users can create/update their own provider profile. Marketplace users can read active public provider fields; only the owner or trusted administrators can see verification/private fields.                                                                                 |
| `categories`              | Signed-in users can read active categories. Only trusted administrators can create, edit, deactivate, or reorder them.                                                                                                                                                                    |
| `job_categories`          | The customer can manage category links only for their own draft/open job. Others can read links only when they are allowed to read that job.                                                                                                                                              |
| `provider_categories`     | Provider-role users can manage their own offered categories. Others can read offerings of active providers.                                                                                                                                                                               |
| `jobs`                    | Customer-role users can read and manage their own jobs. Provider-role users can read open jobs with only approximate location; assigned provider and customer can read their booked job. Only customers can create jobs and confirm completion; only valid state transitions are allowed. |
| `quotes`                  | The submitting provider can read/manage their own quote while eligible; the job's customer can read quotes for their job and accept one. Other providers cannot see competitors' quotes.                                                                                                  |
| `bookings`                | Only the booking's customer and provider can read it. Creation/acceptance and state changes go through trusted transactional logic that validates the quote and job; only the customer can confirm completion, while either participant can raise a dispute.                              |
| `booking_private_details` | Only the booking's customer and accepted provider can read; only the customer or trusted support workflow can update.                                                                                                                                                                     |
| `booking_evidence`        | Either booking participant can upload evidence for that booking. Only those participants can read it; the uploader is immutable and must be the authenticated user. Private storage policies must enforce the same booking membership.                                                    |
| `reviews`                 | Participants can read reviews according to publication/moderation state. Each participant may submit one review of the other after completion; only trusted moderators can hide/remove content.                                                                                           |
| `conversations`           | Only the job's customer and that conversation's provider can read. A customer/provider participant can create a thread only for a valid job and cannot change its participants.                                                                                                           |
| `messages`                | Only conversation participants can read. A participant can send only as themselves; no client may alter sender or conversation. Restrict edits/deletes to a defined policy (for example, author-only soft-delete).                                                                        |
| `payments`                | Only the booking's customer and provider can read allowed payment summaries. Clients cannot insert payments or change amounts, Stripe IDs, fees, or payment status; trusted server/webhook code owns writes.                                                                              |

RLS controls row access, not all cross-row invariants or allowed state transitions.
Use database constraints and narrowly scoped transactional functions/server
code for acceptance, booking creation, and payment updates. Never trust a client
to set another user's ID or a Stripe-confirmed status.

## State machines

- **Job:** `draft -> open -> quoted -> accepted -> in_progress -> completed`.
  `open` and `quoted` can alternate as quotes arrive/are withdrawn. Customer may
  cancel before work starts; stale open jobs may expire. Only the customer can
  confirm completion. `reviewed` is derived from eligible reviews rather than a
  job state, since review submission is optional and may be delayed.
- **Quote:** `pending -> accepted | declined | withdrawn | expired`. Accepting
  one quote atomically creates the sole booking, marks competing quotes
  declined, and changes the job to `accepted`.
- **Booking:** `confirmed -> in_progress -> completed`; allow `cancelled` before
  work starts. The customer alone confirms completion. Either participant can
  raise a dispute before payment release, which pauses release pending support
  resolution. Both participants can add booking evidence.
- **Payment:** `requires_payment -> processing -> held -> released`, with
  failure, refund, and dispute/hold paths from trusted server/payment processor
  events. Collect at quote acceptance; customer completion confirmation starts
  the three-calendar-day dispute window, after which funds release unless a
  dispute is active. Stripe events are authoritative.
- **Review:** `pending -> published` or `hidden` for moderation; create only
  once the booking is completed. Each participant can review the other once.

## Approved behavior and implementation notes

Accounts have a single role; jobs may have multiple categories; reviews are
mutual; job locations are approximate before acceptance; quote revisions replace
the current quote; and payment is collected at quote acceptance via Stripe
Connect delayed transfer. Only the customer can confirm completion. Either
participant can dispute before release, and both can upload private booking
evidence images. The dispute window is three calendar days.

Validate the applicable Stripe Connect delayed-transfer flow before payment
implementation; this model does not assert legally regulated escrow. Enforce
cross-row invariants and state transitions with database constraints and
trusted transactional functions/server code as appropriate.
