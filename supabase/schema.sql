create extension if not exists pgcrypto;

create table if not exists public.licenses (
    id uuid primary key default gen_random_uuid(),
    key_hash text not null unique check (length(key_hash) = 64),
    active boolean not null default true,
    expires_at timestamptz,
    revoked_at timestamptz,
    created_at timestamptz not null default now()
);

alter table public.licenses enable row level security;

revoke all on table public.licenses from anon, authenticated;
grant select on table public.licenses to service_role;
