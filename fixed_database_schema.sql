-- Fixed Complaints Table Schema for Supabase
-- Run this SQL in your Supabase SQL Editor to fix cross-IP visibility

-- Drop existing policies first
DROP POLICY IF EXISTS "Users can view own complaints" ON complaints;
DROP POLICY IF EXISTS "Users can insert own complaints" ON complaints;
DROP POLICY IF EXISTS "Admins can update all complaints" ON complaints;
DROP POLICY IF EXISTS "Authenticated users can read all complaints" ON complaints;

-- Create new, more permissive policies for cross-IP access
-- Allow any authenticated user to insert complaints (for users submitting from any IP)
CREATE POLICY "Allow authenticated users to insert complaints" ON complaints
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Allow any authenticated user to read all complaints (for admin dashboard)
CREATE POLICY "Allow authenticated users to read all complaints" ON complaints
    FOR SELECT USING (auth.role() = 'authenticated');

-- Allow any authenticated user to update complaints (for admin status updates)
CREATE POLICY "Allow authenticated users to update complaints" ON complaints
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Alternative: Disable RLS for complaints table (if you want open access)
-- ALTER TABLE complaints DISABLE ROW LEVEL SECURITY;

-- Create or replace function to handle timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger for updated_at
DROP TRIGGER IF EXISTS update_complaints_updated_at ON complaints;
CREATE TRIGGER update_complaints_updated_at 
    BEFORE UPDATE ON complaints 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Ensure proper permissions
GRANT ALL ON complaints TO authenticated;
GRANT SELECT ON complaints TO anon;

-- Test query to verify all complaints are visible
-- This should return all complaints regardless of who submitted them
-- SELECT * FROM complaints ORDER BY created_at DESC;
