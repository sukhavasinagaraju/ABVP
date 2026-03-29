# Supabase Database Integration Setup Guide

## What is Supabase?
Supabase is an open-source Firebase alternative that provides:
- PostgreSQL database
- Real-time APIs
- Authentication
- Storage
- Edge functions

## Setup Steps

### 1. Create Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Sign up/login to your account
3. Click "New Project"
4. Select your organization
5. Enter project name (e.g., "abvp-login-app")
6. Set database password
7. Choose a region closest to you
8. Click "Create new project"

### 2. Get Your Supabase Credentials
Once your project is created:
1. Go to Project Settings → API
2. Copy your **Project URL** (looks like: https://your-project-id.supabase.co)
3. Copy your **anon/public key** (starts with eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...)

### 3. Create the Users Table
In Supabase SQL Editor, run this query:

```sql
CREATE TABLE public.users (
    user_id character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    email character varying(150) NOT NULL,
    phone_no character varying(15) NULL,
    city character varying(100) NULL,
    blood_group character varying(5) NULL,
    CONSTRAINT users_pkey PRIMARY KEY (user_id),
    CONSTRAINT users_email_key UNIQUE (email)
) TABLESPACE pg_default;

-- Add some sample data
INSERT INTO public.users (user_id, name, password, email, phone_no, city, blood_group) VALUES
('ABVPVIJ', 'Venkata Gopi Yaganti', '12345', 'abvp@example.com', '+91 98765 43210', 'India', 'O+'),
('26ABVP01', 'New User', 'ABVP123', '26abvp01@example.com', '+91 98765 43215', 'Hyderabad', 'B+'),
('USER001', 'Rahul Kumar', 'user001', 'rahul@example.com', '+91 98765 43211', 'Delhi', 'A+'),
('USER002', 'Priya Sharma', 'user002', 'priya@example.com', '+91 98765 43212', 'Mumbai', 'B+'),
('USER003', 'Amit Patel', 'user003', 'amit@example.com', '+91 98765 43213', 'Bangalore', 'AB+'),
('USER004', 'Sneha Reddy', 'user004', 'sneha@example.com', '+91 98765 43214', 'Chennai', 'O-');
```

### 4. Update Supabase Service Configuration
In `lib/supabase_service.dart`, update these lines:

```dart
static const String _supabaseUrl = 'https://your-project-id.supabase.co'; // Your Supabase URL
static const String _supabaseKey = 'your-supabase-anon-key'; // Your anon key
```

### 5. Enable API Access
1. Go to Authentication → Settings
2. Enable "Allow anonymous users"
3. Go to Database → API
4. Make sure your `users` table is exposed in the API settings

### 6. Update App to Use Supabase
Replace the PostgreSQL service with Supabase service in your app:

In `lib/main.dart`:
```dart
import 'supabase_service.dart';

// Replace PostgreSQLService with SupabaseService
final SupabaseService _dbService = SupabaseService();
```

In `lib/users_page.dart`:
```dart
import 'supabase_service.dart';

// Replace PostgreSQLService with SupabaseService
final SupabaseService _dbService = SupabaseService();
```

### 7. Run Flutter Pub Get
```bash
flutter pub get
```

### 8. Test the Integration
1. Run your Flutter app
2. Try logging in with these credentials:
   - User ID: `ABVPVIJ`, Password: `12345`
   - User ID: `26ABVP01`, Password: `ABVP123`
   - User ID: `USER001`, Password: `user001`

## API Endpoints Used

### Fetch All Users
```
GET https://your-project-id.supabase.co/rest/v1/users?select=user_id,name,password,email,phone_no,city,blood_group
```

### Validate User
```
GET https://your-project-id.supabase.co/rest/v1/users?user_id=eq.USER_ID&password=eq.PASSWORD&select=user_id,name,password,email,phone_no,city,blood_group
```

### Check User Exists
```
GET https://your-project-id.supabase.co/rest/v1/users?user_id=eq.USER_ID&select=user_id
```

## Security Notes

1. **Never expose your service role key** - only use the anon key in the app
2. **Consider Row Level Security (RLS)** for production apps
3. **Password hashing** - Consider hashing passwords in the database
4. **HTTPS only** - Supabase automatically uses HTTPS

## Troubleshooting

### Common Issues:
1. **CORS errors** - Make sure your domain is allowed in Supabase settings
2. **API key errors** - Double-check your anon key is correct
3. **Table not found** - Make sure the table exists and is exposed in API settings
4. **Permission denied** - Check RLS policies and API permissions

### Debug Tips:
1. Check browser console for network errors
2. Use Supabase logs to see API requests
3. Test API endpoints directly with curl or Postman

## Production Considerations

1. **Environment variables** - Store Supabase URL and key in environment variables
2. **Error handling** - Implement proper error handling for network issues
3. **Caching** - Implement local caching for offline functionality
4. **Authentication** - Consider using Supabase Auth instead of custom authentication

The app will now connect directly to your Supabase PostgreSQL database and import data in real-time!
