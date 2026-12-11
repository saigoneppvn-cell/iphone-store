-- Seed editable iPhone store categories used by the storefront filters and admin.
insert into public.categories(name,slug,description,sort_order,is_active)
values
 ('iPhone 17','iphone-17','Các sản phẩm thuộc dòng iPhone 17',1,true),
 ('iPhone 16','iphone-16','Các sản phẩm thuộc dòng iPhone 16',2,true),
 ('Phụ kiện','phu-kien','Phụ kiện tương thích iPhone',3,true)
on conflict (slug) do update set name=excluded.name,description=excluded.description,sort_order=excluded.sort_order,is_active=true;

update public.products set category='iPhone 17' where sku in ('IP17PM-256','IP17-256');
update public.products set category='iPhone 16' where sku in ('IP16P-256','IP16-128');
