-- Create daily_journals table for HeyFriend Journal Backend
create table if not exists public.daily_journals (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    journal_date date not null,
    morning_mood text,
    morning_key_event text,
    morning_main_thought text,
    afternoon_mood text,
    afternoon_key_event text,
    afternoon_main_thought text,
    evening_mood text,
    evening_key_event text,
    evening_main_thought text,
    daily_summary text,
    ai_reflection text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null,
    updated_at timestamp with time zone default timezone('utc'::text, now()) not null,
    unique(user_id, journal_date)
);

-- Enable Row Level Security (RLS)
alter table public.daily_journals enable row level security;

-- Add RLS Policies
drop policy if exists "Users can view their own daily journals." on public.daily_journals;
create policy "Users can view their own daily journals." on public.daily_journals
    for select using (auth.uid() = user_id);

drop policy if exists "Users can insert their own daily journals." on public.daily_journals;
create policy "Users can insert their own daily journals." on public.daily_journals
    for insert with check (auth.uid() = user_id);

drop policy if exists "Users can update their own daily journals." on public.daily_journals;
create policy "Users can update their own daily journals." on public.daily_journals
    for update using (auth.uid() = user_id);
