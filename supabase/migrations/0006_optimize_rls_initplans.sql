-- Optimize auth.uid() evaluation in RLS policies.
begin;
drop policy if exists "Profiles read self or staff" on public.profiles;
create policy "Profiles read self or staff" on public.profiles for select to public using ((id=(select auth.uid()) or public.is_staff_or_admin()));
drop policy if exists "Profiles update self or admin" on public.profiles;
create policy "Profiles update self or admin" on public.profiles for update to public using ((id=(select auth.uid()) or public.is_admin())) with check ((id=(select auth.uid()) or public.is_admin()));
drop policy if exists "Customers manage own addresses" on public.customer_addresses;
create policy "Customers manage own addresses" on public.customer_addresses for all to public using ((user_id=(select auth.uid()) or public.is_staff_or_admin())) with check ((user_id=(select auth.uid()) or public.is_staff_or_admin()));
drop policy if exists "Customers read own orders or staff" on public.orders;
create policy "Customers read own orders or staff" on public.orders for select to public using ((user_id=(select auth.uid()) or public.is_staff_or_admin()));
drop policy if exists "Customers read own order items or staff" on public.order_items;
create policy "Customers read own order items or staff" on public.order_items for select to public using (exists(select 1 from public.orders o where o.id=order_items.order_id and (o.user_id=(select auth.uid()) or public.is_staff_or_admin())));
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path='public' as $$ select exists(select 1 from public.profiles where id=(select auth.uid()) and role='admin'); $$;
create or replace function public.is_staff_or_admin() returns boolean language sql stable security definer set search_path='public' as $$ select exists(select 1 from public.profiles where id=(select auth.uid()) and role in ('staff','admin')); $$;
commit;
