import 'package:flutter/material.dart';
import 'supabase_service.dart';

class QuickSupabaseTest extends StatefulWidget {
  const QuickSupabaseTest({super.key});

  @override
  State<QuickSupabaseTest> createState() => _QuickSupabaseTestState();
}

class _QuickSupabaseTestState extends State<QuickSupabaseTest> {
  final SupabaseService _dbService = SupabaseService();
  bool _isLoading = false;
  String _result = '';
  List<Map<String, String>> _users = [];

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing connection to your Supabase database...';
    });

    try {
      print('🔍 Testing Supabase connection...');
      
      // Test connection
      final connected = await _dbService.testConnection();
      if (!connected) {
        setState(() {
          _result = '❌ FAILED: Could not connect to Supabase';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _result = '✅ Connected! Fetching users from your table...';
      });

      // Fetch users from your Supabase table
      final users = await _dbService.fetchAllUsers();
      
      setState(() {
        _users = users;
        _result = '✅ SUCCESS: Found ${users.length} users in your Supabase table!';
        _isLoading = false;
      });

      print('✅ Successfully connected to Supabase!');
      print('📊 Found ${users.length} users:');
      for (var user in users) {
        print('  👤 ${user['id']} - ${user['name']} (${user['email']})');
      }

    } catch (e) {
      setState(() {
        _result = '❌ ERROR: $e';
        _isLoading = false;
      });
      print('❌ Supabase test failed: $e');
    }
  }

  Future<void> _testLogin(String userId, String password) async {
    print('🔐 Testing login: $userId / $password');
    final user = await _dbService.validateUser(userId, password);
    
    if (user != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ SUCCESS: ${user['name']} authenticated!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      print('✅ Login successful for ${user['name']}');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ FAILED: Invalid credentials'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
      print('❌ Login failed for $userId');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Connection Test'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Connection Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _result.contains('✅') ? Colors.green.shade50 : 
                       _result.contains('❌') ? Colors.red.shade50 : 
                       Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _result.contains('✅') ? Colors.green : 
                         _result.contains('❌') ? Colors.red : 
                         Colors.blue,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Connection Status:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(_result),
                  if (_isLoading) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Test Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testConnection,
              icon: _isTesting 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_download),
              label: Text(_isLoading ? 'Testing...' : 'Test Supabase Connection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              ),
            ),
            const SizedBox(height: 24),

            // Users Found
            if (_users.isNotEmpty) ...[
              const Text(
                'Users Found in Your Supabase Table:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Text(
                            user['id']!.substring(0, 2).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text('${user['id']} - ${user['name']}'),
                        subtitle: Text('Email: ${user['email']}\nPhone: ${user['phone_no']}\nCity: ${user['city']}\nBlood Group: ${user['blood_group']}'),
                        trailing: ElevatedButton(
                          onPressed: () => _testLogin(user['id']!, user['password']!),
                          child: const Text('Test Login'),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],

            // Quick Test Buttons
            if (_users.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Quick Login Tests:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () => _testLogin('ABVPVIJ', '12345'),
                    child: const Text('Test ABVPVIJ'),
                  ),
                  ElevatedButton(
                    onPressed: () => _testLogin('26ABVP01', 'ABVP123'),
                    child: const Text('Test 26ABVP01'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

bool _isTesting = false;
