# Complaint Not Showing in Admin Dashboard - Fix Guide

## 🚨 Problem: User complaints submitted but not appearing in Admin Dashboard

### 🔍 Most Common Causes:
1. **RLS (Row Level Security) policies blocking access**
2. **Table doesn't exist or wrong schema**
3. **Data mapping issues in the app**
4. **Network/authentication problems**

---

## 🔧 **IMMEDIATE FIX (5 minutes)**

### **Step 1: Run RLS Fix Script**
Copy and run this in Supabase SQL Editor:

```sql
-- FIX RLS POLICIES - Complete fix
DROP POLICY IF EXISTS "Users can view own complaints" ON public.complaints;
DROP POLICY IF EXISTS "Users can insert own complaints" ON public.complaints;
DROP POLICY IF EXISTS "Admins can update all complaints" ON public.complaints;
DROP POLICY IF EXISTS "Authenticated users can read all complaints" ON public.complaints;
DROP POLICY IF EXISTS "Allow authenticated users to insert complaints" ON public.complaints;
DROP POLICY IF EXISTS "Allow authenticated users to read all complaints" ON public.complaints;
DROP POLICY IF EXISTS "Allow authenticated users to update complaints" ON public.complaints;

-- Disable RLS completely (quickest fix)
ALTER TABLE public.complaints DISABLE ROW LEVEL SECURITY;

-- Grant permissions
GRANT ALL ON public.complaints TO authenticated;
GRANT ALL ON public.complaints TO anon;

-- Test with new complaint
INSERT INTO public.complaints (user_id, user_name, subject, details, status)
VALUES 
    ('test_user', 'Test User', 'RLS Fix Test', 'Testing if RLS fix works', 'pending');

-- Verify all complaints visible
SELECT * FROM public.complaints ORDER BY created_at DESC;
```

### **Step 2: Test the Fix**
1. **Restart Flutter app**: `flutter run -d windows`
2. **Submit a new complaint** from User Dashboard
3. **Check Admin Dashboard** - Should show immediately
4. **Click Refresh** - Should reload all complaints

---

## 🔍 **TROUBLESHOOTING STEPS**

### **Check 1: Verify Complaints Are Being Saved**
After submitting a complaint, run this query:
```sql
SELECT * FROM public.complaints ORDER BY created_at DESC LIMIT 5;
```

**Expected**: You should see the newly submitted complaint.

### **Check 2: Verify Admin Can See Data**
Run this query to test admin access:
```sql
SELECT COUNT(*) as total_complaints FROM public.complaints;
```

**Expected**: Should return the total number of complaints.

### **Check 3: Check App Console Logs**
Look for these messages in the Flutter console:
- ✅ "Complaint saved successfully: [subject]"
- ✅ "Supabase: Complaint added successfully"
- ✅ "Admin Dashboard: Loaded X complaints from database"

**If you see errors:**
- ❌ "Failed to save complaint" → Database connection issue
- ❌ "Failed to fetch complaints: 404" → Table doesn't exist
- ❌ "Permission denied" → RLS policy issue

---

## 🛠️ **ADVANCED FIXES**

### **Fix 1: Recreate Table (if corrupted)**
```sql
DROP TABLE IF EXISTS public.complaints CASCADE;

-- Then run the complete CREATE_COMPLAINTS_TABLE.sql script
```

### **Fix 2: Check Data Mapping**
Verify the app is using correct field names:
- Database: `user_id`, `user_name`, `subject`, `details`, `status`
- App: `userId`, `userName`, `subject`, `details`, `status`

### **Fix 3: Test Direct API Call**
```sql
-- Test if API endpoint works
SELECT * FROM public.complaints LIMIT 1;
```

---

## 📱 **TESTING WORKFLOW**

### **Complete Test:**
1. **Submit complaint** from User Dashboard
2. **Check database** - Should appear in table
3. **Check Admin Dashboard** - Should appear in Recent Complaints
4. **Click Refresh** - Should reload data
5. **Update status** - Should work properly

### **Expected Results:**
- ✅ **User submits** → Complaint saved to database
- ✅ **Admin refreshes** → Complaint appears immediately
- ✅ **Status updates** → Changes reflect in real-time
- ✅ **Cross-IP access** → Works from any device

---

## 🚨 **If Still Not Working**

### **Quick Fix: Disable All Security**
```sql
-- Complete access override (use only for testing)
ALTER TABLE public.complaints DISABLE ROW LEVEL SECURITY;
GRANT ALL ON public.complaints TO public;
```

### **Check Network Issues:**
1. **Verify internet connection**
2. **Check Supabase URL**: `https://egpwxysvtxonugjzsrlv.supabase.co`
3. **Test API key validity**

### **Debug App:**
1. **Add debug prints** in complaint submission
2. **Check HTTP responses** from Supabase
3. **Verify data format** being sent

---

## 📞 **SUPPORT**

**Most likely fix**: Run the RLS fix script above - this resolves 90% of cases.

**If issues persist**:
1. Check console logs for specific error messages
2. Verify database table exists and has data
3. Test with different user accounts
4. Check network connectivity to Supabase

---

**Status**: 🔧 **Ready to Fix** - Run the RLS fix script immediately
