-- Eshq initial database schema (run in Supabase SQL Editor)
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null default 'عضو عشق',
 avatar_url text,
 bio text default '',
 level integer not null default 1,
 created_at timestamptz not null default now()
);
create table if not exists public.rooms (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 description text default '',
 owner_id uuid references public.profiles(id) on delete set null,
 is_active boolean not null default true,
 created_at timestamptz not null default now()
);
create table if not exists public.room_messages (
 id bigint generated always as identity primary key,
 room_id uuid not null references public.rooms(id) on delete cascade,
 sender_id uuid references public.profiles(id) on delete set null,
 body text not null,
 created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.rooms enable row level security;
alter table public.room_messages enable row level security;
create policy "Profiles readable by everyone" on public.profiles for select using (true);
create policy "Users update own profile" on public.profiles for update using (auth.uid() = id);
create policy "Active rooms readable" on public.rooms for select using (is_active = true);
create policy "Authenticated users create rooms" on public.rooms for insert to authenticated with check (auth.uid() = owner_id);
create policy "Room messages readable by signed-in users" on public.room_messages for select to authenticated using (true);
create policy "Users send own room messages" on public.room_messages for insert to authenticated with check (auth.uid() = sender_id);
