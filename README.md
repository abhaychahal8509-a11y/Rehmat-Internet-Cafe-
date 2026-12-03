# Rehmat Internet Cafe — Premium Website + Private Admin

A responsive navy-and-gold business website with a separate Supabase-authenticated admin dashboard. Public visitors do not see admin controls or an admin link. The admin route is `admin.html`; it is also marked `noindex,nofollow`. Real security is enforced by Supabase Auth and Row Level Security (RLS), not by the hidden URL.

## Included

- `index.html`, `styles.css`, `app.js` — public website
- `admin.html`, `admin.css`, `admin.js` — private admin login and dashboard
- `config.js` — Supabase project configuration (safe public anon/publishable key only)
- `supabase/schema.sql` — tables, seed service data, RLS policies and gallery bucket

Admin can add/edit/delete services and prices, publish job notices, edit contact details, and upload/delete gallery images. Service and notice data are loaded dynamically from Supabase on the public site.

## Setup (one time)

1. Create a project at https://supabase.com/.
2. In Supabase, open **SQL Editor → New query**, paste all of `supabase/schema.sql`, and run it.
3. In **Authentication → Providers**, ensure Email is enabled. Turn off public sign-ups after creating your own admin user, if you do not need customer accounts.
4. In **Authentication → Users**, create your administrator user with your own email and a strong password.
5. Grant that user the admin role securely. In Supabase SQL Editor, run this, replacing the email with the exact admin email you created:

   ```sql
   update auth.users
   set raw_app_meta_data = coalesce(raw_app_meta_data, '{}'::jsonb) || '{"role":"admin"}'::jsonb
   where email = 'YOUR-ADMIN-EMAIL';
   ```

   This uses `app_metadata` (not user-editable `user_metadata`). Do not grant admin role through a public sign-up form. After changing the role, sign out and sign back in so the new JWT includes the role.

6. Open `config.js` and replace:
   - `YOUR_SUPABASE_URL` with the Project URL from **Project Settings → API**.
   - `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY` with the anon/public publishable key from the same page.
   - Set `WHATSAPP_NUMBER` to your number with country code and digits only, e.g. `919876543210`.

   Never put the `service_role` key in `config.js` or any browser-side file.

7. Update your business phone, WhatsApp, address and opening hours in the Admin → Website settings screen. Review all service prices before publishing; the prefilled amounts are starter content based on earlier information and may need updating.

## Deploy to Vercel

1. Create a new GitHub repository and upload the contents of this folder (the files themselves, not the containing folder).
2. In Vercel choose **Add New → Project**, import the repository, and deploy. No build command is needed; this is a static site.
3. Your public website opens at the Vercel project URL. Your private admin page is at `/admin.html`.
4. If using a custom domain, add it in Vercel → Project → Settings → Domains.

## Security notes

- The public website has no admin link or editing controls.
- Admin dashboard requires Supabase email/password sign-in and checks the trusted JWT `app_metadata.role` claim.
- Database and Storage RLS policies independently reject writes from non-admin accounts.
- Do not expose service-role credentials. Do not create a public “make me admin” endpoint.
- Use a strong unique admin password and enable MFA in Supabase Auth if available for your project.
- `noindex` is a search-engine hint, not access control; Supabase Auth + RLS are the actual protection.

## Customization

The public website currently includes starter services and starter price labels. The admin panel is the source of truth after Supabase is configured. Gallery uploads are managed in the admin panel; this first release provides the upload manager, but the public homepage does not yet display a gallery section.
