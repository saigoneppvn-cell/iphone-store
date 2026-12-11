# iSTORE — implementation and acceptance plan

## Architecture
- Static HTML/CSS/JavaScript storefront and admin/CMS pages hosted through GitHub Pages.
- Supabase PostgreSQL, Auth, Storage and Row Level Security as the shared backend.
- Publishable key only in the browser; no service-role/secret key in GitHub.
- COD checkout with server-side price/stock/coupon validation in PostgreSQL.
- Online card/wallet payment is not enabled.

## Implemented in feature branch
- [x] Storefront product catalog, search, category filtering, sorting, cart and checkout form.
- [x] Product details with gallery, video, specifications, highlights and customer reviews.
- [x] Supabase API client and project configuration.
- [x] Admin sign-in gate and shared Auth session.
- [x] Product CRUD with draft/active/archive status, media upload, stock and specifications.
- [x] Category CRUD and dynamic storefront category filters.
- [x] Order listing, customer/address editing and order status updates.
- [x] Review moderation.
- [x] Coupon management and server-validated discount application at checkout.
- [x] Customer aggregates from real orders.
- [x] Store settings for name, hotline, email, address and policies.
- [x] CMS draft/publish, header/menu, logo, hero/banner, promotional text, theme colors and public content pages.
- [x] Database checkout transaction with row locks and rollback on invalid order.
- [x] Security hardening for exposed functions and RLS identity checks.
- [x] README and backend handoff documentation.

## Acceptance tests still required before production
- [ ] Sign in from the final published origin using the owner's Auth account.
- [ ] Test admin CRUD in a real browser session on Android and desktop.
- [ ] Test image upload, logo/banner display and page publishing from the CMS.
- [ ] Test a complete checkout through the public website, then verify order rows, order items, stock and coupon usage.
- [ ] Test invalid SKU, invalid quantity, insufficient stock, invalid/expired/overused coupon.
- [ ] Test review submission and moderation.
- [ ] Test RLS from anon and authenticated browser sessions, not only privileged SQL.
- [ ] Confirm Supabase Auth Site URL and allowed redirect URLs for GitHub Pages/custom domain.
- [ ] Replace seeded sample products and generic sample images with the store's actual catalog.
- [ ] Add backup/export routine and confirm operational policies/contact information.
- [ ] Run final GitHub Actions checks and publish the verified commit to GitHub Pages.

## Current release rule
The production `main` branch is protected from development changes until the acceptance checklist is complete. Do not merge the feature branch or call the store production-ready until all required browser and live-backend checks pass.
