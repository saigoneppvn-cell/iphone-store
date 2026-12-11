# iSTORE — Supabase backend

Supabase project ref: `tcdvwbqvtjfyskehhllm` (Singapore, `ap-southeast-1`).

The frontend reads the project URL and publishable key from `assets/js/api-config.js`. The publishable key is intended for browser use. **Never expose a service_role or secret key.**

## Admin account
The owner's Supabase Auth user has already been assigned `profiles.role = 'admin'`. Use the email/password for that Auth account on:
- `admin.html`
- `content-studio.html`

The two interfaces share the same Supabase session in the browser. Use the sign-out button when finished. Do not create a second admin account unless needed.

## Database and migrations
Tracked migrations:
- `0001_initial_schema.sql`: core schema and RLS.
- `0002_protect_profile_roles.sql`: role-change protection.
- `0003_commerce_cms_reviews_checkout_storage.sql`: product content, reviews, CMS content, checkout RPC and media bucket.
- `0004_checkout_security_hardening.sql`: strict checkout validation, coupon support and function privilege hardening.
- `0005_seed_store_categories.sql`: initial iPhone categories.
- `0006_optimize_rls_initplans.sql`: RLS auth lookup optimization.

The live project has these changes applied. If recreating a project from scratch, apply migrations in numerical order and verify them against the live schema before deploying.

## Checkout
Checkout is COD. The `public.create_store_order(jsonb)` RPC:
- validates customer name, phone, address and cart shape;
- accepts only active SKUs and quantity 1–20;
- locks product rows and verifies stock;
- recalculates all prices in PostgreSQL (never trusts browser totals);
- validates coupon dates, minimum order, usage limit and discount cap;
- increments coupon usage and decreases stock atomically;
- writes order and order items in the same transaction.

A failed checkout rolls back inventory and coupon changes. Do not call the RPC with any user-supplied total.

## Media
Bucket: `istore-media`.
- Public read for storefront image URLs.
- Upload/update/delete limited to staff/admin.
- Max file size 8 MB.
- Supported image types: JPEG, PNG, WebP, AVIF and GIF.

## Admin and CMS features
- Products: create/edit/archive/draft, price, old price, stock, description, specifications, highlights, gallery and video.
- Categories: create/edit/delete and control sort order/visibility.
- Orders: edit customer details/address and status; checkout remains the only order-creation path.
- Coupons: fixed or percentage discounts, minimum order, maximum discount, usage cap and validity dates.
- Customers: aggregated from actual orders.
- Store settings: store name, phone, email, address and shipping/return policy.
- CMS: draft/publish site content, header/menu, logo, hero/banner, promotional copy, theme colors and public pages/articles.

## Launch requirements
1. Confirm the admin account can sign in from the published origin.
2. Configure the Auth redirect/site URL and allowed redirect URLs for the final GitHub Pages origin or custom domain.
3. Replace sample product data and generic product images with the store's real catalog and stock.
4. Fill in real store contact details and legal/shipping/return policies.
5. Test checkout with a controlled test coupon and verify order, inventory and coupon usage.
6. Export database backups regularly. Supabase Free does not provide automatic backups equivalent to a production backup plan.
7. Keep payment method as COD until a legitimate payment provider merchant account and server-side integration are configured.
