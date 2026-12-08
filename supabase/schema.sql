-- RinggitFlow schema: one row set per signed-in user, protected by RLS.
create table public.profiles (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  theme text not null default 'dark' check (theme in ('dark','light')),
  monthly_budget numeric(12,2) not null default 6500 check (monthly_budget > 0),
  updated_at timestamptz not null default now()
);

create table public.accounts (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  short_name text not null,
  balance numeric(14,2) not null default 0,
  color text not null default 'blue',
  type text not null default 'bank',
  sort_order int not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

create table public.transactions (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  type text not null check (type in ('expense','income')),
  amount numeric(14,2) not null check (amount > 0),
  account_id text not null,
  category text not null default 'Other',
  date date not null,
  note text not null default '',
  created_at_ms bigint not null,
  bill_id text,
  is_reconciliation boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
create index transactions_user_date_idx on public.transactions (user_id, date desc);

create table public.bills (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  amount numeric(14,2) not null default 0 check (amount >= 0),
  due_day smallint not null default 1 check (due_day between 1 and 31),
  category text not null default 'Bills & Utilities',
  paid_months jsonb not null default '{}'::jsonb,
  sort_order int not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

-- Row Level Security: each user sees and changes only their own rows.
do $$
declare t text;
begin
  foreach t in array array['profiles','accounts','transactions','bills'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
    execute format($p$create policy "own rows select" on public.%I for select to authenticated using ((select auth.uid()) = user_id)$p$, t);
    execute format($p$create policy "own rows insert" on public.%I for insert to authenticated with check ((select auth.uid()) = user_id)$p$, t);
    execute format($p$create policy "own rows update" on public.%I for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id)$p$, t);
    execute format($p$create policy "own rows delete" on public.%I for delete to authenticated using ((select auth.uid()) = user_id)$p$, t);
  end loop;
end $$;
