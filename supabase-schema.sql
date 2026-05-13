-- SQL Schema for ToLet4Zila
-- Run this in your Supabase SQL Editor

-- 1. Profiles Table (Extends Auth.Users)
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  full_name TEXT NOT NULL,
  phone TEXT UNIQUE NOT NULL,
  district TEXT NOT NULL,
  user_type TEXT CHECK (user_type IN ('tenant', 'owner', 'admin')) DEFAULT 'tenant',
  status TEXT CHECK (status IN ('active', 'blocked')) DEFAULT 'active',
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Owner Posts Table
CREATE TABLE public.owner_posts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  owner_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  house_type TEXT NOT NULL,
  rent_amount NUMERIC NOT NULL,
  advance_amount NUMERIC,
  available_from DATE NOT NULL,
  floor_number INTEGER,
  flat_size_sqft NUMERIC,
  district TEXT NOT NULL,
  upazila TEXT NOT NULL,
  area_name TEXT NOT NULL,
  full_address TEXT NOT NULL,
  bedrooms INTEGER DEFAULT 0,
  bathrooms INTEGER DEFAULT 0,
  balconies INTEGER DEFAULT 0,
  has_drawing_room BOOLEAN DEFAULT FALSE,
  has_dining_room BOOLEAN DEFAULT FALSE,
  has_kitchen BOOLEAN DEFAULT FALSE,
  -- Utilities (JSONB for flexibility)
  utilities JSONB DEFAULT '{}'::jsonb,
  additional_facilities TEXT,
  description TEXT,
  rules_conditions TEXT,
  is_rented BOOLEAN DEFAULT FALSE,
  is_featured BOOLEAN DEFAULT FALSE,
  status TEXT CHECK (status IN ('pending', 'approved', 'rejected')) DEFAULT 'approved',
  images TEXT[] DEFAULT '{}',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Tenant Posts Table
CREATE TABLE public.tenant_posts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  tenant_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  preferred_district TEXT NOT NULL,
  preferred_upazila TEXT NOT NULL,
  budget NUMERIC NOT NULL,
  house_type TEXT NOT NULL,
  description TEXT,
  phone TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Favorites Table
CREATE TABLE public.favorites (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  post_id UUID REFERENCES public.owner_posts(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, post_id)
);

-- 5. Notifications
CREATE TABLE public.notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS (Row Level Security) - Simplified for starting
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.owner_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Public profiles are viewable by everyone." ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Users can insert their own profile." ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update own profile." ON public.profiles FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Posts are viewable by everyone." ON public.owner_posts FOR SELECT USING (true);
CREATE POLICY "Owners can insert posts." ON public.owner_posts FOR INSERT WITH CHECK (auth.uid() = owner_id);
CREATE POLICY "Owners can update own posts." ON public.owner_posts FOR UPDATE USING (auth.uid() = owner_id);
CREATE POLICY "Owners can delete own posts." ON public.owner_posts FOR DELETE USING (auth.uid() = owner_id);

CREATE POLICY "Tenant posts are viewable by everyone." ON public.tenant_posts FOR SELECT USING (true);
CREATE POLICY "Tenants can insert posts." ON public.tenant_posts FOR INSERT WITH CHECK (auth.uid() = tenant_id);
CREATE POLICY "Tenants can delete own posts." ON public.tenant_posts FOR DELETE USING (auth.uid() = tenant_id);
CREATE POLICY "Tenants can update own posts." ON public.tenant_posts FOR UPDATE USING (auth.uid() = tenant_id);

-- Admin Policies (Ability to manage everything)
CREATE POLICY "Admins can update all profiles" ON public.profiles FOR UPDATE USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND user_type = 'admin')
);

CREATE POLICY "Admins can manage all owner posts" ON public.owner_posts FOR ALL USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND user_type = 'admin')
);

CREATE POLICY "Admins can manage all tenant posts" ON public.tenant_posts FOR ALL USING (
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND user_type = 'admin')
);

-- 6. Trigger to create profile on sign up automatically
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, phone, district, user_type)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
    COALESCE(NEW.raw_user_meta_data->>'phone', ''),
    COALESCE(NEW.raw_user_meta_data->>'district', ''),
    COALESCE(NEW.raw_user_meta_data->>'user_type', 'tenant')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

CREATE POLICY "Users can view own favorites." ON public.favorites FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can add favorites." ON public.favorites FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can remove favorites." ON public.favorites FOR DELETE USING (auth.uid() = user_id);
