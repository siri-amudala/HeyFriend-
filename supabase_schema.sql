-- HEYFRIEND DATABASE SCHEMA SETUP SCRIPT
-- Copy and paste this script into your Supabase SQL Editor.

-- Enable UUID extension
create extension if not exists "uuid-ossp";

--------------------------------------------------------------------------------
-- 1. PROFILES TABLE
--------------------------------------------------------------------------------
create table public.profiles (
    id uuid references auth.users on delete cascade primary key,
    full_name text not null,
    age integer,
    gender text check (gender in ('Male', 'Female', 'Other', 'Prefer not to say')),
    education text,
    occupation text,
    interests text[],
    hobbies text[],
    personal_bio text,
    career_aspirations text,
    profile_completion_status integer default 0,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null,
    updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable Row Level Security (RLS)
alter table public.profiles enable row level security;

-- RLS Policies for Profiles
create policy "Users can view their own profile." on public.profiles
    for select using (auth.uid() = id);

create policy "Users can update their own profile." on public.profiles
    for update using (auth.uid() = id);

create policy "Users can insert their own profile." on public.profiles
    for insert with check (auth.uid() = id);

--------------------------------------------------------------------------------
-- 2. CONVERSATIONS TABLE
--------------------------------------------------------------------------------
create table public.conversations (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    started_at timestamp with time zone default timezone('utc'::text, now()) not null,
    summary text,
    overall_emotional_state text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.conversations enable row level security;

-- RLS Policies for Conversations
create policy "Users can view their own conversations." on public.conversations
    for select using (auth.uid() = user_id);

create policy "Users can insert their own conversations." on public.conversations
    for insert with check (auth.uid() = user_id);

create policy "Users can update their own conversations." on public.conversations
    for update using (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 3. MESSAGES TABLE
--------------------------------------------------------------------------------
create table public.messages (
    id uuid default gen_random_uuid() primary key,
    conversation_id uuid references public.conversations on delete cascade not null,
    user_id uuid references auth.users on delete cascade not null,
    sender text check (sender in ('user', 'ai')) not null,
    message_text text not null,
    audio_url text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.messages enable row level security;

-- RLS Policies for Messages
create policy "Users can view messages of their own conversations." on public.messages
    for select using (auth.uid() = user_id);

create policy "Users can insert messages into their own conversations." on public.messages
    for insert with check (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 4. EMOTIONS TABLE
--------------------------------------------------------------------------------
create table public.emotions (
    id uuid default gen_random_uuid() primary key,
    message_id uuid references public.messages on delete cascade,
    user_id uuid references auth.users on delete cascade not null,
    emotion text check (emotion in ('Happy', 'Sad', 'Angry', 'Stressed', 'Anxious', 'Neutral')) not null,
    intensity text check (intensity in ('Low', 'Medium', 'High')) not null,
    analysis_date timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.emotions enable row level security;

-- RLS Policies for Emotions
create policy "Users can view their own emotion records." on public.emotions
    for select using (auth.uid() = user_id);

create policy "Users can insert their own emotion records." on public.emotions
    for insert with check (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 5. MEMORIES TABLE
--------------------------------------------------------------------------------
create table public.memories (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    title text not null,
    type text check (type in ('goal', 'relationship', 'preference', 'event', 'achievement', 'other')) not null,
    description text not null,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null,
    updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.memories enable row level security;

-- RLS Policies for Memories
create policy "Users can view their own memories." on public.memories
    for select using (auth.uid() = user_id);

create policy "Users can insert their own memories." on public.memories
    for insert with check (auth.uid() = user_id);

create policy "Users can update their own memories." on public.memories
    for update using (auth.uid() = user_id);

create policy "Users can delete their own memories." on public.memories
    for delete using (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 6. LIFE EVENTS (TIMELINE) TABLE
--------------------------------------------------------------------------------
create table public.life_events (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    title text not null,
    description text,
    category text check (category in ('Education', 'Career', 'Relationship', 'Health', 'Personal Achievement', 'Other')) not null,
    event_date date not null,
    emotional_impact text check (emotional_impact in ('Positive', 'Neutral', 'Negative')) not null,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null,
    updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.life_events enable row level security;

-- RLS Policies for Life Events
create policy "Users can view their own life events." on public.life_events
    for select using (auth.uid() = user_id);

create policy "Users can insert their own life events." on public.life_events
    for insert with check (auth.uid() = user_id);

create policy "Users can update their own life events." on public.life_events
    for update using (auth.uid() = user_id);

create policy "Users can delete their own life events." on public.life_events
    for delete using (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 7. GOALS TABLE
--------------------------------------------------------------------------------
create table public.goals (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    title text not null,
    description text,
    category text check (category in ('Academic', 'Career', 'Health', 'Personal Development', 'Other')) not null,
    type text check (type in ('Short-Term', 'Long-Term')) not null,
    start_date date default current_date not null,
    target_date date not null,
    priority text check (priority in ('Low', 'Medium', 'High')) not null,
    progress_percentage integer default 0 check (progress_percentage >= 0 and progress_percentage <= 100),
    status text check (status in ('Not Started', 'In Progress', 'Completed', 'On Hold')) default 'Not Started' not null,
    notes text,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null,
    updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.goals enable row level security;

-- RLS Policies for Goals
create policy "Users can view their own goals." on public.goals
    for select using (auth.uid() = user_id);

create policy "Users can insert their own goals." on public.goals
    for insert with check (auth.uid() = user_id);

create policy "Users can update their own goals." on public.goals
    for update using (auth.uid() = user_id);

create policy "Users can delete their own goals." on public.goals
    for delete using (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 8. REFLECTION SESSIONS (REVERSE TALK MODE) TABLE
--------------------------------------------------------------------------------
create table public.reflection_sessions (
    id uuid default gen_random_uuid() primary key,
    user_id uuid references auth.users on delete cascade not null,
    question_text text not null,
    topic_category text not null,
    user_response text not null,
    created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable RLS
alter table public.reflection_sessions enable row level security;

-- RLS Policies for Reflection Sessions
create policy "Users can view their own reflection sessions." on public.reflection_sessions
    for select using (auth.uid() = user_id);

create policy "Users can insert their own reflection sessions." on public.reflection_sessions
    for insert with check (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 9. DAILY JOURNALS TABLE
--------------------------------------------------------------------------------
create table public.daily_journals (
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

-- Enable RLS
alter table public.daily_journals enable row level security;

-- RLS Policies for Daily Journals
create policy "Users can view their own daily journals." on public.daily_journals
    for select using (auth.uid() = user_id);

create policy "Users can insert their own daily journals." on public.daily_journals
    for insert with check (auth.uid() = user_id);

create policy "Users can update their own daily journals." on public.daily_journals
    for update using (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- 10. DATABASE CLEANUP / RESET SCRIPT
-- Execute this block in the SQL Editor to start fresh:
--
-- truncate table public.messages cascade;
-- truncate table public.conversations cascade;
-- truncate table public.reflection_sessions cascade;
-- truncate table public.emotions cascade;
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- TRIGGERS FOR PROFILE CREATION ON USER SIGNUP
--------------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', '')
  );
  return new;
end;
$$ language plpgsql security definer;

-- Recreate trigger if exists
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

