# Quick Fix Guide - Admin Dashboard Issues

## 🚨 Problem: Admin Dashboard Not Working

### Error Message:
```
Supabase: Error fetching complaints - Exception: Failed to fetch complaints: 404
Could not find the table 'public.complaints'
```

### Root Cause:
The `complaints` table doesn't exist in your Supabase database.

---

## 🔧 IMMEDIATE FIX (2 minutes)

### Step 1: Go to Supabase Dashboard
1. Open https://supabase.com
2. Go to your project
3. Click on **SQL Editor**

### Step 2: Run the Table Creation Script
1. Copy the entire content of `CREATE_COMPLAINTS_TABLE.sql`
2. Paste it in the SQL Editor
3. Click **"Run"**

### Step 3: Verify the Fix
After running the script, you should see:
- ✅ "Query executed successfully"
- ✅ A test complaint row in the results

---

## 🔄 Test the Admin Dashboard

### Step 1: Restart the App
1. Stop the current Flutter app
2. Run: `flutter run -d windows`

### Step 2: Check Admin Dashboard
1. Login as Administrator
2. Go to Admin Dashboard
3. **Recent Complaints** should now show the test complaint
4. **Refresh button** should work

### Step 3: Test Full Workflow
1. Submit a new complaint from user dashboard
2. Check admin dashboard - should appear immediately
3. Click refresh button - should reload complaints
4. Mark complaint as resolved - should update status

---

## 🎯 Expected Results

After the fix:
- ✅ **Recent Complaints section** shows complaints
- ✅ **Refresh button** works and reloads data
- ✅ **New complaints** appear immediately
- ✅ **Status updates** work properly
- ✅ **Cross-IP submissions** visible

---

## 🔍 If Issues Persist

### Check 1: Table Creation
Run this query to verify table exists:
```sql
SELECT * FROM public.complaints LIMIT 5;
```

### Check 2: RLS Policies
Run this to check policies:
```sql
SELECT * FROM pg_policies WHERE tablename = 'complaints';
```

### Check 3: App Logs
Look for these messages:
- "Supabase: Connection successful"
- "Supabase: Retrieved X complaints from database"
- "Admin Dashboard: Loaded X complaints from database"

---

## 📞 Support

If still not working:
1. **Verify table creation** in Supabase
2. **Check network connection** to Supabase
3. **Review app console** for error messages
4. **Restart the app** after database changes

---

**Status**: 🔧 **Ready to Fix** - Run the SQL script immediately
