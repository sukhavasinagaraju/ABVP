import 'package:flutter/material.dart';
import 'postgresql_service.dart';

class DatabaseTestPage extends StatefulWidget {
  const DatabaseTestPage({super.key});

  @override
  State<DatabaseTestPage> createState() => _DatabaseTestPageState();
}

class _DatabaseTestPageState extends State<DatabaseTestPage> {
  final PostgreSQLService _dbService = PostgreSQLService();
  List<Map<String, String>> _users = [];
  bool _isLoading = false;
  String _testResult = '';

  @override
  void initState() {
    super.initState();
    _testDatabaseConnection();
  }

  Future<void> _testDatabaseConnection() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Testing database connection...';
    });

    try {
      // Test connection
      final connected = await _dbService.connect();
      if (!connected) {
        setState(() {
          _testResult = 'FAILED: Could not connect to database';
          _isLoading = false;
        });
        return;
      }

      // Fetch users
      final users = await _dbService.fetchAllUsers();
      setState(() {
        _users = users;
        _testResult = 'SUCCESS: Connected and fetched ${users.length} users';
        _isLoading = false;
      });

      print('Database test completed. Found ${users.length} users:');
      for (var user in users) {
        print('  - ${user['id']}: ${user['name']} (${user['email']})');
      }

    } catch (e) {
      setState(() {
        _testResult = 'ERROR: $e';
        _isLoading = false;
      });
      print('Database test failed: $e');
    }
  }

  Future<void> _testUserValidation(String userId, String password) async {
    print('Testing validation for: $userId / $password');
    final user = await _dbService.validateUser(userId, password);
    
    if (user != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('SUCCESS: ${user['name']} validated'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('FAILED: Invalid credentials'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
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
                color: _testResult.contains('SUCCESS') ? Colors.green.shade100 : Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _testResult.contains('SUCCESS') ? Colors.green : Colors.red,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Database Test Result:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(_testResult),
                  if (_isLoading) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Users List
            if (_users.isNotEmpty) ...[
              const Text(
                'Users in Database:',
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
                        subtitle: Text('Email: ${user['email']}, Phone: ${user['phone_no']}'),
                        trailing: ElevatedButton(
                          onPressed: () => _testUserValidation(user['id']!, user['password']!),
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
              Wrap(
                spacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: () => _testUserValidation('ABVPVIJ', '12345'),
                    child: const Text('Test ABVPVIJ'),
                  ),
                  ElevatedButton(
                    onPressed: () => _testUserValidation('26ABVP01', 'ABVP123'),
                    child: const Text('Test 26ABVP01'),
                  ),
                  ElevatedButton(
                    onPressed: () => _testUserValidation('INVALID', 'INVALID'),
                    child: const Text('Test Invalid'),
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
