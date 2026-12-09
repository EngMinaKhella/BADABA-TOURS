# BADABATOURS AGENCY

Arabic, responsive tourism agency website with destination and trip sections, Facebook and phone links, WhatsApp inquiry form, and Supabase inquiry storage with an owner trip dashboard.

## Preview

Open `index.html` in a browser. The page uses Google Fonts and Unsplash images, so those visual assets need an internet connection.

## Contact details

The site is connected to:

- Calls: `01093200891` (`tel:+201093200891`)
- WhatsApp: `01093200891` (`https://wa.me/201093200891`)
- Facebook: `https://www.facebook.com/profile.php?id=61552817503911`

To update a number or social URL later, search for the current value in `index.html` and `app.js`.

## Owner dashboard and inquiry email

- Open `/admin.html` and request a sign-in link using the owner email.
- The SQL migration `supabase/owner-portal.sql` creates the owner allowlist, trip catalog, image bucket and private inquiry access. Run it in Supabase SQL Editor before using the dashboard.
- The Edge Function in `supabase/functions/notify-inquiry/index.ts` emails the owner after a form submission. Set `INQUIRY_NOTIFY_EMAIL` and `RESEND_API_KEY` as Supabase Edge Function secrets and deploy the function. A Resend API key is required for email delivery.

## Supabase inquiry storage

1. The `BADABATOURS` Supabase project and `public.inquiries` table are already set up. The SQL file is kept here for reference.
2. The project URL is already configured in `config.js`. Paste the project publishable key into `supabaseAnonKey` to enable saving inquiries.
3. The public form can insert inquiries only. Row Level Security is enabled, and visitors cannot read or change submitted inquiries.

The form saves the inquiry and requests an owner email notification. It does not redirect the visitor to WhatsApp. Visitors can submit only; they cannot read or edit submitted inquiries. Never put a service role or secret key in `config.js`.

## Vercel and GitHub

Import this folder's GitHub repository into Vercel; it is a static site and needs no build command. If Supabase is enabled, keep only the public anon/publishable key in `config.js`; database access is limited by the SQL policy. A custom domain can be connected from Vercel after deployment.


