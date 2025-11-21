-- Supabase schema for the Tourism Landmarks project
-- PostgreSQL-compatible statements. Execute inside the Supabase SQL editor.

-- 1. Regions table -----------------------------------------------------------
create table if not exists public.regions (
  id bigserial primary key,
  region_name text not null unique,
  created_at timestamptz not null default now()
);

comment on table public.regions is 'Region dictionary for grouping landmarks.';
comment on column public.regions.region_name is 'Display name for the region.';

-- 2. Categories table --------------------------------------------------------
create table if not exists public.categories (
  id bigserial primary key,
  category_name text not null unique,
  created_at timestamptz not null default now()
);

comment on table public.categories is 'Thematic categories for landmarks.';
comment on column public.categories.category_name is 'Display name for the category.';

-- 3. Landmarks table ---------------------------------------------------------
create table if not exists public.landmarks (
  id bigserial primary key,
  name text not null,
  location text not null,
  description text,
  image_url text,
  region_id bigint not null references public.regions(id) on delete restrict,
  category_id bigint not null references public.categories(id) on delete restrict,
  average_rating numeric(3,1),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.landmarks is 'Master list of landmarks displayed in the app.';
comment on column public.landmarks.average_rating is 'Cached average rating, optional if computing on the fly.';

create index if not exists idx_landmarks_region_id on public.landmarks(region_id);
create index if not exists idx_landmarks_category_id on public.landmarks(category_id);

-- 4. Ratings table -----------------------------------------------------------
create table if not exists public.ratings (
  id bigserial primary key,
  landmark_id bigint not null references public.landmarks(id) on delete cascade,
  user_rating smallint not null check (user_rating between 1 and 5),
  rating_date timestamptz not null default now()
);

comment on table public.ratings is 'Per-user rating submissions.';

create index if not exists idx_ratings_landmark_id on public.ratings(landmark_id);

-- Optional helper: trigger to auto-update average_rating ---------------------
create or replace function public.update_landmark_average_rating()
returns trigger as $$
begin
  update public.landmarks l
     set average_rating = sub.avg_rating,
         updated_at = now()
    from (
      select landmark_id, round(avg(user_rating)::numeric, 1) as avg_rating
      from public.ratings
      where landmark_id = new.landmark_id
      group by landmark_id
    ) as sub
   where l.id = sub.landmark_id;
  return null;
end;
$$ language plpgsql;

drop trigger if exists trg_update_landmark_avg on public.ratings;
create trigger trg_update_landmark_avg
after insert or update or delete on public.ratings
for each row
execute function public.update_landmark_average_rating();


-- 5. Landmark media table -----------------------------------------------------
create table if not exists public.landmark_media (
  id bigserial primary key,
  landmark_id bigint not null references public.landmarks(id) on delete cascade,
  image_url text not null,
  source_name text not null,
  source_url text,
  license text,
  captured_at date,
  is_verified boolean not null default false,
  verified_by text,
  notes text,
  created_at timestamptz not null default now()
);

comment on table public.landmark_media is 'Stores curated/verified media for each landmark.';
comment on column public.landmark_media.source_name is 'Origin of the media asset (photographer, organization, etc).';
comment on column public.landmark_media.is_verified is 'Indicates whether the media has passed manual verification.';

create index if not exists idx_landmark_media_landmark_id on public.landmark_media(landmark_id);
create index if not exists idx_landmark_media_verified on public.landmark_media(landmark_id, is_verified);

-- Enable RLS and add policies for public read access ------------------------
-- Regions: allow public read access
alter table public.regions enable row level security;

create policy "Allow public read access to regions"
on public.regions
for select
using (true);

-- Categories: allow public read access
alter table public.categories enable row level security;

create policy "Allow public read access to categories"
on public.categories
for select
using (true);

-- Landmarks: allow public read access
alter table public.landmarks enable row level security;

create policy "Allow public read access to landmarks"
on public.landmarks
for select
using (true);

-- Landmark media: allow public read access
alter table public.landmark_media enable row level security;

create policy "Allow public read access to landmark_media"
on public.landmark_media
for select
using (true);


