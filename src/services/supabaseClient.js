import { createClient } from '@supabase/supabase-js';

const fallbackSupabaseUrl = 'https://seepsbwezlsqcptvarzo.supabase.co';
const fallbackSupabaseAnonKey =
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNlZXBzYndlemxzcWNwdHZhcnpvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxMDA2MjcsImV4cCI6MjA3ODY3NjYyN30.-H-LuLfY0Rf94DFYEcsNNQu-UjYNGJePxduhzCx4was';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || fallbackSupabaseUrl;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || fallbackSupabaseAnonKey;

if (!supabaseUrl || !supabaseAnonKey) {
  console.warn(
    'Supabase 环境变量 (VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY) 尚未配置，页面数据将无法加载。'
  );
}

export const supabase = supabaseUrl && supabaseAnonKey
  ? createClient(supabaseUrl, supabaseAnonKey, { 
      auth: { 
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true
      } 
    })
  : null;




