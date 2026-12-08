# RinggitFlow

Personal MYR expense tracker (iOS-style PWA) with offline-first storage and Supabase cloud sync.

## Files
- `index.html` – the app
- `manifest.webmanifest`, `sw.js`, `icons/` – install-to-Home-Screen + offline support
- `supabase/schema.sql` – database schema (already applied to the RinggitFlow Supabase project)

## Deploy on GitHub Pages
1. Upload all files to the root of the `RinggitFlow` repo (keep the `icons/` and `supabase/` folders).
2. Repo → Settings → Pages → Source: *Deploy from a branch* → `main` / `(root)` → Save.
3. Your app will be at `https://<your-username>.github.io/RinggitFlow/`.

## One-time Supabase setting (needed for sign-up emails)
Supabase Dashboard → RinggitFlow project → Authentication → URL Configuration:
- **Site URL:** `https://<your-username>.github.io/RinggitFlow/`
- **Redirect URLs:** add the same URL.

## Install on iPhone
Open the Pages URL in Safari → Share → *Add to Home Screen*. Sign in under Settings → Cloud Sync.
