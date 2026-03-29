import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Supabase configuration service
class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  // Supabase configuration - UPDATE THESE VALUES
  static const String _supabaseUrl = 'https://egpwxysvtxonugjzsrlv.supabase.co'; // Your Supabase URL
  static const String _supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVncHd4eXN2dHhvbnVnanpzcmx2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MDQ1OTksImV4cCI6MjA5MDI4MDU5OX0.5VVj7RI2ILgeCaIa48VTb6gzcvliDw67puOKR20PC-k'; // Your Supabase anon key
  
  // HTTP client for API calls
  final http.Client _client = http.Client();
  
  // Public access to client for debugging
  http.Client get client => _client;
  
  // Connection state
  bool _isConnected = false;
  List<Map<String, String>> _cachedUsers = [];
  DateTime? _lastCacheUpdate;

  // Test Supabase connection
  Future<bool> testConnection() async {
    if (kDebugMode) {
      print('Supabase: Testing connection to $_supabaseUrl');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/users?select=user_id&limit=1'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        _isConnected = true;
        if (kDebugMode) {
          print('Supabase: Connection successful');
        }
        return true;
      } else {
        if (kDebugMode) {
          print('Supabase: Connection failed - Status: ${response.statusCode}');
          print('Supabase: Response body: ${response.body}');
          print('Supabase: Response headers: ${response.headers}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Connection error - $e');
      }
      return false;
    }
  }

  // Check connection status
  bool get isConnected => _isConnected;

  // Fetch all users from Supabase
  Future<List<Map<String, String>>> fetchAllUsers() async {
    if (!_isConnected) {
      await testConnection();
    }

    if (kDebugMode) {
      print('Supabase: Fetching all users from database');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/users?select=user_id,name,password,email,phone_no,city,blood_group'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final users = data.map((item) => {
          'id': item['user_id']?.toString() ?? '',
          'name': item['name']?.toString() ?? '',
          'password': item['password']?.toString() ?? '',
          'email': item['email']?.toString() ?? '',
          'phone_no': item['phone_no']?.toString() ?? '',
          'city': item['city']?.toString() ?? '',
          'blood_group': item['blood_group']?.toString() ?? '',
        }).where((user) => user['id']!.isNotEmpty).toList();

        // Cache the results
        _cachedUsers = users;
        _lastCacheUpdate = DateTime.now();

        if (kDebugMode) {
          print('Supabase: Retrieved ${users.length} users from database');
          for (var user in users) {
            print('  - ID: ${user['id']}, Name: ${user['name']}, Email: ${user['email']}');
          }
        }

        return users;
      } else {
        if (kDebugMode) {
          print('Supabase: Failed to fetch users - Status: ${response.statusCode}');
          print('Supabase: Response body: ${response.body}');
        }
        throw Exception('Failed to fetch users: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Error fetching users - $e');
      }
      // Return cached data if available
      if (_cachedUsers.isNotEmpty) {
        if (kDebugMode) {
          print('Supabase: Returning cached data');
        }
        return _cachedUsers;
      }
      rethrow;
    }
  }

  // Validate user credentials against Supabase
  Future<Map<String, String>?> validateUser(String userId, String password) async {
    if (kDebugMode) {
      print('Supabase: Validating user - ID: $userId, Password: $password');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/users?user_id=eq.$userId&password=eq.$password&select=user_id,name,password,email,phone_no,city,blood_group'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        
        if (data.isNotEmpty) {
          final user = data.first;
          final userData = {
            'id': user['user_id']?.toString() ?? '',
            'name': user['name']?.toString() ?? '',
            'password': user['password']?.toString() ?? '',
            'email': user['email']?.toString() ?? '',
            'phone_no': user['phone_no']?.toString() ?? '',
            'city': user['city']?.toString() ?? '',
            'blood_group': user['blood_group']?.toString() ?? '',
          };

          if (kDebugMode) {
            print('Supabase: User validation successful - ${userData['name']}');
          }

          return userData;
        } else {
          if (kDebugMode) {
            print('Supabase: User validation failed - No matching user found');
          }
          return null;
        }
      } else {
        if (kDebugMode) {
          print('Supabase: Validation request failed - Status: ${response.statusCode}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: User validation error - $e');
      }
      return null;
    }
  }

  // Check if user ID exists in Supabase
  Future<bool> userExists(String userId) async {
    if (kDebugMode) {
      print('Supabase: Checking if user exists - ID: $userId');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/users?user_id=eq.$userId&select=user_id'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final exists = data.isNotEmpty;
        
        if (kDebugMode) {
          print('Supabase: User exists: $exists');
        }
        
        return exists;
      } else {
        if (kDebugMode) {
          print('Supabase: User existence check failed - Status: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: User existence check error - $e');
      }
      return false;
    }
  }

  // Check if email exists (for unique constraint)
  Future<bool> emailExists(String email) async {
    if (kDebugMode) {
      print('Supabase: Checking if email exists - Email: $email');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/users?email=eq.$email&select=id'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final exists = data.isNotEmpty;
        
        if (kDebugMode) {
          print('Supabase: Email exists: $exists');
        }
        
        return exists;
      } else {
        if (kDebugMode) {
          print('Supabase: Email existence check failed - Status: ${response.statusCode}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Email existence check error - $e');
      }
      return false;
    }
  }

  // Get user statistics from Supabase
  Future<Map<String, int>> getUserStatistics() async {
    if (kDebugMode) {
      print('Supabase: Calculating user statistics');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/users?select=count'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
          'Prefer': 'count=exact',
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final totalUsers = int.tryParse(response.headers['content-range']?.split('/')[1] ?? '0') ?? 0;
        
        final stats = {
          'total_users': totalUsers,
          'active_users': totalUsers, // All users are considered active
        };
        
        if (kDebugMode) {
          print('Supabase: Statistics - $stats');
        }
        
        return stats;
      } else {
        if (kDebugMode) {
          print('Supabase: Statistics fetch failed - Status: ${response.statusCode}');
        }
        return {'total_users': 0, 'active_users': 0};
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Statistics error - $e');
      }
      return {'total_users': 0, 'active_users': 0};
    }
  }

  // Add new user to Supabase
  Future<bool> addUser(Map<String, String> userData) async {
    if (kDebugMode) {
      print('Supabase: Adding new user - ${userData['id']}');
    }

    // Check constraints
    if (await userExists(userData['id']!)) {
      if (kDebugMode) {
        print('Supabase: User ID already exists - violates primary key constraint');
      }
      return false;
    }
    
    if (await emailExists(userData['email']!)) {
      if (kDebugMode) {
        print('Supabase: Email already exists - violates unique constraint');
      }
      return false;
    }

    try {
      final response = await _client.post(
        Uri.parse('$_supabaseUrl/rest/v1/users'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user_id': userData['id'],
          'name': userData['name'],
          'password': userData['password'],
          'email': userData['email'],
          'phone_no': userData['phone_no'],
          'city': userData['city'],
          'blood_group': userData['blood_group'],
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        if (kDebugMode) {
          print('Supabase: User added successfully');
        }
        
        // Update cache
        await fetchAllUsers();
        return true;
      } else {
        if (kDebugMode) {
          print('Supabase: Failed to add user - Status: ${response.statusCode}');
          print('Supabase: Response body: ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Error adding user - $e');
      }
      return false;
    }
  }

  // Refresh data from Supabase
  Future<void> refreshData() async {
    if (kDebugMode) {
      print('Supabase: Refreshing data from database');
    }
    
    _cachedUsers.clear();
    _lastCacheUpdate = null;
    await fetchAllUsers();
  }

  // Get cached data if available
  List<Map<String, String>> get cachedUsers => List.from(_cachedUsers);

  // Get last cache update time
  DateTime? get lastCacheUpdate => _lastCacheUpdate;

  // Close HTTP client
  void dispose() {
    _client.close();
    _isConnected = false;
    _cachedUsers.clear();
    _lastCacheUpdate = null;
  }

  // ==================== COMPLAINT METHODS ====================

  // Fetch all complaints from Supabase
  Future<List<Map<String, dynamic>>> fetchAllComplaints() async {
    if (!_isConnected) {
      await testConnection();
    }

    if (kDebugMode) {
      print('Supabase: Fetching all complaints from database');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/complaints?select=*&order=created_at.desc'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final complaints = data.map((item) => {
          'id': item['id']?.toString() ?? '',
          'user_id': item['user_id']?.toString() ?? '',
          'user_name': item['user_name']?.toString() ?? '',
          'subject': item['subject']?.toString() ?? '',
          'details': item['details']?.toString() ?? '',
          'timestamp': item['created_at']?.toString() ?? DateTime.now().toIso8601String(),
          'status': item['status']?.toString() ?? 'pending',
          'image_path': item['image_path']?.toString() ?? '',
        }).where((complaint) => complaint['id']!.isNotEmpty).toList();

        if (kDebugMode) {
          print('Supabase: Retrieved ${complaints.length} complaints from database');
          for (var complaint in complaints) {
            print('  - ID: ${complaint['id']}, Subject: ${complaint['subject']}, Status: ${complaint['status']}');
          }
        }

        return complaints;
      } else {
        if (kDebugMode) {
          print('Supabase: Failed to fetch complaints - Status: ${response.statusCode}');
          print('Supabase: Response body: ${response.body}');
        }
        throw Exception('Failed to fetch complaints: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Error fetching complaints - $e');
      }
      rethrow;
    }
  }

  // Fetch complaints for a specific user
  Future<List<Map<String, dynamic>>> fetchUserComplaints(String userId) async {
    if (!_isConnected) {
      await testConnection();
    }

    if (kDebugMode) {
      print('Supabase: Fetching complaints for user - ID: $userId');
    }

    try {
      final response = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/complaints?user_id=eq.$userId&order=created_at.desc'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final complaints = data.map((item) => {
          'id': item['id']?.toString() ?? '',
          'user_id': item['user_id']?.toString() ?? '',
          'user_name': item['user_name']?.toString() ?? '',
          'subject': item['subject']?.toString() ?? '',
          'details': item['details']?.toString() ?? '',
          'timestamp': item['created_at']?.toString() ?? DateTime.now().toIso8601String(),
          'status': item['status']?.toString() ?? 'pending',
          'image_path': item['image_path']?.toString() ?? '',
        }).where((complaint) => complaint['id']!.isNotEmpty).toList();

        if (kDebugMode) {
          print('Supabase: Retrieved ${complaints.length} complaints for user $userId');
        }

        return complaints;
      } else {
        if (kDebugMode) {
          print('Supabase: Failed to fetch user complaints - Status: ${response.statusCode}');
          print('Supabase: Response body: ${response.body}');
        }
        throw Exception('Failed to fetch user complaints: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Error fetching user complaints - $e');
      }
      rethrow;
    }
  }

  // Add new complaint to Supabase
  Future<bool> addComplaint(Map<String, dynamic> complaintData) async {
    if (!_isConnected) {
      await testConnection();
    }

    if (kDebugMode) {
      print('Supabase: Adding new complaint - ${complaintData['subject']}');
    }

    try {
      final response = await _client.post(
        Uri.parse('$_supabaseUrl/rest/v1/complaints'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user_id': complaintData['userId'],
          'user_name': complaintData['userName'],
          'subject': complaintData['subject'],
          'details': complaintData['details'],
          'status': complaintData['status'] ?? 'pending',
          'image_path': complaintData['imagePath'] ?? '',
          'created_at': DateTime.now().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 201) {
        if (kDebugMode) {
          print('Supabase: Complaint added successfully');
          final responseData = json.decode(response.body);
          print('Supabase: Complaint ID: ${responseData['id']}');
        }
        return true;
      } else {
        if (kDebugMode) {
          print('Supabase: Failed to add complaint - Status: ${response.statusCode}');
          print('Supabase: Response body: ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Error adding complaint - $e');
      }
      return false;
    }
  }

  // Update complaint status in Supabase
  Future<bool> updateComplaintStatus(String complaintId, String newStatus) async {
    if (!_isConnected) {
      await testConnection();
    }

    if (kDebugMode) {
      print('Supabase: Updating complaint status - ID: $complaintId, Status: $newStatus');
    }

    try {
      final response = await _client.patch(
        Uri.parse('$_supabaseUrl/rest/v1/complaints?id=eq.$complaintId'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'status': newStatus,
          'updated_at': DateTime.now().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 204) {
        if (kDebugMode) {
          print('Supabase: Complaint status updated successfully');
        }
        return true;
      } else {
        if (kDebugMode) {
          print('Supabase: Failed to update complaint status - Status: ${response.statusCode}');
          print('Supabase: Response body: ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Error updating complaint status - $e');
      }
      return false;
    }
  }

  // Get complaint statistics from Supabase
  Future<Map<String, int>> getComplaintStatistics() async {
    if (!_isConnected) {
      await testConnection();
    }

    if (kDebugMode) {
      print('Supabase: Calculating complaint statistics');
    }

    try {
      // Get total complaints
      final totalResponse = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/complaints?select=count'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
          'Prefer': 'count=exact',
        },
      ).timeout(const Duration(seconds: 5));

      // Get pending complaints
      final pendingResponse = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/complaints?status=eq.pending&select=count'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
          'Prefer': 'count=exact',
        },
      ).timeout(const Duration(seconds: 5));

      // Get resolved complaints
      final resolvedResponse = await _client.get(
        Uri.parse('$_supabaseUrl/rest/v1/complaints?status=eq.resolved&select=count'),
        headers: {
          'apikey': _supabaseKey,
          'Authorization': 'Bearer $_supabaseKey',
          'Prefer': 'count=exact',
        },
      ).timeout(const Duration(seconds: 5));

      final totalComplaints = int.tryParse(totalResponse.headers['content-range']?.split('/')[1] ?? '0') ?? 0;
      final pendingComplaints = int.tryParse(pendingResponse.headers['content-range']?.split('/')[1] ?? '0') ?? 0;
      final resolvedComplaints = int.tryParse(resolvedResponse.headers['content-range']?.split('/')[1] ?? '0') ?? 0;

      final stats = {
        'total_complaints': totalComplaints,
        'pending_complaints': pendingComplaints,
        'resolved_complaints': resolvedComplaints,
      };

      if (kDebugMode) {
        print('Supabase: Complaint statistics - $stats');
      }

      return stats;
    } catch (e) {
      if (kDebugMode) {
        print('Supabase: Error calculating complaint statistics - $e');
      }
      return {
        'total_complaints': 0,
        'pending_complaints': 0,
        'resolved_complaints': 0,
      };
    }
  }
}
