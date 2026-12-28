-- AEVUM Events & Productions — Complete 29-Table PostgreSQL Schema + RLS Policies
-- Paste into Supabase Dashboard → SQL Editor → Run.
-- Security rule: NEVER embed the service_role key inside the Flutter app.

create extension if not exists "pgcrypto";

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text unique not null,
  phone text,
  role text not null default 'customer' check (role in ('customer', 'vendor', 'planner', 'admin')),
  city text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vendors (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  business_name text not null,
  category text not null,
  description text not null default '',
  city text not null,
  location text not null,
  contact_phone text,
  contact_email text,
  verified boolean not null default false,
  approval_status text not null default 'pending' check (approval_status in ('pending', 'approved', 'suspended')),
  starting_price numeric(16,2) not null default 5000 check (starting_price >= 0),
  team_capacity integer not null default 1 check (team_capacity >= 1),
  terms text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vendor_services (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  category text not null,
  title text not null,
  starting_price numeric(16,2) not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.vendor_portfolio (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  storage_path text not null,
  media_type text not null default 'image' check (media_type in ('image', 'video')),
  caption text,
  approval_status text not null default 'pending' check (approval_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.vendor_themes (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  name text not null,
  category text not null,
  palette text[] not null default '{}',
  description text default '',
  starting_price numeric(16,2) not null default 5000,
  approval_status text not null default 'pending' check (approval_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.vendor_packages (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  name text not null,
  description text default '',
  base_price numeric(16,2) not null check (base_price >= 0),
  conditions text default '',
  approval_status text not null default 'pending' check (approval_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.package_items (
  id uuid primary key default gen_random_uuid(),
  package_id uuid not null references public.vendor_packages(id) on delete cascade,
  label text not null,
  is_optional_addon boolean not null default false,
  addon_price numeric(16,2) not null default 0
);

-- Events: Minimum budget ₹5,000; uncapped above ₹5 Cr+ (numeric(16,2) handles trillions cleanly)
create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  event_type text not null,
  event_date date not null,
  duration text,
  location text not null,
  guest_count integer not null check (guest_count >= 1),
  total_budget numeric(16,2) not null check (total_budget >= 5000),
  status text not null default 'planning',
  created_at timestamptz not null default now()
);

create table if not exists public.event_services (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  category text not null,
  service_budget numeric(16,2),
  notes text
);

create table if not exists public.custom_package_requests (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  mode text not null check (mode in ('single', 'multi')),
  requirements text default '',
  share_with_planner boolean not null default false,
  status text not null default 'draft' check (status in ('draft', 'quoted', 'approved', 'booked')),
  created_at timestamptz not null default now()
);

create table if not exists public.design_boards (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.custom_package_requests(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.design_references (
  id uuid primary key default gen_random_uuid(),
  board_id uuid not null references public.design_boards(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  category text not null,
  storage_path text not null,
  mime_type text not null check (mime_type in ('image/jpeg', 'image/png', 'image/webp')),
  file_size_bytes integer not null check (file_size_bytes <= 5242880),
  description text default '',
  instructions text default '',
  materials text default '',
  preferred_colors text[] default '{}',
  is_mandatory boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.design_reference_notes (
  id uuid primary key default gen_random_uuid(),
  reference_id uuid not null references public.design_references(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  note text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.vendor_design_proposals (
  id uuid primary key default gen_random_uuid(),
  reference_id uuid not null references public.design_references(id) on delete cascade,
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  proposal_status text not null check (proposal_status in ('accepted_as_is', 'alternative_proposed')),
  feasibility_note text not null,
  alternative_storage_path text,
  additional_cost numeric(16,2) not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.availability (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  event_date date not null,
  is_available boolean not null default true,
  remaining_capacity integer not null default 1,
  note text,
  updated_by uuid references public.profiles(id),
  updated_at timestamptz not null default now(),
  unique (vendor_id, event_date)
);

create table if not exists public.time_slots (
  id uuid primary key default gen_random_uuid(),
  availability_id uuid not null references public.availability(id) on delete cascade,
  slot_label text not null,
  is_booked boolean not null default false
);

create table if not exists public.vendor_inventory (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  item_name text not null,
  total_qty integer not null default 1,
  reserved_qty integer not null default 0
);

create table if not exists public.quotations (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.custom_package_requests(id) on delete cascade,
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  status text not null default 'submitted' check (status in ('pending', 'submitted', 'approved', 'declined')),
  subtotal numeric(16,2) not null,
  discount_amount numeric(16,2) not null default 0,
  tax_amount numeric(16,2) not null default 0,
  platform_fee_percent numeric(5,2) not null default 5.00 check (platform_fee_percent between 5 and 10),
  platform_fee_amount numeric(16,2) not null default 0,
  grand_total numeric(16,2) not null,
  setup_requirements text,
  cancellation_terms text,
  valid_until date,
  created_at timestamptz not null default now()
);

create table if not exists public.quotation_items (
  id uuid primary key default gen_random_uuid(),
  quotation_id uuid not null references public.quotations(id) on delete cascade,
  label text not null,
  category text not null,
  amount numeric(16,2) not null,
  is_additional boolean not null default false
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.custom_package_requests(id),
  quotation_id uuid not null unique references public.quotations(id),
  customer_id uuid not null references public.profiles(id),
  vendor_id uuid not null references public.vendors(id),
  event_date date not null,
  final_total numeric(16,2) not null,
  platform_fee_percent numeric(5,2) not null,
  platform_fee_amount numeric(16,2) not null,
  status text not null default 'confirmed' check (status in ('confirmed', 'in_preparation', 'completed', 'cancelled')),
  confirmed_at timestamptz not null default now()
);

create table if not exists public.booking_items (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  label text not null,
  amount numeric(16,2) not null
);

create table if not exists public.platform_fee_agreements (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  fee_percent numeric(5,2) not null default 5.00 check (fee_percent between 5 and 10),
  agreement_note text not null,
  effective_from date not null default current_date,
  effective_until date
);

create table if not exists public.promotions (
  id uuid primary key default gen_random_uuid(),
  code text unique not null,
  title text not null,
  promo_type text not null,
  discount_percent numeric(5,2),
  flat_discount numeric(16,2),
  min_spend numeric(16,2) not null default 0,
  vendor_id uuid references public.vendors(id) on delete set null,
  valid_until date not null,
  terms text not null,
  active boolean not null default true
);

create table if not exists public.coupon_redemptions (
  id uuid primary key default gen_random_uuid(),
  promotion_id uuid not null references public.promotions(id),
  customer_id uuid not null references public.profiles(id),
  booking_id uuid not null references public.bookings(id),
  discount_applied numeric(16,2) not null,
  redeemed_at timestamptz not null default now()
);

create table if not exists public.planner_profiles (
  id uuid primary key references public.profiles(id) on delete cascade,
  specialty text,
  bio text,
  active boolean not null default true
);

create table if not exists public.planner_assignments (
  id uuid primary key default gen_random_uuid(),
  planner_id uuid not null references public.planner_profiles(id),
  request_id uuid not null references public.custom_package_requests(id) on delete cascade,
  tier text not null default 'initial_free',
  notes text default '',
  assigned_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete cascade,
  customer_id uuid not null references public.profiles(id) on delete cascade,
  booking_id uuid not null unique references public.bookings(id),
  rating numeric(2,1) not null check (rating between 1 and 5),
  comment text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.admin_activity_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid not null references public.profiles(id),
  action text not null,
  target text not null,
  reason text not null,
  created_at timestamptz not null default now()
);

-- Indexes
create index if not exists idx_vendors_city_cat on public.vendors(city, category);
create index if not exists idx_availability_vendor_date on public.availability(vendor_id, event_date);
create index if not exists idx_quotations_request on public.quotations(request_id);
create index if not exists idx_design_refs_board on public.design_references(board_id);

-- Row Level Security
alter table public.profiles enable row level security;
alter table public.vendors enable row level security;
alter table public.events enable row level security;
alter table public.custom_package_requests enable row level security;
alter table public.design_boards enable row level security;
alter table public.design_references enable row level security;
alter table public.quotations enable row level security;
alter table public.bookings enable row level security;
alter table public.admin_activity_logs enable row level security;

create policy "Users view own profile" on public.profiles
  for select using (auth.uid() = id);

create policy "Public reads approved vendors" on public.vendors
  for select using (approval_status = 'approved' or auth.uid() = owner_id);

create policy "Customers manage own events" on public.events
  for all using (auth.uid() = customer_id) with check (auth.uid() = customer_id);

create policy "Customers manage own package requests" on public.custom_package_requests
  for all using (auth.uid() = customer_id) with check (auth.uid() = customer_id);

create policy "Customers manage own design boards" on public.design_boards
  for all using (auth.uid() = customer_id) with check (auth.uid() = customer_id);

create policy "Customers isolate own design references" on public.design_references
  for all using (auth.uid() = customer_id) with check (auth.uid() = customer_id);

create policy "Participants view relevant bookings" on public.bookings
  for select using (
    auth.uid() = customer_id
    or auth.uid() in (select owner_id from public.vendors where id = vendor_id)
  );
