import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'supabase_service.dart';
import 'dart:convert';

class ComplaintDebugPage extends StatefulWidget {
  const ComplaintDebugPage({super.key});

  @override
  State<ComplaintDebugPage> createState() => _ComplaintDebugPageState();
}

class _ComplaintDebugPageState extends State<ComplaintDebugPage> {
  final SupabaseService _dbService = SupabaseService();
  bool _isLoading = false;
  String _debugInfo = '';
  List<Map<String, dynamic>> _allComplaints = [];

  Future<void> _testDatabaseConnection() async {
    setState(() {
      _isLoading = true;
      _debugInfo = '🔍 Testing database connection...\n\n';
    });

    try {
      // Test 1: Basic connection
      final isConnected = await _dbService.testConnection();
      _debugInfo += '📡 Connection Status: ${isConnected ? "✅ Connected" : "❌ Failed"}\n\n';
      setState(() => _debugInfo);

      // Test 2: Fetch all complaints
      _debugInfo += '📋 Fetching all complaints...\n';
      setState(() => _debugInfo);
      
      final complaints = await _dbService.fetchAllComplaints();
      _allComplaints = complaints;
      
      _debugInfo += '✅ Found ${complaints.length} complaints\n\n';
      for (int i = 0; i < complaints.length && i < 10; i++) {
        final complaint = complaints[i];
        _debugInfo += '📝 Complaint ${i + 1}:\n';
        _debugInfo += '   ID: ${complaint['id']}\n';
        _debugInfo += '   User: ${complaint['user_name']} (${complaint['user_id']})\n';
        _debugInfo += '   Subject: ${complaint['subject']}\n';
        _debugInfo += '   Status: ${complaint['status']}\n';
        _debugInfo += '   Time: ${complaint['timestamp']}\n';
        _debugInfo += '   Image: ${complaint['image_path'] ?? "None"}\n\n';
      }
      
      if (complaints.length > 10) {
        _debugInfo += '... and ${complaints.length - 10} more complaints\n\n';
      }
      
      setState(() => _debugInfo);

      // Test 3: Test direct API call
      _debugInfo += '🌐 Testing direct API call...\n';
      setState(() => _debugInfo);
      
      final response = await _dbService.client.get(
        Uri.parse('https://egpwxysvtxonugjzsrlv.supabase.co/rest/v1/complaints?select=*'),
        headers: {
          'apikey': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k',
          'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k',
        },
      ).timeout(const Duration(seconds: 10));

      _debugInfo += '📊 API Response Status: ${response.statusCode}\n';
      _debugInfo += '📄 Response Body Length: ${response.body.length} characters\n';
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _debugInfo += '✅ Direct API returned ${data.length} complaints\n\n';
      } else {
        _debugInfo += '❌ Direct API failed: ${response.body}\n\n';
      }
      
      setState(() => _debugInfo);

    } catch (e) {
      _debugInfo += '❌ Error: $e\n\n';
      setState(() => _debugInfo);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _addTestComplaint() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final testComplaint = {
        'userId': 'DEBUG_USER_${DateTime.now().millisecondsSinceEpoch}',
        'userName': 'Debug User',
        'subject': 'Test Complaint from Debug Page',
        'details': 'This is a test complaint submitted at ${DateTime.now().toIso8601String()}',
        'status': 'pending',
        'imagePath': null,
      };

      final success = await _dbService.addComplaint(testComplaint);
      
      if (success) {
        _debugInfo += '✅ Test complaint added successfully!\n';
        // Refresh the complaints list
        await _testDatabaseConnection();
      } else {
        _debugInfo += '❌ Failed to add test complaint\n';
      }
      
      setState(() => _debugInfo);
    } catch (e) {
      _debugInfo += '❌ Error adding test complaint: $e\n';
      setState(() => _debugInfo);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearDebugInfo() {
    setState(() {
      _debugInfo = '';
      _allComplaints = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaint Debug Page'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _testDatabaseConnection,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Test Database Connection'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _addTestComplaint,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: _isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Add Test Complaint'),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _clearDebugInfo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Debug Info Display
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugInfo.isEmpty ? 'Press "Test Database Connection" to start debugging...' : _debugInfo,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
            
            // Statistics
            if (_allComplaints.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📊 Statistics',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Total Complaints: ${_allComplaints.length}'),
                    Text('Pending: ${_allComplaints.where((c) => c['status'] == 'pending').length}'),
                    Text('Resolved: ${_allComplaints.where((c) => c['status'] == 'resolved').length}'),
                    Text('With Images: ${_allComplaints.where((c) => c['image_path'] != null && c['image_path'].toString().isNotEmpty).length}'),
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
