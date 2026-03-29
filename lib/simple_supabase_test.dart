import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SimpleSupabaseTest extends StatelessWidget {
  const SimpleSupabaseTest({super.key});

  Future<void> testSupabaseAPI() async {
    const String url = 'https://egpwxysvtxonugjzsrlv.supabase.co';
    const String key = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k';

    print('🔍 Testing Supabase API...');
    print('📍 URL: $url');
    print('🔑 Key: ${key.substring(0, 20)}...');

    try {
      // Test 1: Basic API call
      print('\n📡 Test 1: Basic API call');
      final response1 = await http.get(
        Uri.parse('$url/rest/v1/'),
        headers: {
          'apikey': key,
          'Authorization': 'Bearer $key',
        },
      );
      print('Status: ${response1.statusCode}');
      print('Body: ${response1.body}');

      // Test 2: Users table call
      print('\n👥 Test 2: Users table call');
      final response2 = await http.get(
        Uri.parse('$url/rest/v1/users?select=user_id&limit=1'),
        headers: {
          'apikey': key,
          'Authorization': 'Bearer $key',
        },
      );
      print('Status: ${response2.statusCode}');
      print('Body: ${response2.body}');

      // Test 3: Specific user validation
      print('\n🔐 Test 3: User validation');
      final response3 = await http.get(
        Uri.parse('$url/rest/v1/users?user_id=eq.ABVPVIJ&password=eq.12345&select=user_id,name'),
        headers: {
          'apikey': key,
          'Authorization': 'Bearer $key',
        },
      );
      print('Status: ${response3.statusCode}');
      print('Body: ${response3.body}');

      if (response3.statusCode == 200) {
        final data = json.decode(response3.body);
        if (data.isNotEmpty) {
          print('✅ SUCCESS: User found - ${data[0]['name']}');
        } else {
          print('❌ FAILED: User not found');
        }
      }

    } catch (e) {
      print('❌ ERROR: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Supabase Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: testSupabaseAPI,
          child: const Text('Test Supabase API'),
        ),
      ),
    );
  }
}
