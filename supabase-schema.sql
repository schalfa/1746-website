-- 1746 / Supabase schema
-- Jalankan seluruh isi file ini di Supabase SQL Editor.
-- Pelanggan memakai OTP nomor telepon (tanpa password/registrasi manual).
-- Jangan pernah menaruh service_role key di file frontend.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text unique,
  full_name text,
  role text not null default 'customer' check (role in ('customer','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  queue_no bigint generated always as identity unique,
  customer_id uuid not null references public.profiles(id),
  customer_name text not null,
  phone text not null,
  measurements jsonb not null default '{}'::jsonb,
  garment_type text not null,
  quantity integer not null default 1 check (quantity > 0),
  color text,
  fabric text,
  deadline date not null,
  notes text,
  reference_path text,
  status text not null default 'Menunggu konfirmasi',
  created_at timestamptz not null default now()
);

create index if not exists orders_customer_created_idx on public.orders(customer_id, created_at desc);
create index if not exists orders_deadline_idx on public.orders(deadline asc, created_at asc);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, phone, role)
  values (new.id, new.phone, 'customer')
  on conflict (id) do update set phone = excluded.phone;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.orders enable row level security;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

drop policy if exists "profile owner or admin reads profiles" on public.profiles;
create policy "profile owner or admin reads profiles" on public.profiles
for select to authenticated using (id = auth.uid() or public.is_admin());

drop policy if exists "profile owner updates own profile" on public.profiles;
create policy "profile owner updates own profile" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid() and role = 'customer');

drop policy if exists "profile owner inserts own profile" on public.profiles;
create policy "profile owner inserts own profile" on public.profiles
for insert to authenticated with check (id = auth.uid() and role = 'customer');

drop policy if exists "customer reads own orders or admin reads all" on public.orders;
create policy "customer reads own orders or admin reads all" on public.orders
for select to authenticated using (customer_id = auth.uid() or public.is_admin());

drop policy if exists "customer creates own orders" on public.orders;
create policy "customer creates own orders" on public.orders
for insert to authenticated with check (customer_id = auth.uid());

drop policy if exists "admin updates orders" on public.orders;
create policy "admin updates orders" on public.orders
for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- Storage: buat bucket bernama order-references dengan opsi PRIVATE.
-- Policies di bawah membatasi foto ke pemilik dan admin.
drop policy if exists "customer uploads own reference photos" on storage.objects;
create policy "customer uploads own reference photos" on storage.objects
for insert to authenticated
with check (bucket_id = 'order-references' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "owner or admin reads reference photos" on storage.objects;
create policy "owner or admin reads reference photos" on storage.objects
for select to authenticated
using (
  bucket_id = 'order-references'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or public.is_admin()
  )
);

-- Setelah membuat akun admin dengan email/password di Supabase Authentication,
-- jalankan query ini dengan ID pengguna admin yang benar:
-- update public.profiles set role = 'admin' where id = 'UUID_ADMIN_DI_SINI';
