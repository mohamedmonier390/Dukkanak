-- Dukkanak initial schema foundation.
-- Apply only to a new development Supabase project after review.
create extension if not exists pgcrypto;

create table if not exists public.companies (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 2 and 160),
  currency_code text not null default 'EGP',
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  created_at timestamptz not null default now()
);

create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (company_id, id)
);

create table if not exists public.memberships (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','manager','cashier','viewer')),
  created_at timestamptz not null default now(),
  unique (company_id, user_id)
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now(),
  unique (company_id, name)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  store_id uuid not null,
  category_id uuid references public.categories(id) on delete set null,
  name text not null,
  barcode text,
  unit_name text not null default 'قطعة',
  purchase_cost numeric(14,3) not null default 0 check (purchase_cost >= 0),
  sale_price numeric(14,3) not null default 0 check (sale_price >= 0),
  reorder_level numeric(14,3) not null default 0 check (reorder_level >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (company_id, store_id)
    references public.stores(company_id, id) on delete cascade
);

create unique index if not exists products_company_store_barcode_uq
  on public.products(company_id, store_id, barcode)
  where barcode is not null and barcode <> '';

create table if not exists public.stock_movements (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  store_id uuid not null,
  product_id uuid not null references public.products(id),
  movement_type text not null check (
    movement_type in ('opening','purchase','sale','sale_return',
                      'purchase_return','adjustment_in','adjustment_out','damage')
  ),
  quantity_delta numeric(14,3) not null check (quantity_delta <> 0),
  unit_cost numeric(14,3) not null default 0 check (unit_cost >= 0),
  reference_type text,
  reference_id uuid,
  idempotency_key uuid not null,
  occurred_at timestamptz not null default now(),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  foreign key (company_id, store_id)
    references public.stores(company_id, id) on delete cascade,
  unique (company_id, idempotency_key)
);

create index if not exists products_company_store_name_idx
  on public.products(company_id, store_id, name);
create index if not exists stock_movements_product_time_idx
  on public.stock_movements(company_id, store_id, product_id, occurred_at desc);

-- Non-exposed helper avoids recursive RLS evaluation on memberships.
create schema if not exists private;
revoke all on schema private from public;

create or replace function private.is_company_member(target_company uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select (select auth.uid()) is not null
     and exists (
       select 1 from public.memberships m
       where m.company_id = target_company
         and m.user_id = (select auth.uid())
     );
$$;

revoke all on function private.is_company_member(uuid) from public;
grant usage on schema private to authenticated;
grant execute on function private.is_company_member(uuid) to authenticated;

alter table public.companies enable row level security;
alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.memberships enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.stock_movements enable row level security;

create policy "members can read their companies"
on public.companies for select to authenticated
using (private.is_company_member(id));

create policy "users can read own profile"
on public.profiles for select to authenticated
using (id = (select auth.uid()));

create policy "members can read profiles in their company"
on public.profiles for select to authenticated
using (
  exists (
    select 1 from public.memberships mine
    join public.memberships theirs on theirs.company_id = mine.company_id
    where mine.user_id = (select auth.uid())
      and theirs.user_id = profiles.id
  )
);

create policy "members can read stores"
on public.stores for select to authenticated
using (private.is_company_member(company_id));

create policy "members can read memberships"
on public.memberships for select to authenticated
using (private.is_company_member(company_id));

create policy "members can read categories"
on public.categories for select to authenticated
using (private.is_company_member(company_id));

create policy "members can read products"
on public.products for select to authenticated
using (private.is_company_member(company_id));

create policy "members can read stock movements"
on public.stock_movements for select to authenticated
using (private.is_company_member(company_id));

-- Write policies are deliberately not added in this foundation.
-- Add role-aware INSERT/UPDATE/DELETE policies and transactional posting
-- functions before enabling live writes from clients.
grant select on public.companies, public.profiles, public.stores,
  public.memberships, public.categories, public.products,
  public.stock_movements to authenticated;
