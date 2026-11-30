-- Reading Books: private per-user library storage.
-- Run in a NEW Supabase project's SQL editor.
create table if not exists public.reading_books_library (
 user_id uuid primary key references auth.users(id) on delete cascade,
 revision bigint not null default 1 check (revision > 0),
 library jsonb not null check (jsonb_typeof(library) = 'object' and jsonb_typeof(library->'books') = 'array'),
 updated_at timestamptz not null default now()
);
alter table public.reading_books_library enable row level security;
revoke all on public.reading_books_library from anon, public;
grant select, insert, update on public.reading_books_library to authenticated;
drop policy if exists reading_books_select on public.reading_books_library;
create policy reading_books_select on public.reading_books_library for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists reading_books_insert on public.reading_books_library;
create policy reading_books_insert on public.reading_books_library for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists reading_books_update on public.reading_books_library;
create policy reading_books_update on public.reading_books_library for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
