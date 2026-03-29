import 'package:flutter/material.dart';
import 'supabase_service.dart';

class SupabaseDebugPage extends StatefulWidget {
  const SupabaseDebugPage({super.key});

  @override
  State<SupabaseDebugPage> createState() => _SupabaseDebugPageState();
}

class _SupabaseDebugPageState extends State<SupabaseDebugPage> {
  final SupabaseService _dbService = SupabaseService();
  bool _isLoading = false;
  String _debugInfo = '';

  Future<void> _debugConnection() async {
    setState(() {
      _isLoading = true;
      _debugInfo = '🔍 Debugging Supabase connection...\n\n';
    });

    try {
      // Test 1: Basic connectivity
      _debugInfo += '📍 URL: https://egpwxysvtxonugjzsrlv.supabase.co\n';
      _debugInfo += '🔑 Anon Key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...\n\n';
      
      setState(() => _debugInfo = _debugInfo);

      // Test 2: Simple API call
      _debugInfo += '🌐 Testing API call...\n';
      setState(() => _debugInfo = _debugInfo);

      final response = await _dbService.client.get(
        Uri.parse('https://egpwxysvtxonugjzsrlv.supabase.co/rest/v1/'),
        headers: {
          'apikey': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k',
          'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k',
        },
      ).timeout(const Duration(seconds: 10));

      _debugInfo += '📊 API Response Status: ${response.statusCode}\n';
      _debugInfo += '📄 Response Body: ${response.body}\n\n';
      setState(() => _debugInfo = _debugInfo);

      // Test 3: Users table access
      _debugInfo += '👥 Testing users table access...\n';
      setState(() => _debugInfo = _debugInfo);

      final usersResponse = await _dbService.client.get(
        Uri.parse('https://egpwxysvtxonugjzsrlv.supabase.co/rest/v1/users?select=user_id&limit=5'),
        headers: {
          'apikey': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k',
          'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k',
        },
      ).timeout(const Duration(seconds: 10));

      _debugInfo += '📊 Users Table Status: ${usersResponse.statusCode}\n';
      _debugInfo += '📄 Users Response: ${usersResponse.body}\n\n';
      setState(() => _debugInfo = _debugInfo);

      if (usersResponse.statusCode == 200) {
        _debugInfo += '✅ SUCCESS: Users table accessible!\n';
        _debugInfo += '🎉 Login should work with your Supabase data!\n';
      } else {
        _debugInfo += '❌ ERROR: Cannot access users table\n';
        _debugInfo += '🔧 Check table permissions in Supabase\n';
      }

      setState(() {
        _debugInfo = _debugInfo;
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _debugInfo += '❌ EXCEPTION: $e\n';
        _debugInfo += '🔧 Check network connection and credentials\n';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Debug'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _debugConnection,
              icon: _isLoading 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.bug_report),
              label: Text(_isLoading ? 'Debugging...' : 'Start Debug'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugInfo,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
