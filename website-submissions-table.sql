create table if not exists public.website_submissions (
    id uuid primary key default gen_random_uuid(),
    created_at timestamptz not null default now(),
    page_name text,
    form_name text,
    user_name text,
    user_email text,
    form_data jsonb not null default '{}'::jsonb,
    source_url text
);

alter table public.website_submissions enable row level security;

drop policy if exists "Allow website form submissions"
on public.website_submissions;

create policy "Allow website form submissions"
on public.website_submissions
for insert
to anon, authenticated
with check (true);

grant insert on public.website_submissions to anon, authenticated;
