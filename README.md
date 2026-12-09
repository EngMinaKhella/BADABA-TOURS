# BADABATOURS AGENCY

Arabic, responsive tourism agency website with destination and trip sections, Facebook and phone links, WhatsApp inquiry form, and Supabase inquiry storage.

## Preview

Open `index.html` in a browser. The page uses Google Fonts and Unsplash images, so those visual assets need an internet connection.

## Contact details

The site is connected to:

- Calls: `01228881845` (`tel:+201228881845`)
- WhatsApp: `0109320891` (`https://wa.me/20109320891`)
- Facebook: `https://www.facebook.com/profile.php?id=61552817503911`

To update a number or social URL later, search for the current value in `index.html` and `app.js`.

## Supabase inquiry storage

1. The `BADABATOURS` Supabase project and `public.inquiries` table are already set up. The SQL file is kept here for reference.
2. The project URL is already configured in `config.js`. Paste the project publishable key into `supabaseAnonKey` to enable saving inquiries.
3. The public form can insert inquiries only. Row Level Security is enabled, and visitors cannot read or change submitted inquiries.

The form prepares a WhatsApp message and saves the inquiry to Supabase when configured. Visitors can submit only; they cannot read or edit submitted inquiries. Never put a service role or secret key in `config.js`.

## Vercel and GitHub

Import this folder's GitHub repository into Vercel; it is a static site and needs no build command. If Supabase is enabled, keep only the public anon/publishable key in `config.js`; database access is limited by the SQL policy. A custom domain can be connected from Vercel after deployment.

