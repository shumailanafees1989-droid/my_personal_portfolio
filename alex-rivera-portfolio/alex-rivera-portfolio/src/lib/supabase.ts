import { createClient } from '@supabase/supabase-js';

// Environment variables
const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || '';
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || '';

export const isSupabaseConfigured = Boolean(
  supabaseUrl &&
  supabaseAnonKey &&
  !supabaseUrl.includes('your-project-id') &&
  !supabaseAnonKey.includes('your-anon-key')
);

// Supabase Client instance (used for queries with Row Level Security)
export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseAnonKey)
  : null;

// ============================================================================
// Types
// ============================================================================
export interface Project {
  id: string;
  title: string;
  slug?: string;
  category: 'video' | 'web' | 'art';
  description: string;
  client_name?: string;
  tags?: string[];
  image_url?: string;
  video_url?: string;
  featured?: boolean;
  order_index?: number;
  created_at: string;
}

export interface ContactInquiry {
  name: string;
  email: string;
  project_type: string;
  budget?: string;
  message: string;
}

// ============================================================================
// Helper API Functions
// ============================================================================

/**
 * Fetch all projects from Supabase ordered by display order
 */
export async function getProjects(category?: string): Promise<Project[]> {
  if (!supabase) {
    console.warn('Supabase is not configured. Please set credentials in .env');
    return [];
  }

  let query = supabase
    .from('projects')
    .select('*')
    .order('order_index', { ascending: true })
    .order('created_at', { ascending: false });

  if (category && category !== 'all') {
    query = query.eq('category', category);
  }

  const { data, error } = await query;
  if (error) {
    console.error('Error fetching projects from Supabase:', error);
    return [];
  }
  return data || [];
}

/**
 * Save contact form inquiry to Supabase contact_inquiries table
 */
export async function submitContactInquiry(inquiry: ContactInquiry) {
  if (!supabase) {
    console.warn('Supabase is not configured. Using fallback delivery.');
    return { success: false, message: 'Supabase credentials not configured' };
  }

  const { data, error } = await supabase
    .from('contact_inquiries')
    .insert([
      {
        name: inquiry.name,
        email: inquiry.email,
        project_type: inquiry.project_type,
        budget: inquiry.budget,
        message: inquiry.message,
        status: 'new'
      }
    ])
    .select();

  if (error) {
    console.error('Error saving inquiry to Supabase:', error);
    return { success: false, error: error.message };
  }

  return { success: true, data };
}
