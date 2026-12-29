-- HIRWA SPAREPARTS SHOP: Supabase starter schema
-- Run in Supabase SQL Editor. Review policies before production.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function public.is_hirwa_admin()
returns boolean language sql stable security definer
set search_path = ''
as $$ select exists(select 1 from public.admin_users a where a.user_id = auth.uid()); $$;
revoke all on function public.is_hirwa_admin() from public;
grant execute on function public.is_hirwa_admin() to authenticated;

create table if not exists public.categories (
  id text primary key,
  name text not null,
  description text not null default '',
  image_url text not null default '',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.products (
  id text primary key,
  category_id text not null references public.categories(id) on update cascade on delete restrict,
  name text not null,
  code text not null default '',
  price_rwf numeric(12,2) not null default 0 check (price_rwf >= 0),
  image_url text not null default '',
  available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists products_category_idx on public.products(category_id);
create table if not exists public.promotions (
  id text primary key,
  title text not null default '',
  subtitle text not null default '',
  button_text text not null default 'VIEW OFFERS',
  category_id text references public.categories(id) on update cascade on delete set null,
  image_url text not null,
  display_position text not null default 'main' check (display_position in ('main','right')),
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Explicit browser-role grants; Row Level Security below still controls each row.
grant select on public.categories, public.products, public.promotions to anon, authenticated;
grant insert, update, delete on public.categories, public.products, public.promotions to authenticated;
-- The owner allow-list itself is managed only through the Supabase SQL/dashboard
-- by the project owner, never through the browser client.
revoke all on public.admin_users from public, anon, authenticated;
grant select on public.admin_users to authenticated;

alter table public.admin_users enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.promotions enable row level security;

drop policy if exists "Admins manage admin list" on public.admin_users;
drop policy if exists "Users can verify their own owner access" on public.admin_users;
create policy "Users can verify their own owner access" on public.admin_users for select to authenticated using (user_id = auth.uid());
drop policy if exists "Public read categories" on public.categories;
create policy "Public read categories" on public.categories for select to anon, authenticated using (true);
drop policy if exists "Admins manage categories" on public.categories;
create policy "Admins manage categories" on public.categories for all to authenticated using (public.is_hirwa_admin()) with check (public.is_hirwa_admin());
drop policy if exists "Public read products" on public.products;
create policy "Public read products" on public.products for select to anon, authenticated using (true);
drop policy if exists "Admins manage products" on public.products;
create policy "Admins manage products" on public.products for all to authenticated using (public.is_hirwa_admin()) with check (public.is_hirwa_admin());
drop policy if exists "Public read active promotions" on public.promotions;
create policy "Public read active promotions" on public.promotions for select to anon, authenticated using (is_active = true);
drop policy if exists "Admins manage promotions" on public.promotions;
create policy "Admins manage promotions" on public.promotions for all to authenticated using (public.is_hirwa_admin()) with check (public.is_hirwa_admin());

-- Public image bucket. Upload/update/delete restricted to admin users.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('hirwa-media','hirwa-media',true,10485760,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict (id) do update set public = true, file_size_limit = 10485760;
drop policy if exists "Public can view HIRWA media" on storage.objects;
create policy "Public can view HIRWA media" on storage.objects for select to anon, authenticated using (bucket_id = 'hirwa-media');
drop policy if exists "HIRWA admins upload media" on storage.objects;
create policy "HIRWA admins upload media" on storage.objects for insert to authenticated with check (bucket_id = 'hirwa-media' and public.is_hirwa_admin());
drop policy if exists "HIRWA admins update media" on storage.objects;
create policy "HIRWA admins update media" on storage.objects for update to authenticated using (bucket_id = 'hirwa-media' and public.is_hirwa_admin()) with check (bucket_id = 'hirwa-media' and public.is_hirwa_admin());
drop policy if exists "HIRWA admins delete media" on storage.objects;
create policy "HIRWA admins delete media" on storage.objects for delete to authenticated using (bucket_id = 'hirwa-media' and public.is_hirwa_admin());

-- After creating your first Auth user, replace the UUID below with that user's
-- auth.users.id and run this insert. Do NOT make every signed-in user an admin.
-- insert into public.admin_users(user_id) values ('YOUR-AUTH-USER-UUID');
