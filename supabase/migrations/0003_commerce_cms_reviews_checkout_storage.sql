-- iSTORE commerce/CMS extension; applied to Supabase project tcdvwbqvtjfyskehhllm.
alter table public.products add column if not exists category text not null default 'iPhone', add column if not exists detail text, add column if not exists image text, add column if not exists gallery jsonb not null default '[]', add column if not exists video_url text, add column if not exists old bigint, add column if not exists highlights jsonb not null default '[]', add column if not exists specifications jsonb not null default '{}', add column if not exists warranty text, add column if not exists storage text;
create table if not exists public.reviews(id uuid primary key default gen_random_uuid(),product_id uuid references public.products(id) on delete set null,sku text not null,name text not null check(char_length(name) between 1 and 80),rating int not null check(rating between 1 and 5),body text not null check(char_length(body) between 1 and 1500),status text not null default 'pending' check(status in('pending','approved','rejected')),created_at timestamptz not null default now());
alter table public.reviews enable row level security;
create policy "Public reads approved reviews" on public.reviews for select to anon,authenticated using(status='approved' or public.is_staff_or_admin());
create policy "Public submits pending reviews" on public.reviews for insert to anon,authenticated with check(status='pending' and char_length(name) between 1 and 80 and rating between 1 and 5);
create policy "Staff manages reviews" on public.reviews for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create table if not exists public.site_content(id uuid primary key default gen_random_uuid(),content jsonb not null default '{}',status text not null check(status in('draft','published')),updated_by uuid references auth.users(id) on delete set null,updated_at timestamptz not null default now(),unique(status));
alter table public.site_content enable row level security;
create policy "Public reads published site content" on public.site_content for select to anon,authenticated using(status='published');
create policy "Staff reads and manages site content" on public.site_content for all to authenticated using(public.is_staff_or_admin()) with check(public.is_staff_or_admin());
create index if not exists products_status_created_idx on public.products(status,created_at desc);
create index if not exists reviews_sku_status_idx on public.reviews(sku,status,created_at desc);
create index if not exists orders_created_idx on public.orders(created_at desc);
create or replace function public.create_store_order(p_order jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare v_order_id uuid:=gen_random_uuid(); v_code text:='IS-'||to_char(clock_timestamp(),'YYYYMMDD-HH24MISS')||'-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,5)); v_item jsonb; v_product record; v_qty int; v_subtotal bigint:=0; v_lines jsonb:='[]'::jsonb; v_customer text:=left(trim(coalesce(p_order->>'customer','')),120); v_phone text:=left(trim(coalesce(p_order->>'phone','')),30); v_address text:=left(trim(coalesce(p_order->>'address','')),500);
begin
 if v_customer='' or v_phone='' or v_address='' then raise exception 'Vui lòng nhập tên, số điện thoại và địa chỉ giao hàng'; end if;
 if jsonb_typeof(p_order->'items')<>'array' or jsonb_array_length(p_order->'items')<1 or jsonb_array_length(p_order->'items')>30 then raise exception 'Giỏ hàng không hợp lệ'; end if;
 for v_item in select value from jsonb_array_elements(p_order->'items') loop
  v_qty:=greatest(1,least(20,coalesce((v_item->>'qty')::int,0)));
  select id,sku,name,price,stock_quantity,status into v_product from public.products where sku=v_item->>'sku' for update;
  if not found or v_product.status<>'active' then raise exception 'Sản phẩm không còn kinh doanh: %',coalesce(v_item->>'sku',''); end if;
  if v_product.stock_quantity<v_qty then raise exception 'Không đủ tồn kho: %',v_product.name; end if;
  v_subtotal:=v_subtotal+v_product.price*v_qty;
  v_lines:=v_lines||jsonb_build_array(jsonb_build_object('product_id',v_product.id,'product_name',v_product.name,'sku',v_product.sku,'unit_price',v_product.price,'quantity',v_qty,'line_total',v_product.price*v_qty));
  update public.products set stock_quantity=stock_quantity-v_qty where id=v_product.id;
 end loop;
 insert into public.orders(order_code,user_id,customer_name,customer_phone,shipping_province,shipping_district,shipping_ward,shipping_address,subtotal,grand_total,payment_method,status,payment_status)
 values(v_code,auth.uid(),v_customer,v_phone,'Chưa cung cấp','Chưa cung cấp','Chưa cung cấp',v_address,v_subtotal,v_subtotal,'cod','pending','unpaid') returning id into v_order_id;
 insert into public.order_items(order_id,product_id,product_name,sku,unit_price,quantity,line_total) select v_order_id,(x->>'product_id')::uuid,x->>'product_name',x->>'sku',(x->>'unit_price')::bigint,(x->>'quantity')::int,(x->>'line_total')::bigint from jsonb_array_elements(v_lines) x;
 return jsonb_build_object('ok',true,'orderId',v_code,'total',v_subtotal);
end;$$;
revoke all on function public.create_store_order(jsonb) from public;
grant execute on function public.create_store_order(jsonb) to anon,authenticated;
grant select on public.categories,public.products,public.product_images,public.product_variants,public.reviews,public.site_content to anon,authenticated;
grant insert on public.reviews to anon,authenticated;
grant select,insert,update,delete on public.products,public.categories,public.product_images,public.product_variants,public.reviews,public.site_content to authenticated;
grant select on public.orders,public.order_items to authenticated;
grant update on public.orders to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('istore-media','istore-media',true,8388608,array['image/jpeg','image/png','image/webp','image/avif','image/gif']) on conflict(id) do update set public=true,file_size_limit=8388608,allowed_mime_types=array['image/jpeg','image/png','image/webp','image/avif','image/gif'];
create policy "Public reads iSTORE media" on storage.objects for select to anon,authenticated using(bucket_id='istore-media');
create policy "Staff uploads iSTORE media" on storage.objects for insert to authenticated with check(bucket_id='istore-media' and public.is_staff_or_admin());
create policy "Staff updates iSTORE media" on storage.objects for update to authenticated using(bucket_id='istore-media' and public.is_staff_or_admin()) with check(bucket_id='istore-media' and public.is_staff_or_admin());
create policy "Staff deletes iSTORE media" on storage.objects for delete to authenticated using(bucket_id='istore-media' and public.is_staff_or_admin());