import 'package:flutter/material.dart';
import 'supabase_service.dart';

class SupabaseTestPage extends StatefulWidget {
  const SupabaseTestPage({super.key});

  @override
  State<SupabaseTestPage> createState() => _SupabaseTestPageState();
}

class _SupabaseTestPageState extends State<SupabaseTestPage> {
  final SupabaseService _dbService = SupabaseService();
  bool _isTesting = false;
  String _testResult = '';
  List<Map<String, String>> _users = [];

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _testResult = 'Testing Supabase connection...';
    });

    try {
      // Test basic connection
      final connected = await _dbService.testConnection();
      
      if (connected) {
        setState(() {
          _testResult = '✅ Connection successful! Fetching users...';
        });

        // Fetch users
        final users = await _dbService.fetchAllUsers();
        setState(() {
          _users = users;
          _testResult = '✅ SUCCESS: Connected and fetched ${users.length} users';
          _isTesting = false;
        });

        print('Supabase test completed successfully!');
        print('Found ${users.length} users:');
        for (var user in users) {
          print('  - ${user['id']}: ${user['name']} (Password: ${user['password']})');
        }

      } else {
        setState(() {
          _testResult = '❌ FAILED: Could not connect to Supabase';
          _isTesting = false;
        });
      }
    } catch (e) {
      setState(() {
        _testResult = '❌ ERROR: $e';
        _isTesting = false;
      });
      print('Supabase test failed: $e');
    }
  }

  Future<void> _testLogin(String userId, String password) async {
    print('Testing login: $userId / $password');
    final user = await _dbService.validateUser(userId, password);
    
    if (user != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ SUCCESS: ${user['name']} logged in'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ FAILED: Invalid credentials'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showConfigurationHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supabase Configuration Required'),
        content: const Text(
          'To fix the login issue:\n\n'
          '1. Open lib/supabase_service.dart\n'
          '2. Update these lines:\n'
          '   static const String _supabaseUrl = \'https://your-project-id.supabase.co\';\n'
          '   static const String _supabaseKey = \'your-supabase-anon-key\';\n\n'
          '3. Get your credentials from Supabase Dashboard → Settings → API\n'
          '4. Make sure your users table exists in Supabase\n'
          '5. Run flutter pub get',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _showConfigurationHelp,
            icon: const Icon(Icons.help),
            tooltip: 'Configuration Help',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Test Result
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _testResult.contains('✅') ? Colors.green.shade100 : 
                       _testResult.contains('❌') ? Colors.red.shade100 : 
                       Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _testResult.contains('✅') ? Colors.green : 
                         _testResult.contains('❌') ? Colors.red : 
                         Colors.orange,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Test Result:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(_testResult),
                  if (_isTesting) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Test Button
            ElevatedButton.icon(
              onPressed: _isTesting ? null : _testConnection,
              icon: _isTesting 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_download),
              label: Text(_isTesting ? 'Testing...' : 'Test Supabase Connection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 24),

            // Users List
            if (_users.isNotEmpty) ...[
              const Text(
                'Users Found:',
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
                        title: Text('${user['id']} - ${user['name']}'),
                        subtitle: Text('Password: ${user['password']}\nEmail: ${user['email']}'),
                        trailing: ElevatedButton(
                          onPressed: () => _testLogin(user['id']!, user['password']!),
                          child: const Text('Test'),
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

            // Configuration Help
            if (_testResult.contains('❌')) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '🔧 Configuration Needed',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    const Text('Click the help icon (❓) in the app bar for configuration instructions.'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _showConfigurationHelp,
                      child: const Text('Show Help'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
