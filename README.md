# RS Creative Labs — Client Work Tracker

A responsive, single-project client progress tracker built with HTML/CSS/JS and Supabase. Vercel-ready as a static site.

## Setup
1. Create a Supabase project.
2. In Supabase → SQL Editor, run all of `supabase-setup.sql`.
3. In Supabase → Authentication → Users, create your admin user. Keep Email authentication enabled and disable public sign-ups after creating your admin.
4. Copy the Project URL and anon/publishable key from Project Settings → API.
5. Open `config.js` and replace the two placeholder values with your Supabase Project URL and anon/publishable key. This is public browser configuration; never use the `service_role` key.
6. Deploy the folder to Vercel. Sign in on the live site using your admin account, create the project, add tasks, and copy the client link.
7. Share the client link. Clients do not need to configure anything or sign in.

## Deploy to Vercel
1. Upload this folder to a GitHub repository and import it in Vercel.
2. Set Framework Preset to **Other**; leave Build Command and Output Directory empty/default. The root `index.html` is served as a static site.
3. Deploy. The app is mobile responsive.

## Security notes
- Never put a Supabase `service_role` key in this app. Use only the anon/publishable key.
- Row Level Security policies are included in `supabase-setup.sql`.
- Public client access is read-only for all published projects and their tasks/updates. Anyone with the client URL can view published work; do not put confidential, financial, or patient data in this tracker.
- Restrict admin user creation in Supabase. Only users with a project owner record can manage its data.
