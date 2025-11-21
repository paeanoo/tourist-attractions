    -- Home page content tables and data
    -- Execute in Supabase SQL editor

    -- 1. Home hero image table ---------------------------------------------------
    create table if not exists public.home_hero (
    id bigserial primary key,
    image_url text not null,
    is_active boolean not null default true,
    display_order integer not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
    );

    comment on table public.home_hero is 'Hero background image for homepage.';
    comment on column public.home_hero.is_active is 'Whether this hero image is currently active.';
    comment on column public.home_hero.display_order is 'Order for displaying multiple hero images (if needed).';

    -- 2. Travel collections table ------------------------------------------------
    create table if not exists public.home_travel_collections (
    id bigserial primary key,
    title text not null,
    location text not null,
    description text not null,
    tips text,
    image_url text not null,
    display_order integer not null default 0,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
    );

    comment on table public.home_travel_collections is 'Travel route collections displayed on homepage.';
    comment on column public.home_travel_collections.display_order is 'Order for displaying collections.';

    create index if not exists idx_travel_collections_order on public.home_travel_collections(display_order, is_active);

    -- 3. Inspiration gallery table -----------------------------------------------
    create table if not exists public.home_inspiration_gallery (
    id bigserial primary key,
    title text not null,
    caption text not null,
    image_url text not null,
    display_order integer not null default 0,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
    );

    comment on table public.home_inspiration_gallery is 'Inspiration gallery images displayed on homepage.';
    comment on column public.home_inspiration_gallery.display_order is 'Order for displaying gallery items.';

    create index if not exists idx_inspiration_gallery_order on public.home_inspiration_gallery(display_order, is_active);

    -- Insert hero image ----------------------------------------------------------
    insert into public.home_hero (image_url, is_active, display_order)
    values (
    'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?auto=format&fit=crop&w=1600&q=80',
    true,
    0
    )
    on conflict do nothing;

    -- Insert travel collections --------------------------------------------------
    insert into public.home_travel_collections (title, location, description, tips, image_url, display_order, is_active)
    values
    (
        '山海云开',
        '黄山 · 安徽',
        '迎客松与云海同框，搭配宏村晨光，两天就能收集徽州水墨的经典画面。',
        '11 月-次年 3 月云海概率高，需提前关注缆车开放情况。',
        'https://www.peopo.org/files/public/styles/wide/public/images/22577/%E6%9A%AE%E8%89%B2.jpg.webp?itok=_vuPYqzr',
        0,
        true
    ),
    (
        '喀斯特慢游',
        '阳朔 · 广西',
        '骑行十里画廊、遇龙河竹筏与漓江夜景，一次旅程体验山水与田园节奏。',
        '建议傍晚进入兴坪古镇，等待渔火星光上岸拍摄倒影。',
        'https://ak-d.tripcdn.com/images/1mi3e224x95pttaw18E3B_W_400_0_R5_Q90.jpg?proc=source%2Ftrip',
        1,
        true
    ),
    (
        '高原旷野',
        '香格里拉 · 云南',
        '普达措湖面倒映苍穹，松赞林寺晨钟暮鼓，适合想要"停驻"的旅行者。',
        '高原早晚温差大，建议分层穿搭并备好保温水壶。',
        'https://ak-d.tripcdn.com/images/1mi1l224x9673k57nA691_W_400_0_R5_Q90.jpg?proc=source%2Ftrip',
        2,
        true
    )
    on conflict do nothing;

    -- Insert inspiration gallery -------------------------------------------------
    insert into public.home_inspiration_gallery (title, caption, image_url, display_order, is_active)
    values
    (
        '张家界峰林晨雾',
        '清晨 6 点开始有金色光洒落，云雾漂浮在砂岩峰林之间。',
        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1000&q=80',
        0,
        true
    ),
    (
        '九寨沟彩池',
        '钙华梯田与落叶松构成高饱和色块，秋季透明度最高。',
        'https://photo.settour.com.tw/900x600/https%3A//www.settour.com.tw/ss_img/info/location/CTU/U0/CTU0000267/CTU0000267_85990.jpg',
        1,
        true
    ),
    (
        '亚龙湾拾光',
        '清晨潮水退去后留下的平滑沙滩，适合脚踩浪花散步。',
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1000&q=80',
        2,
        true
    )
    on conflict do nothing;

    -- Enable RLS and add policies for public read access ------------------------
    -- Home hero: allow public read access
    alter table public.home_hero enable row level security;
    
    create policy "Allow public read access to home_hero"
    on public.home_hero
    for select
    using (true);
    
    -- Travel collections: allow public read access
    alter table public.home_travel_collections enable row level security;
    
    create policy "Allow public read access to home_travel_collections"
    on public.home_travel_collections
    for select
    using (true);
    
    -- Inspiration gallery: allow public read access
    alter table public.home_inspiration_gallery enable row level security;
    
    create policy "Allow public read access to home_inspiration_gallery"
    on public.home_inspiration_gallery
    for select
    using (true);

