-- Reset tables and sequences to start from 1
-- Execute in Supabase SQL Editor
-- WARNING: This will delete ALL data in these tables!

begin;

-- Step 1: Delete data in reverse dependency order (child tables first)
-- Note: TRUNCATE with CASCADE automatically handles foreign key constraints
truncate table public.ratings cascade;
truncate table public.landmark_media cascade;
truncate table public.landmarks cascade;
truncate table public.regions cascade;
truncate table public.categories cascade;

-- Step 2: Reset sequences to start from 1
-- TRUNCATE already resets sequences, but if you used DELETE instead, use these:
-- alter sequence public.regions_id_seq restart with 1;
-- alter sequence public.categories_id_seq restart with 1;
-- alter sequence public.landmarks_id_seq restart with 1;
-- alter sequence public.ratings_id_seq restart with 1;
-- alter sequence public.landmark_media_id_seq restart with 1;

commit;

-- Alternative method using DELETE (if you prefer):
-- begin;
-- delete from public.ratings;
-- delete from public.landmark_media;
-- delete from public.landmarks;
-- delete from public.regions;
-- delete from public.categories;
-- alter sequence public.regions_id_seq restart with 1;
-- alter sequence public.categories_id_seq restart with 1;
-- alter sequence public.landmarks_id_seq restart with 1;
-- alter sequence public.ratings_id_seq restart with 1;
-- alter sequence public.landmark_media_id_seq restart with 1;
-- commit;


