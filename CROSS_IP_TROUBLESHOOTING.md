# Cross-IP Complaint Visibility Troubleshooting Guide

## 🚨 Problem: Complaints from other IP addresses not showing in Admin Dashboard

### 🎯 Root Cause
The issue is likely caused by **Row Level Security (RLS) policies** that are too restrictive, preventing the admin dashboard from seeing complaints submitted from different IP addresses.

---

## 🔧 Solution 1: Fix RLS Policies (Recommended)

### Step 1: Run the Fixed Database Schema
```sql
-- Run this in Supabase SQL Editor
-- File: fixed_database_schema.sql
```

### Step 2: Verify the Changes
After running the SQL script, test with this query:
```sql
SELECT * FROM complaints ORDER BY created_at DESC;
```

This should return ALL complaints regardless of who submitted them.

---

## 🔍 Solution 2: Debug the Issue

### Step 1: Use the Debug Page
1. Navigate to the **Complaint Debug Page** (if available)
2. Click **"Test Database Connection"**
3. Check if all complaints are visible

### Step 2: Check RLS Policies
Run this query in Supabase SQL Editor:
```sql
SELECT * FROM pg_policies WHERE tablename = 'complaints';
```

### Step 3: Test Direct API Access
```sql
-- Test if admin can see all complaints
SELECT * FROM complaints;

-- Test if specific user can see complaints
SELECT * FROM complaints WHERE user_id = 'specific_user_id';
```

---

## 🛠️ Solution 3: Disable RLS (Quick Fix)

If RLS is causing issues, you can disable it temporarily:

```sql
-- Disable RLS for complaints table
ALTER TABLE complaints DISABLE ROW LEVEL SECURITY;
```

⚠️ **Warning**: This removes all security restrictions. Use only for testing.

---

## 🔧 Solution 4: Fix Authentication Issues

### Check API Key Configuration
Ensure the Supabase service is using the correct keys:

```dart
// In supabase_service.dart
static const String _supabaseUrl = 'https://egpwxysvtxonugjzsrlv.supabase.co';
static const String _supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
```

### Test Connection
Use the debug page to test:
- ✅ Basic connection
- ✅ API response
- ✅ Data retrieval

---

## 📱 Solution 5: Network Troubleshooting

### Check Network Connectivity
1. **Different Networks**: Test from different WiFi/networks
2. **VPN**: Try with/without VPN
3. **Firewall**: Check if firewall blocks Supabase
4. **DNS**: Verify DNS resolution

### Test URLs
- **Supabase URL**: https://egpwxysvtxonugjzsrlv.supabase.co
- **API Endpoint**: https://egpwxysvtxonugjzsrlv.supabase.co/rest/v1/complaints

---

## 🔍 Debug Steps

### Step 1: Verify Database Connection
```bash
# Test basic connectivity
curl -H "apikey: YOUR_ANON_KEY" \
     -H "Authorization: Bearer YOUR_ANON_KEY" \
     https://egpwxysvtxonugjzsrlv.supabase.co/rest/v1/complaints
```

### Step 2: Check App Logs
Look for these messages in the app:
- "Supabase: Connection successful"
- "Supabase: Retrieved X complaints from database"
- "Admin Dashboard: Loaded X complaints from database"

### Step 3: Test with Debug Page
1. Open the complaint debug page
2. Click "Test Database Connection"
3. Review the output for errors
4. Click "Add Test Complaint" to test insertion

---

## 🚀 Solution 6: Complete Fix Workflow

### Option A: Apply Fixed Schema (Recommended)
1. **Run** `fixed_database_schema.sql` in Supabase SQL Editor
2. **Test** with debug page
3. **Verify** all complaints visible
4. **Deploy** to production

### Option B: Manual RLS Fix
```sql
-- Drop restrictive policies
DROP POLICY IF EXISTS "Users can view own complaints" ON complaints;

-- Add permissive policy
CREATE POLICY "Allow all authenticated users to read complaints" ON complaints
    FOR SELECT USING (auth.role() = 'authenticated');
```

### Option C: Disable RLS (Testing Only)
```sql
ALTER TABLE complaints DISABLE ROW LEVEL SECURITY;
```

---

## 📊 Expected Results

After fixing, you should see:
- ✅ **All complaints** visible in admin dashboard
- ✅ **Cross-IP submissions** working
- ✅ **Real-time updates** across devices
- ✅ **No authentication errors**

---

## 🆘 Common Issues & Solutions

### Issue: "No complaints found"
**Solution**: Check RLS policies, run fixed schema

### Issue: "Permission denied"
**Solution**: Update RLS policies or disable RLS

### Issue: "Connection timeout"
**Solution**: Check network, verify Supabase URL

### Issue: "CORS errors"
**Solution**: Add CORS headers in Supabase settings

---

## 🧪 Testing Checklist

- [ ] Run fixed database schema
- [ ] Test with debug page
- [ ] Submit complaint from different IP
- [ ] Verify admin dashboard shows all complaints
- [ ] Test status updates work
- [ ] Test image attachments work

---

## 📞 Support

If issues persist:
1. **Check console logs** for error messages
2. **Run debug page** for detailed testing
3. **Verify RLS policies** in Supabase
4. **Test network connectivity** to Supabase

---

**Status**: 🔧 **Ready to Fix** - Apply the database schema changes
