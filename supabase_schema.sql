-- ==============================================================================
-- SUPABASE DATABASE SETUP & SCHEMA
-- Project: Alex Rivera Portfolio
-- Author: Shumaila Nafees Studio
-- ==============================================================================
-- INSTRUCTIONS FOR RUNNING:
-- 1. Open your Supabase Dashboard: https://supabase.com/dashboard
-- 2. Select your Project (or create a new free project).
-- 3. Click on the "SQL Editor" tab in the left sidebar.
-- 4. Click "New Query", paste this entire script, and click "RUN" (or Ctrl + Enter).
-- ==============================================================================

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ==============================================================================
-- 2. TABLE: PROJECTS (Portfolio showcases for Video, Web & Art)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    slug TEXT UNIQUE,
    category TEXT NOT NULL CHECK (category IN ('video', 'web', 'art')),
    description TEXT NOT NULL,
    client_name TEXT,
    tags TEXT[] DEFAULT '{}',
    image_url TEXT,
    video_url TEXT,
    featured BOOLEAN DEFAULT false,
    order_index INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc', NOW()) NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc', NOW()) NOT NULL
);

-- ==============================================================================
-- 3. TABLE: CONTACT INQUIRIES (Lead captures from portfolio contact form)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.contact_inquiries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    email TEXT NOT NULL,
    project_type TEXT NOT NULL,
    budget TEXT,
    message TEXT NOT NULL,
    status TEXT DEFAULT 'new' CHECK (status IN ('new', 'contacted', 'in_progress', 'completed', 'archived')),
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc', NOW()) NOT NULL
);

-- ==============================================================================
-- 4. TABLE: SERVICES (Dynamic capabilities and offerings)
-- ==============================================================================
CREATE TABLE IF NOT EXISTS public.services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    badge TEXT,
    description TEXT NOT NULL,
    features TEXT[] DEFAULT '{}',
    icon TEXT,
    category TEXT,
    order_index INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc', NOW()) NOT NULL
);

-- ==============================================================================
-- 5. AUTOMATIC UPDATED_AT TRIGGER FUNCTION
-- ==============================================================================
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = TIMEZONE('utc', NOW());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS set_projects_updated_at ON public.projects;
CREATE TRIGGER set_projects_updated_at
BEFORE UPDATE ON public.projects
FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 6. ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================
-- Enable RLS
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contact_inquiries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;

-- 6.1 PROJECTS POLICIES
-- Allow public visitors (anon) to read all projects
DROP POLICY IF EXISTS "Public can view projects" ON public.projects;
CREATE POLICY "Public can view projects"
ON public.projects FOR SELECT
TO anon, authenticated
USING (true);

-- Allow authenticated users (admin) full management of projects
DROP POLICY IF EXISTS "Authenticated users manage projects" ON public.projects;
CREATE POLICY "Authenticated users manage projects"
ON public.projects FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

-- 6.2 CONTACT INQUIRIES POLICIES
-- Allow public visitors (anon) to submit project briefs
DROP POLICY IF EXISTS "Public can insert inquiries" ON public.contact_inquiries;
CREATE POLICY "Public can insert inquiries"
ON public.contact_inquiries FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- Only authenticated users (you) can read or modify client inquiries
DROP POLICY IF EXISTS "Authenticated users view inquiries" ON public.contact_inquiries;
CREATE POLICY "Authenticated users view inquiries"
ON public.contact_inquiries FOR SELECT
TO authenticated
USING (true);

DROP POLICY IF EXISTS "Authenticated users update inquiries" ON public.contact_inquiries;
CREATE POLICY "Authenticated users update inquiries"
ON public.contact_inquiries FOR UPDATE
TO authenticated
USING (true)
WITH CHECK (true);

-- 6.3 SERVICES POLICIES
-- Allow public visitors to read services
DROP POLICY IF EXISTS "Public can view services" ON public.services;
CREATE POLICY "Public can view services"
ON public.services FOR SELECT
TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Authenticated users manage services" ON public.services;
CREATE POLICY "Authenticated users manage services"
ON public.services FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

