-- iSTORE security hardening and checkout validation.
-- Applied directly to Supabase project tcdvwbqvtjfyskehhllm; keep this migration in source control.
create or replace function public.create_store_order(p_order jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
 v_order_id uuid:=gen_random_uuid();
 v_code text:='IS-'||to_char(clock_timestamp(),'YYYYMMDD-HH24MISS')||'-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,5));
 v_item jsonb;v_product record;v_qty int;v_sku text;
 v_subtotal bigint:=0;v_discount bigint:=0;v_total bigint:=0;v_shipping bigint:=0;
 v_lines jsonb:='[]'::jsonb;v_coupon public.coupons%rowtype;v_coupon_code text:=upper(trim(coalesce(p_order->>'coupon','')));
 v_customer text:=left(trim(coalesce(p_order->>'customer','')),120);
 v_phone text:=left(trim(coalesce(p_order->>'phone','')),30);
 v_address text:=left(trim(coalesce(p_order->>'address','')),500);
begin
 if jsonb_typeof(p_order) is distinct from 'object' then raise exception 'Dữ liệu đặt hàng không hợp lệ'; end if;
 if v_customer='' or v_phone='' or v_address='' then raise exception 'Vui lòng nhập tên, số điện thoại và địa chỉ giao hàng'; end if;
 if v_phone !~ '^[0-9+() .-]{7,30}$' then raise exception 'Số điện thoại không hợp lệ'; end if;
 if coalesce(jsonb_typeof(p_order->'items'),'null')<>'array' then raise exception 'Giỏ hàng không hợp lệ'; end if;
 if jsonb_array_length(p_order->'items')<1 or jsonb_array_length(p_order->'items')>30 then raise exception 'Giỏ hàng không hợp lệ'; end if;
 for v_item in select value from jsonb_array_elements(p_order->'items') loop
  v_sku:=trim(coalesce(v_item->>'sku',''));
  if v_sku='' or length(v_sku)>64 then raise exception 'Mã sản phẩm không hợp lệ'; end if;
  if coalesce(v_item->>'qty','') !~ '^[0-9]+$' then raise exception 'Số lượng sản phẩm không hợp lệ'; end if;
  v_qty:=(v_item->>'qty')::int;
  if v_qty<1 or v_qty>20 then raise exception 'Mỗi sản phẩm chỉ được đặt từ 1 đến 20 đơn vị'; end if;
  if (select count(*) from jsonb_array_elements(p_order->'items') z where z->>'sku'=v_sku)>1 then raise exception 'Giỏ hàng có sản phẩm bị trùng'; end if;
  select id,sku,name,price,stock_quantity,status into v_product from public.products where sku=v_sku for update;
  if not found or v_product.status<>'active' then raise exception 'Sản phẩm không còn kinh doanh: %',v_sku; end if;
  if v_product.stock_quantity<v_qty then raise exception 'Không đủ tồn kho: %',v_product.name; end if;
  v_subtotal:=v_subtotal+v_product.price*v_qty;
  v_lines:=v_lines||jsonb_build_array(jsonb_build_object('product_id',v_product.id,'product_name',v_product.name,'sku',v_product.sku,'unit_price',v_product.price,'quantity',v_qty,'line_total',v_product.price*v_qty));
  update public.products set stock_quantity=stock_quantity-v_qty where id=v_product.id;
 end loop;
 if v_coupon_code<>'' then
  select * into v_coupon from public.coupons where code=v_coupon_code and is_active=true for update;
  if not found then raise exception 'Mã giảm giá không hợp lệ hoặc đã tắt'; end if;
  if v_coupon.starts_at is not null and v_coupon.starts_at>now() then raise exception 'Mã giảm giá chưa đến thời gian áp dụng'; end if;
  if v_coupon.expires_at is not null and v_coupon.expires_at<=now() then raise exception 'Mã giảm giá đã hết hạn'; end if;
  if v_coupon.usage_limit is not null and v_coupon.used_count>=v_coupon.usage_limit then raise exception 'Mã giảm giá đã hết lượt sử dụng'; end if;
  if v_subtotal<v_coupon.minimum_order then raise exception 'Đơn hàng chưa đạt giá trị tối thiểu để dùng mã'; end if;
  if v_coupon.discount_type in ('percent','percentage') then
   v_discount:=(v_subtotal*v_coupon.discount_value/100);
   if v_coupon.max_discount is not null then v_discount:=least(v_discount,v_coupon.max_discount); end if;
  else v_discount:=v_coupon.discount_value; end if;
  v_discount:=least(v_subtotal,greatest(0,v_discount));
  update public.coupons set used_count=used_count+1 where id=v_coupon.id;
 end if;
 v_total:=greatest(0,v_subtotal-v_discount+v_shipping);
 insert into public.orders(order_code,user_id,customer_name,customer_phone,shipping_province,shipping_district,shipping_ward,shipping_address,subtotal,discount_total,shipping_fee,grand_total,coupon_code,payment_method,status,payment_status)
 values(v_code,auth.uid(),v_customer,v_phone,'Chưa cung cấp','Chưa cung cấp','Chưa cung cấp',v_address,v_subtotal,v_discount,v_shipping,v_total,nullif(v_coupon_code,''),'cod','pending','unpaid') returning id into v_order_id;
 insert into public.order_items(order_id,product_id,product_name,sku,unit_price,quantity,line_total)
 select v_order_id,(x->>'product_id')::uuid,x->>'product_name',x->>'sku',(x->>'unit_price')::bigint,(x->>'quantity')::int,(x->>'line_total')::bigint from jsonb_array_elements(v_lines) x;
 return jsonb_build_object('ok',true,'orderId',v_code,'subtotal',v_subtotal,'discount',v_discount,'total',v_total);
end; $$;
revoke all on function public.create_store_order(jsonb) from public,anon,authenticated;
grant execute on function public.create_store_order(jsonb) to anon,authenticated;
revoke all on function public.handle_new_user() from public,anon,authenticated;
revoke all on function public.prevent_self_role_change() from public,anon,authenticated;
revoke all on function public.rls_auto_enable() from public,anon,authenticated;
revoke all on function public.touch_updated_at() from public,anon,authenticated;
revoke all on function public.is_admin() from public,anon,authenticated;
grant execute on function public.is_admin() to authenticated;
revoke all on function public.is_staff_or_admin() from public,anon,authenticated;
grant execute on function public.is_staff_or_admin() to anon,authenticated;

create or replace function public.touch_updated_at() returns trigger language plpgsql set search_path = '' as $$ begin new.updated_at=now(); return new; end; $$;
revoke all on function public.touch_updated_at() from public,anon,authenticated;
