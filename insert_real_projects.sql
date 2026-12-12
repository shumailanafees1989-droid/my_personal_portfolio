-- ==============================================================================
-- INSERT REAL PORTFOLIO PROJECTS INTO SUPABASE
-- Run this script in the Supabase SQL Editor:
-- https://supabase.com/dashboard/project/tncsmvdnusyrfmzknyhi/sql
-- ==============================================================================

-- 1. Clean existing mock/temporary rows if any
DELETE FROM public.projects;

-- 2. Insert designated projects into their correct categories ('video', 'web', 'art')
INSERT INTO public.projects 
    (title, slug, category, description, tags, image_url, video_url, featured, order_index)
VALUES
    -- 1. AI ART
    (
        'Cosy Bedroom AI Portrait',
        'cosy-bedroom-portrait',
        'art',
        'Cinematic generative character portrait with warm atmospheric lighting, cozy bedroom depth, and hyper-detailed photorealism.',
        ARRAY['AI Art', 'Midjourney', 'Prompt Engineering', 'Digital Character'],
        '/media/ai-art/casual-portrait-cosy-bedroom.png',
        NULL,
        true,
        1
    ),

    -- 2. UGC ADS
    (
        'Rice Cream UGC Ad',
        'ugc-commercial-spot-1',
        'video',
        'Beauty & skincare UGC promotional ad showcasing Rice Cream benefits with engaging short-form hooks tailored for TikTok and Instagram Reels.',
        ARRAY['Beauty & Skincare', 'UGC Ad', 'TikTok Ad', 'Reels Marketing'],
        NULL,
        '/media/videos/ugc-ads/ugc-brand-ad-1.mp4',
        true,
        2
    ),
    (
        'Sunscreen UGC Ad',
        'ugc-commercial-spot-2',
        'video',
        'Authentic skincare UGC commercial highlighting daily Sunscreen protection and texture demo to maximize retention and brand conversions.',
        ARRAY['Beauty & Skincare', 'UGC Ad', 'Product Demo', 'E-Commerce'],
        NULL,
        '/media/videos/ugc-ads/ugc-brand-ad-2.mp4',
        true,
        3
    ),
    (
        'Spice UGC Ad',
        'ugc-spice-ad',
        'video',
        'Relatable culinary & food brand UGC commercial showcasing authentic kitchen storytelling and high-retention short-form ad hooks.',
        ARRAY['Food & Kitchen', 'UGC Ad', 'Brand Commercial', 'Short-Form Video'],
        NULL,
        '/media/videos/ugc-ads/ugc-spice-ad.mp4',
        true,
        4
    ),

    -- 3. JUNGLE MUSHAIRA COMEDY
    (
        'Jungle Ka Mushaira - Episode 1',
        'jungle-mushaira-ep-1',
        'video',
        'Hilarious animated Urdu poetry gathering where wild jungle animals recite humorous shero-shayari with distinct comedic character personalities.',
        ARRAY['Urdu Mushaira', 'Character Animation', 'Urdu Comedy', 'Voice Acting'],
        NULL,
        '/media/videos/jungle-mushaira/jungle-ka-mushaira-part-1.mp4',
        true,
        5
    ),
    (
        'Jungle Ka Mushaira - Episode 2',
        'jungle-mushaira-ep-2',
        'video',
        'The continuation of the viral Jungle Mushaira series featuring new animal poet characters, quick-witted rhymes, and vibrant animated stage visuals.',
        ARRAY['Animal Comedy', 'Mushaira Shayari', '3D Animation', 'Voice Drama'],
        NULL,
        '/media/videos/jungle-mushaira/jungle-ka-mushaira-part-2.mp4',
        false,
        6
    ),

    -- 4. COMEDY & ANIMAL STORIES
    (
        'Matar Ki Funny Kahani',
        'matar-funny-story',
        'video',
        'Whimsical comedic animated story featuring anthropomorphic green peas on an unexpected funny kitchen adventure.',
        ARRAY['Comedy Story', 'Cartoon Animation', 'Kids Humor', 'Funny Urdu'],
        NULL,
        '/media/videos/comedy-stories/matar-ki-funny-kahani.mp4',
        false,
        7
    ),
    (
        'Puppy & Kitten Playful Tale',
        'puppy-and-cat-story',
        'video',
        'Endearing animated children''s story about an adventurous puppy and a mischievous kitten learning teamwork through playful antics.',
        ARRAY['Pet Animation', 'Heartwarming Story', 'Cute Animals', 'Family Comedy'],
        NULL,
        '/media/videos/comedy-stories/puppy-and-cat-story.mp4',
        false,
        8
    ),

    -- 5. COOKING & FAMILY VLOG
    (
        'Cooking Nahari & Family Gossip Vlog',
        'cooking-nahari-vlog',
        'video',
        'Warm, relatable culinary lifestyle vlog featuring the traditional step-by-step preparation of flavorful Karachi Nahari paired with lively family banter.',
        ARRAY['Cooking Vlog', 'Nahari Recipe', 'Family Gossip', 'Pakistani Food'],
        NULL,
        '/media/videos/cooking-vlog/cooking-nahari-family-gossip.mp4',
        true,
        9
    ),

    -- 6. MORAL STORIES FOR KIDS
    (
        'Sachai Ki Barkat (Moral Story for Kids)',
        'sachai-ki-barkat-story',
        'video',
        'An emotional, educational moral story teaching young audiences the importance and lasting blessings of honesty and truthfulness in life.',
        ARRAY['Moral Story', 'Kids Learning', 'Islamic Values', 'Inspirational Tale'],
        NULL,
        '/media/videos/moral-stories/sachai-ki-barkat-moral-story.mp4',
        true,
        10
    ),

    -- 7. TRAVEL VLOG
    (
        'Cinematic Mountain Travel Vlog',
        'cinematic-travel-vlog',
        'video',
        'A visually stunning cinematic travel reel highlighting epic mountain vistas, cinematic motion design, and rich audio design.',
        ARRAY['Travel Vlog', 'Cinematic Drone', '4K Landscapes', 'Color Grading'],
        NULL,
        '/media/videos/travel-vlog/cinematic-travel-vlog.mp4',
        false,
        11
    ),

    -- 8. WEB & CRM APPLICATION
    (
        'Pizza POS & Customer CRM System',
        'pizza-crm-system',
        'web',
        'A full-featured responsive restaurant management and customer relationship web app with interactive order tracking, customer analytics, and database integration.',
        ARRAY['Web App', 'JavaScript', 'Supabase', 'CRM System'],
        '/banner.png',
        NULL,
        true,
        12
    );

-- Verify the inserted projects
SELECT id, title, category, order_index FROM public.projects ORDER BY order_index ASC;