-- ==============================================================================
-- 7. PERFORMANCE INDEXES
-- ==============================================================================
CREATE INDEX IF NOT EXISTS idx_projects_category ON public.projects(category);
CREATE INDEX IF NOT EXISTS idx_projects_featured ON public.projects(featured);
CREATE INDEX IF NOT EXISTS idx_projects_order ON public.projects(order_index);
CREATE INDEX IF NOT EXISTS idx_inquiries_created_at ON public.contact_inquiries(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_inquiries_status ON public.contact_inquiries(status);

-- ==============================================================================
-- 8. REALTIME REPLICATION (For instant dashboard sync)
-- ==============================================================================
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables 
        WHERE pubname = 'supabase_realtime' AND tablename = 'contact_inquiries'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.contact_inquiries;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables 
        WHERE pubname = 'supabase_realtime' AND tablename = 'projects'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.projects;
    END IF;
END $$;

-- ==============================================================================
-- 9. INITIAL SEED DATA (OPTIONAL: Ready to customize)
-- ==============================================================================
INSERT INTO public.services (title, badge, description, features, icon, category, order_index)
VALUES 
(
    'UGC Ads',
    'Performance Marketing',
    'Viral TikTok, Instagram Reels, and YouTube Shorts formatted to convert cold traffic into loyal brand advocates.',
    ARRAY['High-converting 3-second visual hooks', 'Hyper-realistic AI lip-sync & voices', 'Cinematic AI B-roll generation'],
    'smartphone',
    'video',
    1
),
(
    'AI Comedy Videos',
    'Viral Entertainment',
    'Standout comedic storytelling and meme formats designed for explosive organic reach and audience engagement.',
    ARRAY['Viral recurring character sketches', 'Topical satire & trend jacking scripts', 'Expressive character animations'],
    'sentiment_very_satisfied',
    'video',
    2
),
(
    'Family & Domestic Videos',
    'Heartfelt Narrative',
    'Emotional, warm visual narratives celebrating real human bonds, life milestones, and generational legacies.',
    ARRAY['Warm emotional narrative pacing', 'Life milestone & keepsake reels', 'Nostalgic color grading & acoustic mix'],
    'family_restroom',
    'video',
    3
),
(
    'AI Image Generation',
    'Synthetic Artistry',
    'Photorealistic product staging, editorial fashion lookbooks, and high-impact key visuals without studio overhead.',
    ARRAY['Commercial brand lookbooks & ads', 'Hyper-realistic product mockups', 'Midjourney v6 & FLUX master prompts'],
    'palette',
    'art',
    4
),
(
    'Website Design & Dev',
    'Full-Stack Engineering',
    'High-converting responsive landing pages and web apps built for instant load speeds and premium brand presence.',
    ARRAY['Next.js, Tailwind CSS & TypeScript', 'Smooth animations & micro-interactions', 'SEO, Core Web Vitals 95+ performance'],
    'laptop_mac',
    'web',
    5
),
(
    'CRM Development',
    'Business Ops Automation',
    'Tailored workflow dashboards and customer portals to eliminate manual busywork and track leads in real time.',
    ARRAY['Custom client dashboards & pipelines', 'Airtable, HubSpot & Supabase syncing', 'Automated lead scoring & alerts'],
    'schema',
    'web',
    6
)
ON CONFLICT DO NOTHING;

-- 9.2 INITIAL SEED DATA: PROJECTS
INSERT INTO public.projects (title, slug, category, description, tags, featured, order_index)
VALUES 
(
    'Aura Glow - Viral UGC Campaign',
    'aura-glow-ugc',
    'video',
    'High-converting multi-hook TikTok & Reels ad campaign created with synthetic AI creators and hyper-realistic b-roll. Generated 4.2M organic impressions and a 3.4x ROAS increase.',
    ARRAY['Runway Gen-3', 'ElevenLabs', 'CapCut Pro', 'UGC Ads', 'Performance Marketing'],
    true,
    1
),
(
    'CyberPulse 2099 - AI Sci-Fi Short',
    'cyberpulse-2099',
    'video',
    'Cinematic narrative teaser short film exploring cybernetic mega-cities rendered at 4K using Gen-3 Alpha, custom LoRA styles, and spatial audio mastering.',
    ARRAY['Gen-3 Alpha', 'Midjourney v6', 'Suno AI', 'Cinematic AI', 'Storyboarding'],
    true,
    2
),
(
    'Apex Velocity - SaaS Platform',
    'apex-velocity',
    'web',
    'High-performance enterprise landing page & customer analytics dashboard. Achieved sub-second load times, flawless accessibility compliance, and integrated authentication.',
    ARRAY['Next.js', 'React 19', 'Tailwind CSS', 'TypeScript', 'SEO Optimization'],
    true,
    3
),
(
    'FlowSync - CRM & Lead Portal',
    'flowsync-crm',
    'web',
    'Custom client management portal and automated sales CRM connecting web leads to instant WhatsApp notifications and team pipeline tracking.',
    ARRAY['Supabase', 'PostgreSQL', 'Webhooks', 'Automations', 'TypeScript'],
    true,
    4
),
(
    'Vogue Synthetica - AI Lookbook',
    'vogue-synthetica',
    'art',
    'High-fashion synthetic editorial series featuring futuristic haute couture, studio lighting setups, and magazine-grade consistency without physical photo shoots.',
    ARRAY['Midjourney v6', 'FLUX.1 Pro', 'Editorial Staging', 'Color Grading', 'Promptcraft'],
    true,
    5
),
(
    'Aetheria - Biophilic Architecture',
    'aetheria-architecture',
    'art',
    'Ultra-detailed generative architectural visualizations combining botanical integration, natural sunlight simulation, and high-end materials for real estate developer proposals.',
    ARRAY['FLUX.1 Pro', 'Photorealism', 'Architectural Staging', 'Commercial Staging'],
    true,
    6
)
ON CONFLICT (slug) DO NOTHING;

-- Confirmation Message
SELECT 'Supabase database schema and initial data created successfully for Alex Rivera Portfolio!' AS status;
