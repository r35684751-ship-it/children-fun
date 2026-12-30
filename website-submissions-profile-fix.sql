alter table public.website_submissions
drop column if exists profile_id;

alter table public.website_submissions
add column profile_id text;

create unique index if not exists website_submissions_profile_id_unique
on public.website_submissions(profile_id);

grant select, insert, update on public.website_submissions
to anon, authenticated;
