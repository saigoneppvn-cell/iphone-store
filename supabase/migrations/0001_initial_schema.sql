-- iSTORE commerce database foundation
-- Apply in Supabase SQL Editor. Never expose service_role keys in browser code.

create extension if not exists pgcrypto;

create type public.app_role as enum ('customer', 'staff', 'admin');
create type public.product_status as enum ('draft', 'active', 'archived');
create type public.order_status as enum ('pending', 'confirmed', 'processing', 'shipping', 'completed', 'cancelled', 'refunded');
create type public.payment_status as enum ('unpaid', 'pending', 'paid', 'failed', 'refunded');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  role public.app_role not null default 'customer',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text,
  sort_order int not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.categories(id) on delete set null,
  name text not null,
  slug text not null unique,
  sku text unique,
  brand text not null default 'Apple',
  short_description text,
  description text,
  price bigint not null check (price >= 0),
  compare_at_price bigint check (compare_at_price is null or compare_at_price >= price),
  cost_price bigint check (cost_price is null or cost_price >= 0),
  stock_quantity int not null default 0 check (stock_quantity >= 0),
  status public.product_status not null default 'draft',
  is_featured boolean not null default false,
  seo_title text,
  seo_description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  image_url text not null,
  alt_text text,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  name text not null,
  sku text unique,
  attributes jsonb not null default '{}'::jsonb,
  price bigint check (price is null or price >= 0),
  stock_quantity int not null default 0 check (stock_quantity >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.customer_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  recipient_name text not null,
  phone text not null,
  province text not null,
  district text not null,
  ward text not null,
  address_line text not null,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  discount_type text not null check (discount_type in ('fixed', 'percent')),
  discount_value bigint not null check (discount_value > 0),
  minimum_order bigint not null default 0,
  max_discount bigint,
  usage_limit int,
  used_count int not null default 0,
  starts_at timestamptz,
  expires_at timestamptz,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  order_code text not null unique,
  user_id uuid references auth.users(id) on delete set null,
  customer_name text not null,
  customer_email text,
  customer_phone text not null,
  shipping_province text not null,
  shipping_district text not null,
  shipping_ward text not null,
  shipping_address text not null,
  customer_note text,
  subtotal bigint not null check (subtotal >= 0),
  discount_total bigint not null default 0 check (discount_total >= 0),
  shipping_fee bigint not null default 0 check (shipping_fee >= 0),
  grand_total bigint not null check (grand_total >= 0),
  coupon_code text,
  status public.order_status not null default 'pending',
  payment_status public.payment_status not null default 'unpaid',
  payment_method text not null default 'cod',
  internal_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  sku text,
  variant_name text,
  unit_price bigint not null check (unit_price >= 0),
  quantity int not null check (quantity > 0),
  line_total bigint not null check (line_total >= 0)
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.store_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

create or replace function public.is_staff_or_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('staff', 'admin')
  );
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', ''));
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.touch_updated_at()
returns trigger language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_touch before update on public.profiles
for each row execute procedure public.touch_updated_at();
create trigger products_touch before update on public.products
for each row execute procedure public.touch_updated_at();
create trigger orders_touch before update on public.orders
for each row execute procedure public.touch_updated_at();

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;
alter table public.product_variants enable row level security;
alter table public.customer_addresses enable row level security;
alter table public.coupons enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.audit_logs enable row level security;
alter table public.store_settings enable row level security;

create policy "Profiles read self or staff" on public.profiles for select
using (id = auth.uid() or public.is_staff_or_admin());
create policy "Profiles update self or admin" on public.profiles for update
using (id = auth.uid() or public.is_admin())
with check (id = auth.uid() or public.is_admin());

create policy "Public reads active categories" on public.categories for select
using (is_active = true or public.is_staff_or_admin());
create policy "Staff manage categories" on public.categories for all
using (public.is_staff_or_admin()) with check (public.is_staff_or_admin());

create policy "Public reads active products" on public.products for select
using (status = 'active' or public.is_staff_or_admin());
create policy "Staff manage products" on public.products for all
using (public.is_staff_or_admin()) with check (public.is_staff_or_admin());

create policy "Public reads images for active products" on public.product_images for select
using (exists (select 1 from public.products p where p.id = product_id and (p.status = 'active' or public.is_staff_or_admin())));
create policy "Staff manage product images" on public.product_images for all
using (public.is_staff_or_admin()) with check (public.is_staff_or_admin());

create policy "Public reads active variants" on public.product_variants for select
using (is_active and exists (select 1 from public.products p where p.id = product_id and p.status = 'active') or public.is_staff_or_admin());
create policy "Staff manage variants" on public.product_variants for all
using (public.is_staff_or_admin()) with check (public.is_staff_or_admin());

create policy "Customers manage own addresses" on public.customer_addresses for all
using (user_id = auth.uid() or public.is_staff_or_admin())
with check (user_id = auth.uid() or public.is_staff_or_admin());

create policy "Public reads valid coupons" on public.coupons for select
using (is_active and (starts_at is null or starts_at <= now()) and (expires_at is null or expires_at > now()) or public.is_staff_or_admin());
create policy "Staff manage coupons" on public.coupons for all
using (public.is_staff_or_admin()) with check (public.is_staff_or_admin());

create policy "Customers read own orders or staff" on public.orders for select
using (user_id = auth.uid() or public.is_staff_or_admin());
create policy "Staff manage orders" on public.orders for all
using (public.is_staff_or_admin()) with check (public.is_staff_or_admin());
-- Guest checkout and order creation must go through a trusted server endpoint/service role.
-- Do not add anonymous INSERT policies to orders or order_items.

create policy "Customers read own order items or staff" on public.order_items for select
using (exists (select 1 from public.orders o where o.id = order_id and (o.user_id = auth.uid() or public.is_staff_or_admin())));
create policy "Staff manage order items" on public.order_items for all
using (public.is_staff_or_admin()) with check (public.is_staff_or_admin());

create policy "Admins read audit logs" on public.audit_logs for select
using (public.is_admin());
create policy "Admins manage audit logs" on public.audit_logs for all
using (public.is_admin()) with check (public.is_admin());

create policy "Public reads public store settings" on public.store_settings for select
using (key in ('store_name', 'store_phone', 'store_email', 'store_address', 'shipping_policy', 'return_policy'));
create policy "Admins manage store settings" on public.store_settings for all
using (public.is_admin()) with check (public.is_admin());

insert into public.store_settings(key, value) values
('store_name', '"iSTORE"'),
('store_phone', '""'),
('store_email', '""'),
('store_address', '""'),
('shipping_policy', '""'),
('return_policy', '""')
on conflict (key) do nothing;

-- Bootstrap the first administrator manually after creating that account in Supabase Auth:
-- update public.profiles set role = 'admin' where id = (select id from auth.users where email = 'OWNER_EMAIL');
-- Never let a public signup request choose its own role.
