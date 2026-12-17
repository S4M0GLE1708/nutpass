-- NutPass community: database blueprint for Supabase (Postgres). NOT live yet.
-- Sign-in uses Supabase Auth email one-time codes (6 digits), sent through Resend (custom SMTP).
-- Every table has row-level security: people can only change their own rows; moderators use the service role.

create table profiles (
  id uuid primary key references auth.users on delete cascade,
  nick text unique not null check (char_length(nick) between 3 and 20),
  allergies text[],                         -- health data: only if the user ticked the opt-in box
  allergy_consent_at timestamptz,
  is_moderator boolean not null default false,
  created_at timestamptz not null default now()
);

create table place_notes (
  id uuid primary key default gen_random_uuid(),
  place_id text not null,                   -- Google place id (we store the id only, not Google content)
  user_id uuid not null references profiles on delete cascade,
  facts text[] not null default '{}' check (facts <@ array['peanut','treenut','coconut','shared','menu','kitchen','pan']),
  card_understood text check (card_understood in ('yes','partly','no')),
  dish text check (char_length(dish) <= 40),
  comment text check (char_length(comment) <= 200),
  comment_status text not null default 'none' check (comment_status in ('none','pending','ok','no')),
  status text not null default 'live' check (status in ('live','hidden','removed')),
  visited_month date not null default date_trunc('month', now()),
  updated_at timestamptz not null default now(),
  unique (place_id, user_id)                -- one note per person per place
);
-- "I had a reaction" is deliberately NOT stored here. It stays on the phone.

create table reports (
  id uuid primary key default gen_random_uuid(),
  note_id uuid not null references place_notes on delete cascade,
  user_id uuid references profiles on delete set null,
  reason text not null check (reason in ('wrong','rude','spam','owner')),
  created_at timestamptz not null default now(),
  unique (note_id, user_id)
);

create table card_feedback (               -- "did they understand?" taps, no account needed
  id bigint generated always as identity primary key,
  country text not null, region text not null,
  answer text not null check (answer in ('yes','partly','no')),
  card_version text not null,
  created_at timestamptz not null default now()
);

create table card_suggestions (
  id uuid primary key default gen_random_uuid(),
  country text not null, region text not null, line int not null,
  wording text not null check (char_length(wording) <= 300),
  reason text check (char_length(reason) <= 200),
  user_id uuid references profiles on delete cascade,
  status text not null default 'pending' check (status in ('pending','live','no')),
  checked_by text, checked_at timestamptz,  -- native speaker sign-off, logged with date
  created_at timestamptz not null default now()
);
create table suggestion_votes (
  suggestion_id uuid references card_suggestions on delete cascade,
  user_id uuid references profiles on delete cascade,
  primary key (suggestion_id, user_id)
);

create table restaurant_claims (
  id uuid primary key default gen_random_uuid(),
  place_id text not null, role text, business_email text not null,
  user_id uuid references profiles on delete set null,
  status text not null default 'pending' check (status in ('pending','verified','no')),
  created_at timestamptz not null default now()
);

alter table profiles enable row level security;
alter table place_notes enable row level security;
alter table reports enable row level security;
alter table card_feedback enable row level security;
alter table card_suggestions enable row level security;
alter table suggestion_votes enable row level security;
alter table restaurant_claims enable row level security;

create policy "own profile" on profiles for all using (auth.uid() = id) with check (auth.uid() = id and is_moderator = false);
-- public sees only live notes, and only nickname via a view (never email)
create policy "read live notes" on place_notes for select using (status = 'live' or auth.uid() = user_id);
create policy "write own notes" on place_notes for insert with check (auth.uid() = user_id and comment_status in ('none','pending') and status = 'live');
create policy "edit own notes" on place_notes for update using (auth.uid() = user_id) with check (auth.uid() = user_id and comment_status in ('none','pending') and status = 'live');
create policy "delete own notes" on place_notes for delete using (auth.uid() = user_id);
create policy "report" on reports for insert with check (auth.uid() = user_id);
create policy "tap feedback" on card_feedback for insert with check (true);
create policy "read feedback" on card_feedback for select using (true);
create policy "read suggestions" on card_suggestions for select using (status <> 'no' or auth.uid() = user_id);
create policy "suggest" on card_suggestions for insert with check (auth.uid() = user_id and status = 'pending');
create policy "vote" on suggestion_votes for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "claim" on restaurant_claims for insert with check (true);

-- Public view: what travellers see. Comments only once a person approved them.
create view public_notes with (security_invoker = true) as
  select n.id, n.place_id, p.nick, n.facts, n.card_understood, n.dish,
         case when n.comment_status = 'ok' then n.comment end as comment, n.visited_month
  from place_notes n join profiles p on p.id = n.user_id where n.status = 'live';

-- Two reports hide a note until a moderator looks
create function hide_on_reports() returns trigger language plpgsql security definer as $$
begin
  update place_notes set status = 'hidden'
   where id = new.note_id and status = 'live'
     and (select count(*) from reports where note_id = new.note_id) >= 2;
  return new;
end $$;
create trigger reports_hide after insert on reports for each row execute function hide_on_reports();
