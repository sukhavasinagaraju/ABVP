-- FIX RLS POLICIES - Run this if complaints aren't showing in admin dashboard

-- Step 1: Drop all existing policies
DROP POLICY IF EXISTS "Users can view own complaints" ON public.complaints;
DROP POLICY IF EXISTS "Users can insert own complaints" ON public.complaints;
DROP POLICY IF EXISTS "Admins can update all complaints" ON public.complaints;
DROP POLICY IF EXISTS "Authenticated users can read all complaints" ON public.complaints;
DROP POLICY IF EXISTS "Allow authenticated users to insert complaints" ON public.complaints;
DROP POLICY IF EXISTS "Allow authenticated users to read all complaints" ON public.complaints;
DROP POLICY IF EXISTS "Allow authenticated users to update complaints" ON public.complaints;

-- Step 2: Disable RLS completely (quickest fix)
ALTER TABLE public.complaints DISABLE ROW LEVEL SECURITY;

-- Step 3: Grant permissions to everyone
GRANT ALL ON public.complaints TO authenticated;
GRANT ALL ON public.complaints TO anon;
GRANT ALL ON public.complaints TO postgres;

-- Step 4: Test with a new complaint
INSERT INTO public.complaints (user_id, user_name, subject, details, status)
VALUES 
    ('test_user', 'Test User', 'RLS Fix Test', 'Testing if RLS fix works', 'pending');

-- Step 5: Verify all complaints are visible
SELECT * FROM public.complaints ORDER BY created_at DESC;

-- Step 6: Check current policies (should be none)
SELECT * FROM pg_policies WHERE tablename = 'complaints';
