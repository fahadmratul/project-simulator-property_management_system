-- ============================================================================
-- Property Management System (PMS) - Supabase PostgreSQL Schema & RLS Policies
-- Enforces strict Backend Role-Based Access Control (RBAC), Verification,
-- Property Moderation, and Property Reporting safeguards.
-- ============================================================================

create extension if not exists "uuid-ossp";

-- 1. PROFILES TABLE
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  name text not null,
  email text unique not null,
  phone text not null default '',
  role text not null default 'Buyer' check (role in ('Customer', 'Buyer', 'Seller', 'Agent', 'Admin')),
  avatar_url text,
  verification_status text not null default 'Not Verified'
    check (verification_status in ('Not Verified', 'Pending', 'Verified', 'Rejected')),
  verification_rejection_reason text,
  verification_submitted_at timestamptz,
  company_name text,
  license_number text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Helper: Trusted server-side Admin check
create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'Admin'
  );
$$;

-- Trigger: Prevent non-admins from self-promoting to Admin or self-verifying
create or replace function public.prevent_privilege_escalation()
returns trigger
language plpgsql
security definer
as $$
begin
  if not public.is_admin() then
    -- Prevent role escalation to Admin on update or insert
    if TG_OP = 'INSERT' and new.role = 'Admin' then
      raise exception 'Unauthorized: Cannot self-assign Admin role.';
    end if;
    if TG_OP = 'UPDATE' then
      if new.role = 'Admin' and old.role <> 'Admin' then
        raise exception 'Unauthorized: Cannot promote role to Admin.';
      end if;
      if new.verification_status = 'Verified' and old.verification_status <> 'Verified' then
        raise exception 'Unauthorized: Only an Admin can verify accounts.';
      end if;
    end if;
  end if;
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_prevent_privilege_escalation on public.profiles;
create trigger trg_prevent_privilege_escalation
  before insert or update on public.profiles
  for each row execute function public.prevent_privilege_escalation();

-- 2. PROPERTIES TABLE
create table if not exists public.properties (
  id text primary key,
  seller_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text not null default '',
  property_type text not null check (property_type in ('Flat', 'Land')),
  price numeric not null check (price >= 0),
  size numeric not null check (size > 0),
  size_unit text not null default 'sqft',
  division text not null,
  district text not null,
  area text not null,
  address text not null,
  status text not null default 'Pending'
    check (status in ('Draft', 'Pending', 'Approved', 'Available', 'Reserved', 'Sold', 'Rejected')),
  is_verified boolean not null default false,
  images jsonb not null default '[]'::jsonb,
  flat_attributes jsonb,
  land_attributes jsonb,
  assigned_agent_id uuid references public.profiles(id),
  views_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. WISHLISTS TABLE
create table if not exists public.wishlists (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  property_id text not null references public.properties(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, property_id)
);

-- 4. USER VERIFICATION REQUESTS TABLE
create table if not exists public.verification_requests (
  id text primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  document_type text not null,
  document_number text not null,
  document_file_name text not null,
  document_path text not null,
  notes text default '',
  status text not null default 'Pending' check (status in ('Pending', 'Verified', 'Rejected')),
  admin_feedback text,
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by_admin_id uuid references public.profiles(id)
);

-- 5. PROPERTY REPORTS / COMPLAINTS TABLE
create table if not exists public.property_reports (
  id text primary key,
  property_id text not null references public.properties(id) on delete cascade,
  property_title text not null,
  submitted_by_user_id uuid not null references public.profiles(id) on delete cascade,
  submitted_by_role text not null,
  reason text not null,
  subject text not null,
  description text not null,
  status text not null default 'Pending'
    check (status in ('Pending', 'Under Review', 'Fixed', 'Rejected')),
  resolution_notes text,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  reviewed_by uuid references public.profiles(id)
);

-- 6. AUDIT LOGS TABLE
create table if not exists public.audit_logs (
  id text primary key,
  user_id uuid references public.profiles(id) on delete set null,
  action text not null,
  details text not null,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- ENABLE ROW LEVEL SECURITY (RLS)
-- ============================================================================
alter table public.profiles enable row level security;
alter table public.properties enable row level security;
alter table public.wishlists enable row level security;
alter table public.verification_requests enable row level security;
alter table public.property_reports enable row level security;
alter table public.audit_logs enable row level security;

-- PROFILES RLS
create policy "Profiles readable by authenticated users"
  on public.profiles for select to authenticated using (true);

create policy "Users can update own non-privileged profile fields"
  on public.profiles for update to authenticated
  using (auth.uid() = id or public.is_admin());

-- PROPERTIES RLS
create policy "Available properties viewable by everyone"
  on public.properties for select
  using (status = 'Available' or auth.uid() = seller_id or auth.uid() = assigned_agent_id or public.is_admin());

create policy "Authenticated non-admin owners can insert properties"
  on public.properties for insert to authenticated
  with check (auth.uid() = seller_id);

create policy "Owners, authorized agents, or Admins can update properties"
  on public.properties for update to authenticated
  using (auth.uid() = seller_id or auth.uid() = assigned_agent_id or public.is_admin());

create policy "Owners or Admins can delete properties"
  on public.properties for delete to authenticated
  using (auth.uid() = seller_id or public.is_admin());

-- WISHLISTS RLS
create policy "Users manage own wishlists"
  on public.wishlists for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- VERIFICATION REQUESTS RLS (Owner + Admin only)
create policy "Users view own verification requests, Admins view all"
  on public.verification_requests for select to authenticated
  using (auth.uid() = user_id or public.is_admin());

create policy "Users submit own verification request"
  on public.verification_requests for insert to authenticated
  with check (auth.uid() = user_id and status = 'Pending');

create policy "Only Admins approve or reject verification requests"
  on public.verification_requests for update to authenticated
  using (public.is_admin());

-- PROPERTY REPORTS RLS
create policy "Reporters view own reports, Admins view all"
  on public.property_reports for select to authenticated
  using (auth.uid() = submitted_by_user_id or public.is_admin());

create policy "Authenticated users can submit property reports"
  on public.property_reports for insert to authenticated
  with check (auth.uid() = submitted_by_user_id and status = 'Pending');

create policy "Only Admins can update report status and feedback"
  on public.property_reports for update to authenticated
  using (public.is_admin());

-- AUDIT LOGS RLS
create policy "Only Admins can read audit logs"
  on public.audit_logs for select to authenticated
  using (public.is_admin());

create policy "Authenticated users can append audit logs"
  on public.audit_logs for insert to authenticated
  with check (auth.uid() = user_id);

-- ============================================================================
-- STORAGE BUCKET FOR VERIFICATION DOCUMENTS (PRIVATE)
-- ============================================================================
insert into storage.buckets (id, name, public)
values ('verification-documents', 'verification-documents', false)
on conflict (id) do nothing;

create policy "Verification docs readable by owner or Admin"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'verification-documents'
    and (auth.uid()::text = (storage.foldername(name))[1] or public.is_admin())
  );

create policy "Users upload own verification docs"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'verification-documents'
    and auth.uid()::text = (storage.foldername(name))[1]
  );
