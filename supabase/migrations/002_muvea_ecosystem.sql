-- MUVEA Events & Productions — Additive Ecosystem Migration (002)
-- Safe to run on top of existing schema.sql. Does NOT drop, rename, or break any existing tables.
-- Paste into Supabase Dashboard → SQL Editor → Run.
-- Security rule: NEVER embed service_role keys in client apps.

-- 1. Optional multi-role assignment table (preserves existing profiles.role column)
create table if not exists public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  role text not null check (role in ('customer', 'partner', 'vendor', 'planner', 'admin')),
  approved boolean not null default false,
  approved_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (user_id, role)
);

-- 2. Quick Booking urgency & policy configuration (7 preparation-time tiers)
create table if not exists public.quick_booking_policies (
  id uuid primary key default gen_random_uuid(),
  tier_key text unique not null check (tier_key in ('6h', '12h', '24h', '2d', '3d', '4d', '1w')),
  label text not null,
  hours_notice integer not null check (hours_notice > 0),
  max_budget_inr numeric(16,2),
  requires_midnight_check boolean not null default false,
  advance_percent numeric(5,2) not null default 100.00 check (advance_percent between 0 and 100),
  live_food_note text not null default 'Live catering availability depends on partner kitchen capacity.',
  refund_policy text not null,
  force_majeure_terms text not null default 'Force majeure delays qualify for priority rescheduling or credit note.',
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- 3. Quick Bookings (design-only customer selection; MUVEA assigns verified vendors internally)
create table if not exists public.quick_bookings (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  tier_key text not null references public.quick_booking_policies(tier_key),
  event_type text not null,
  design_id text not null,
  design_title text not null,
  event_date date not null,
  event_time text not null,
  event_location text not null,
  city text not null,
  guest_count integer not null default 20 check (guest_count >= 1),
  night_setup_requested boolean not null default false,
  night_feasibility_confirmed boolean not null default false,
  food_addon_requested boolean not null default false,
  requirements text not null default '',
  total_amount numeric(16,2) not null check (total_amount >= 0),
  advance_paid_amount numeric(16,2) not null default 0,
  assigned_vendor_id uuid references public.vendors(id) on delete set null,
  policy_accepted_at timestamptz not null default now(),
  status text not null default 'pending_assignment'
    check (status in ('pending_assignment', 'assigned', 'in_preparation', 'completed', 'cancelled', 'refund_review')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 4. Individual vendor services (customers are never forced into full packages)
create table if not exists public.vendor_individual_services (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  category text not null,
  title text not null,
  description text not null default '',
  unit_label text not null default 'event',
  unit_price numeric(16,2) not null check (unit_price >= 0),
  min_lead_hours integer not null default 24,
  is_bookable_standalone boolean not null default true,
  approval_status text not null default 'pending' check (approval_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

-- 5. Independent Event Planner bookings (planners are NOT bundled automatically)
create table if not exists public.planner_bookings (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  planner_id uuid not null references public.planner_profiles(id) on delete cascade,
  event_date date not null,
  event_location text not null,
  scope_summary text not null default '',
  consultation_fee numeric(16,2) not null default 0 check (consultation_fee >= 0),
  status text not null default 'requested'
    check (status in ('requested', 'accepted', 'declined', 'completed', 'cancelled')),
  created_at timestamptz not null default now()
);

-- 6. Partner Version events (Model A: Partner-Led, Model B: Joint Event)
create table if not exists public.partner_events (
  id uuid primary key default gen_random_uuid(),
  partner_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  event_model text not null check (event_model in ('partner_led', 'joint_event')),
  visibility text not null default 'private' check (visibility in ('private', 'public')),
  category text not null,
  city text not null,
  venue text not null,
  event_date date not null,
  expected_guests integer not null default 100 check (expected_guests >= 1),
  description text not null default '',
  is_ticketed boolean not null default false,
  approval_status text not null default 'pending_review'
    check (approval_status in ('draft', 'pending_review', 'approved', 'published', 'rejected', 'completed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 7. Joint Event agreements (custom event-specific terms; no hardcoded revenue-share %)
create table if not exists public.joint_event_agreements (
  id uuid primary key default gen_random_uuid(),
  partner_event_id uuid not null unique references public.partner_events(id) on delete cascade,
  muvea_scope text not null default '',
  partner_scope text not null default '',
  commercial_terms_note text not null,
  signed_by_partner boolean not null default false,
  signed_by_admin boolean not null default false,
  effective_at timestamptz,
  created_at timestamptz not null default now()
);

-- 8. Ticketing categories
create table if not exists public.ticket_categories (
  id uuid primary key default gen_random_uuid(),
  partner_event_id uuid not null references public.partner_events(id) on delete cascade,
  name text not null,
  price numeric(16,2) not null check (price >= 0),
  early_bird_price numeric(16,2),
  early_bird_until timestamptz,
  capacity integer not null check (capacity >= 1),
  sold_count integer not null default 0 check (sold_count >= 0),
  created_at timestamptz not null default now()
);

-- 9. Ticket purchases
create table if not exists public.ticket_purchases (
  id uuid primary key default gen_random_uuid(),
  buyer_id uuid not null references public.profiles(id) on delete cascade,
  partner_event_id uuid not null references public.partner_events(id) on delete cascade,
  category_id uuid not null references public.ticket_categories(id) on delete restrict,
  quantity integer not null check (quantity >= 1),
  promo_code text,
  discount_amount numeric(16,2) not null default 0,
  total_paid numeric(16,2) not null check (total_paid >= 0),
  payment_status text not null default 'paid' check (payment_status in ('pending', 'paid', 'refunded', 'cancelled')),
  created_at timestamptz not null default now()
);

-- 10. Digital QR tickets (unique ticket_code prevents duplicate issuance)
create table if not exists public.digital_tickets (
  id uuid primary key default gen_random_uuid(),
  purchase_id uuid not null references public.ticket_purchases(id) on delete cascade,
  partner_event_id uuid not null references public.partner_events(id) on delete cascade,
  owner_id uuid not null references public.profiles(id) on delete cascade,
  ticket_code text unique not null,
  holder_name text not null,
  status text not null default 'valid' check (status in ('valid', 'checked_in', 'cancelled')),
  checked_in_at timestamptz,
  created_at timestamptz not null default now()
);

-- 11. QR check-in audit log (prevents duplicate/used/cancelled entry)
create table if not exists public.qr_check_ins (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid references public.digital_tickets(id) on delete set null,
  ticket_code text not null,
  scanned_by uuid not null references public.profiles(id),
  scan_result text not null check (scan_result in ('accepted', 'already_used', 'cancelled', 'not_found')),
  note text,
  scanned_at timestamptz not null default now()
);

-- 12. Financial ledger tables (transactions, refunds, settlements)
create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id),
  reference_type text not null check (reference_type in ('booking', 'quick_booking', 'ticket_purchase', 'planner_booking')),
  reference_id uuid not null,
  amount numeric(16,2) not null check (amount >= 0),
  currency text not null default 'INR',
  gateway_ref text,
  status text not null default 'pending' check (status in ('pending', 'captured', 'failed', 'refunded')),
  created_at timestamptz not null default now()
);

create table if not exists public.refunds (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references public.transactions(id),
  requested_by uuid not null references public.profiles(id),
  amount numeric(16,2) not null check (amount >= 0),
  reason text not null,
  status text not null default 'requested' check (status in ('requested', 'approved', 'processed', 'rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.settlements (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid references public.vendors(id) on delete set null,
  partner_id uuid references public.profiles(id) on delete set null,
  gross_amount numeric(16,2) not null check (gross_amount >= 0),
  platform_fee numeric(16,2) not null default 0 check (platform_fee >= 0),
  net_payout numeric(16,2) not null check (net_payout >= 0),
  period_label text not null,
  status text not null default 'scheduled' check (status in ('scheduled', 'paid', 'on_hold')),
  paid_at timestamptz,
  created_at timestamptz not null default now()
);

-- Indexes
create index if not exists idx_quick_bookings_customer on public.quick_bookings(customer_id);
create index if not exists idx_partner_events_visibility on public.partner_events(visibility, approval_status);
create index if not exists idx_digital_tickets_code on public.digital_tickets(ticket_code);
create index if not exists idx_digital_tickets_owner on public.digital_tickets(owner_id);
create index if not exists idx_qr_check_ins_code on public.qr_check_ins(ticket_code);
create index if not exists idx_transactions_user on public.transactions(user_id);

-- Row Level Security on every new table
alter table public.user_roles enable row level security;
alter table public.quick_booking_policies enable row level security;
alter table public.quick_bookings enable row level security;
alter table public.vendor_individual_services enable row level security;
alter table public.planner_bookings enable row level security;
alter table public.partner_events enable row level security;
alter table public.joint_event_agreements enable row level security;
alter table public.ticket_categories enable row level security;
alter table public.ticket_purchases enable row level security;
alter table public.digital_tickets enable row level security;
alter table public.qr_check_ins enable row level security;
alter table public.transactions enable row level security;
alter table public.refunds enable row level security;
alter table public.settlements enable row level security;

-- Helper policies (idempotent using drop-if-exists)
drop policy if exists "Users read own roles" on public.user_roles;
create policy "Users read own roles" on public.user_roles
  for select using (auth.uid() = user_id);

drop policy if exists "Public reads active quick policies" on public.quick_booking_policies;
create policy "Public reads active quick policies" on public.quick_booking_policies
  for select using (active = true);

drop policy if exists "Customers manage own quick bookings" on public.quick_bookings;
create policy "Customers manage own quick bookings" on public.quick_bookings
  for all using (auth.uid() = customer_id) with check (auth.uid() = customer_id);

drop policy if exists "Public reads approved standalone services" on public.vendor_individual_services;
create policy "Public reads approved standalone services" on public.vendor_individual_services
  for select using (
    approval_status = 'approved'
    or auth.uid() in (select owner_id from public.vendors where id = vendor_id)
  );

drop policy if exists "Participants view own planner bookings" on public.planner_bookings;
create policy "Participants view own planner bookings" on public.planner_bookings
  for select using (auth.uid() = customer_id or auth.uid() = planner_id);

drop policy if exists "Customers create planner bookings" on public.planner_bookings;
create policy "Customers create planner bookings" on public.planner_bookings
  for insert with check (auth.uid() = customer_id);

drop policy if exists "Public reads published partner events" on public.partner_events;
create policy "Public reads published partner events" on public.partner_events
  for select using (
    (visibility = 'public' and approval_status = 'published')
    or auth.uid() = partner_id
  );

drop policy if exists "Partners manage own partner events" on public.partner_events;
create policy "Partners manage own partner events" on public.partner_events
  for insert with check (auth.uid() = partner_id);

drop policy if exists "Partners update own draft partner events" on public.partner_events;
create policy "Partners update own draft partner events" on public.partner_events
  for update using (auth.uid() = partner_id and approval_status in ('draft', 'pending_review'));

drop policy if exists "Partners view own joint agreements" on public.joint_event_agreements;
create policy "Partners view own joint agreements" on public.joint_event_agreements
  for select using (
    auth.uid() in (select partner_id from public.partner_events where id = partner_event_id)
  );

drop policy if exists "Public reads ticket categories for published events" on public.ticket_categories;
create policy "Public reads ticket categories for published events" on public.ticket_categories
  for select using (
    exists (
      select 1 from public.partner_events e
      where e.id = partner_event_id
        and ((e.visibility = 'public' and e.approval_status = 'published') or e.partner_id = auth.uid())
    )
  );

drop policy if exists "Buyers view own ticket purchases" on public.ticket_purchases;
create policy "Buyers view own ticket purchases" on public.ticket_purchases
  for select using (auth.uid() = buyer_id);

drop policy if exists "Buyers create own ticket purchases" on public.ticket_purchases;
create policy "Buyers create own ticket purchases" on public.ticket_purchases
  for insert with check (auth.uid() = buyer_id);

drop policy if exists "Owners view own digital tickets" on public.digital_tickets;
create policy "Owners view own digital tickets" on public.digital_tickets
  for select using (
    auth.uid() = owner_id
    or auth.uid() in (select partner_id from public.partner_events where id = partner_event_id)
  );

drop policy if exists "Authorized staff log qr check-ins" on public.qr_check_ins;
create policy "Authorized staff log qr check-ins" on public.qr_check_ins
  for insert with check (auth.uid() = scanned_by);

drop policy if exists "Users view own transactions" on public.transactions;
create policy "Users view own transactions" on public.transactions
  for select using (auth.uid() = user_id);

drop policy if exists "Users view own refunds" on public.refunds;
create policy "Users view own refunds" on public.refunds
  for select using (auth.uid() = requested_by);

drop policy if exists "Vendors and partners view own settlements" on public.settlements;
create policy "Vendors and partners view own settlements" on public.settlements
  for select using (
    auth.uid() = partner_id
    or auth.uid() in (select owner_id from public.vendors where id = vendor_id)
  );

-- Seed 7 Quick Booking policies idempotently
insert into public.quick_booking_policies
  (tier_key, label, hours_notice, max_budget_inr, requires_midnight_check, advance_percent, refund_policy)
values
  ('6h',  '6 Hours',  6,   30000, true,  100.00, 'Non-refundable once vendor dispatch begins; 100% credit only for force majeure.'),
  ('12h', '12 Hours', 12,  30000, true,  100.00, 'Partial credit before material procurement; non-refundable after dispatch.'),
  ('24h', '24 Hours', 24,  75000, true,  100.00, '50% refund if cancelled 18+ hours prior to setup window.'),
  ('2d',  '2 Days',   48,  150000, false, 100.00, '70% refund if cancelled 36+ hours prior to setup window.'),
  ('3d',  '3 Days',   72,  null,  false, 100.00, '80% refund if cancelled 48+ hours prior to setup window.'),
  ('4d',  '4 Days',   96,  null,  false, 100.00, '85% refund if cancelled 72+ hours prior to setup window.'),
  ('1w',  '1 Week',   168, null,  false, 100.00, '90% refund if cancelled 5+ days prior to setup window.')
on conflict (tier_key) do nothing;
