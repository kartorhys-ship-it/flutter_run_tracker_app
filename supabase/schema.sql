-- Assignment 08: Run Tracker Supabase setup.
-- Enable anonymous sign-in in Supabase Auth before running the Flutter app.
-- Apply in the Supabase SQL editor or with the Supabase CLI.

create table if not exists public.run_tb (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  "runWhere" text not null check (length(btrim("runWhere")) > 0),
  "runPerson" text not null check (length(btrim("runPerson")) > 0),
  "runDistance" int4 not null check ("runDistance" > 0),
  -- Keeps the assignment column name; the value is a private object path, not a URL.
  "runImageUrl" text not null default ''
);

-- Upgrade the supplied public-demo schema without assigning its existing rows
-- to an arbitrary user. Legacy rows with a null user_id are denied by RLS.
alter table public.run_tb
  add column if not exists user_id uuid references auth.users(id) on delete cascade;
alter table public.run_tb alter column user_id set default auth.uid();
alter table public.run_tb
  add column if not exists "runImageUrl" text not null default '';

alter table public.run_tb enable row level security;
revoke all on table public.run_tb from anon;
grant select, insert, update, delete on table public.run_tb to authenticated;

-- Remove the permissive policies from the supplied coursework demo schema.
drop policy if exists "class_demo_full_access_run_tb" on public.run_tb;

drop policy if exists "run_tb_select_own" on public.run_tb;
create policy "run_tb_select_own"
  on public.run_tb for select to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists "run_tb_insert_own" on public.run_tb;
create policy "run_tb_insert_own"
  on public.run_tb for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists "run_tb_update_own" on public.run_tb;
create policy "run_tb_update_own"
  on public.run_tb for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists "run_tb_delete_own" on public.run_tb;
create policy "run_tb_delete_own"
  on public.run_tb for delete to authenticated
  using (user_id = (select auth.uid()));

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'run_bk',
  'run_bk',
  false,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Remove the supplied public-demo bucket policy, which was shared by all users.
drop policy if exists "class_demo_full_access_run_bk" on storage.objects;

drop policy if exists "run_bk_select_own" on storage.objects;
create policy "run_bk_select_own"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'run_bk'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "run_bk_insert_own" on storage.objects;
create policy "run_bk_insert_own"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'run_bk'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "run_bk_update_own" on storage.objects;
create policy "run_bk_update_own"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'run_bk'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'run_bk'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "run_bk_delete_own" on storage.objects;
create policy "run_bk_delete_own"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'run_bk'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
