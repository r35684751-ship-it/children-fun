alter table public.website_submissions
add column if not exists profile_id text
generated always as (form_data ->> 'profile_id') stored;

create unique index if not exists
website_submissions_profile_id_unique
on public.website_submissions(profile_id);

drop policy if exists "Allow website form submissions"
on public.website_submissions;

create policy "Allow website form submissions"
on public.website_submissions
for insert to anon, authenticated
with check (true);

drop policy if exists "Allow website profile updates"
on public.website_submissions;

create policy "Allow website profile updates"
on public.website_submissions
for update to anon, authenticated
using (true)
with check (true);

grant insert, update on public.website_submissions
to anon, authenticated;
