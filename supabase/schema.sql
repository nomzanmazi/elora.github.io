-- ELORA initial public-intake backend for Supabase (PostgreSQL).
-- Run this entire file in Supabase Dashboard > SQL Editor > New query.

create extension if not exists pgcrypto;

create table if not exists public.advertiser_applications (
  id uuid primary key default gen_random_uuid(),
  contact_name text not null,
  business_name text not null,
  email text not null,
  phone text,
  industry text,
  package_interest text,
  website_url text,
  promotion_details text not null,
  consent_given boolean not null default false check (consent_given = true),
  consent_at timestamptz not null default now(),
  status text not null default 'pending' check (status in ('pending','approved','declined','contacted')),
  created_at timestamptz not null default now()
);

create table if not exists public.elora_partners (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  email text not null,
  phone text,
  promotion_channel text,
  referral_code text not null unique,
  referral_url text not null,
  consent_given boolean not null default false check (consent_given = true),
  consent_at timestamptz not null default now(),
  status text not null default 'pending' check (status in ('pending','approved','suspended')),
  created_at timestamptz not null default now()
);

create table if not exists public.promotion_submissions (
  id uuid primary key default gen_random_uuid(),
  business_name text not null,
  promotion_title text not null,
  official_url text not null,
  contact_email text not null,
  offer_details text not null,
  consent_given boolean not null default false check (consent_given = true),
  consent_at timestamptz not null default now(),
  status text not null default 'pending' check (status in ('pending','approved','declined','needs_changes')),
  created_at timestamptz not null default now()
);

create table if not exists public.referral_visits (
  id uuid primary key default gen_random_uuid(),
  referral_code text not null,
  landing_path text,
  created_at timestamptz not null default now()
);

create index if not exists advertiser_applications_created_at_idx on public.advertiser_applications (created_at desc);
create index if not exists elora_partners_referral_code_idx on public.elora_partners (referral_code);
create index if not exists promotion_submissions_created_at_idx on public.promotion_submissions (created_at desc);
create index if not exists referral_visits_code_idx on public.referral_visits (referral_code);

alter table public.advertiser_applications enable row level security;
alter table public.elora_partners enable row level security;
alter table public.promotion_submissions enable row level security;
alter table public.referral_visits enable row level security;

-- Public visitors can submit applications. They cannot read, edit or delete records.
drop policy if exists "public submit advertiser application" on public.advertiser_applications;
create policy "public submit advertiser application" on public.advertiser_applications
  for insert to anon, authenticated with check (
    length(trim(contact_name)) between 2 and 120 and
    length(trim(business_name)) between 2 and 160 and
    length(trim(email)) between 5 and 254 and
    length(trim(promotion_details)) between 5 and 5000 and consent_given = true
  );

drop policy if exists "public submit partner application" on public.elora_partners;
create policy "public submit partner application" on public.elora_partners
  for insert to anon, authenticated with check (
    length(trim(full_name)) between 2 and 120 and
    length(trim(email)) between 5 and 254 and
    referral_code ~ '^EL[A-Z0-9]{6,10}$' and consent_given = true
  );

drop policy if exists "public submit promotion" on public.promotion_submissions;
create policy "public submit promotion" on public.promotion_submissions
  for insert to anon, authenticated with check (
    length(trim(business_name)) between 2 and 160 and
    length(trim(promotion_title)) between 3 and 180 and
    length(trim(contact_email)) between 5 and 254 and
    length(trim(offer_details)) between 5 and 5000 and
    official_url ~* '^https://' and consent_given = true
  );

drop policy if exists "public record referral visit" on public.referral_visits;
create policy "public record referral visit" on public.referral_visits
  for insert to anon, authenticated with check (referral_code ~ '^EL[A-Z0-9]{6,10}$');

-- No public SELECT/UPDATE/DELETE policies are intentionally created.
-- Review submissions in Supabase Table Editor using your owner account.
