# iSTORE — Supabase backend
Connected project: tcdvwbqvtjfyskehhllm (Singapore). The frontend uses the publishable key in assets/js/api-config.js; never expose a service_role/secret key.

## Create the first admin
In Supabase Dashboard → Authentication → Users, create the owner's account. Copy its UUID, then run once in SQL Editor:

```sql
update public.profiles set role='admin' where id='OWNER-USER-UUID';
```

Admin and CMS login use that Auth email/password. RLS restricts write operations to staff/admin.

Guest checkout uses the create_store_order database RPC, which locks products, validates stock and recalculates prices in Postgres. Images are stored in the public istore-media bucket; only staff/admin can upload. Maximum image size: 8 MB. Supabase Free can pause inactive projects and has no automatic backups; keep independent backups.
