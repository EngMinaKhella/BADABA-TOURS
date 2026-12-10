# BADABATOURS AGENCY

Arabic, responsive tourism agency website for BADABATOURS, with trip listings, multiple photos per trip, Facebook and phone links, owner trip management, and customer inquiry storage.

## Live site

- Website: https://badaba-tours.vercel.app/
- Owner dashboard: https://badaba-tours.vercel.app/admin

## Contact details

- Calls: 01228881845 (tel:+201228881845)
- WhatsApp: 01093200891 (https://wa.me/201093200891)
- Facebook: https://www.facebook.com/profile.php?id=61552817503911

## Owner dashboard

Sign in at `/admin` using the owner email `minaratebnabil1@gmail.com`. Supabase sends a one-time sign-in link. The owner can add and edit trips, upload multiple images, publish or hide trips, and review customer inquiries.

The owner allowlist, trip catalog, image bucket, and RLS policies have been set up in the connected Supabase project. For a fresh Supabase project, run `supabase/owner-portal.sql` in the SQL Editor first. Add the deployed site's exact admin redirect URL in Supabase Authentication → URL Configuration.

## Customer inquiries and email

The form saves inquiries to Supabase and does not send customers to WhatsApp. The owner dashboard lists each request so the owner can contact the customer.

A Supabase Edge Function named `notify-inquiry` sends email notifications to `minaratebnabil1@gmail.com`. Its recipient secret is already configured in the connected project. To enable delivery, add a Resend API key in Supabase Edge Function Secrets as `RESEND_API_KEY`. The function is deployed and reads this secret server-side. Never put provider or service-role secrets in browser files.

## Development

Open `index.html` for a static preview; Google Fonts and remote images need internet access. The Supabase public publishable key is in `config.js`; database access is restricted by row-level security. Do not add a Supabase secret/service-role key to client-side files.

## Sharm El Sheikh hotel booking

- Hotel search: https://badaba-tours.vercel.app/hotels
- Owner dashboard: https://badaba-tours.vercel.app/admin
- Add hotels and multiple photos, room types, meal plans, base rates, and date-based seasonal rates in the owner dashboard.
- Visitors can compare current catalog entries and send a booking request. The owner checks availability and confirms by contacting the guest; the site does not collect payment.
- Hotel tables, public catalog-only read access, owner management access, and private booking-request access are set up with `supabase/hotels-bookings.sql`.
- Seasonal styling changes automatically by calendar month, with a small Christmas accent in December.
