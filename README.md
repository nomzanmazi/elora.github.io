# ELORA website

Static website for ELORA. Deploy the repository with Cloudflare Pages.

## Cloudflare Pages settings
- Framework preset: None
- Build command: leave blank
- Build output directory: `/` (repository root)

## Supabase
The browser configuration is in `supabase/config.js` and uses the public publishable key. Never place a service-role or secret key in frontend files.
The schema is retained in `supabase/schema.sql`. The existing Supabase project has the four public tables with RLS enabled; review policies and test submissions before promoting the site publicly.

## Deployment
Connect this GitHub repository to Cloudflare Pages and deploy the `main` branch.
