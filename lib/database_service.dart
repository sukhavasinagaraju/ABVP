import 'dart:async';
import 'package:flutter/foundation.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  // Simulated database data matching your PostgreSQL schema
  final List<Map<String, String>> _users = [
    {
      'id': 'ABVPVIJ',
      'name': 'Venkata Gopi Yaganti',
      'password': '12345',
      'email': 'abvp@example.com',
      'phone_no': '+91 98765 43210',
      'city': 'India',
      'blood_group': 'O+',
      'status': 'Active',
      'joinDate': '2024-01-15',
    },
    {
      'id': '26ABVP01',
      'name': 'New User',
      'password': 'ABVP123',
      'email': '26abvp01@example.com',
      'phone_no': '+91 98765 43215',
      'city': 'Hyderabad',
      'blood_group': 'B+',
      'status': 'Active',
      'joinDate': '2024-03-20',
    },
    {
      'id': 'USER001',
      'name': 'Rahul Kumar',
      'password': 'user001',
      'email': 'rahul@example.com',
      'phone_no': '+91 98765 43211',
      'city': 'Delhi',
      'blood_group': 'A+',
      'status': 'Active',
      'joinDate': '2024-02-20',
    },
    {
      'id': 'USER002',
      'name': 'Priya Sharma',
      'password': 'user002',
      'email': 'priya@example.com',
      'phone_no': '+91 98765 43212',
      'city': 'Mumbai',
      'blood_group': 'B+',
      'status': 'Active',
      'joinDate': '2024-03-10',
    },
    {
      'id': 'USER003',
      'name': 'Amit Patel',
      'password': 'user003',
      'email': 'amit@example.com',
      'phone_no': '+91 98765 43213',
      'city': 'Bangalore',
      'blood_group': 'AB+',
      'status': 'Inactive',
      'joinDate': '2024-01-25',
    },
    {
      'id': 'USER004',
      'name': 'Sneha Reddy',
      'password': 'user004',
      'email': 'sneha@example.com',
      'phone_no': '+91 98765 43214',
      'city': 'Chennai',
      'blood_group': 'O-',
      'status': 'Active',
      'joinDate': '2024-03-15',
    },
  ];

  // Get all users from database
  Future<List<Map<String, String>>> getAllUsers() async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (kDebugMode) {
      print('Database: Fetching all users');
      print('Found ${_users.length} users');
    }
    
    return List.from(_users);
  }

  // Get user by ID
  Future<Map<String, String>?> getUserById(String userId) async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (kDebugMode) {
      print('Database: Fetching user with ID: $userId');
    }
    
    try {
      final user = _users.firstWhere((user) => user['id'] == userId);
      if (kDebugMode) {
        print('Database: User found - ${user['name']}');
      }
      return user;
    } catch (e) {
      if (kDebugMode) {
        print('Database: User not found with ID: $userId');
      }
      return null;
    }
  }

  // Validate user credentials
  Future<Map<String, String>?> validateUser(String userId, String password) async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 400));
    
    if (kDebugMode) {
      print('Database: Validating user - ID: $userId, Password: $password');
    }
    
    try {
      final user = _users.firstWhere((user) => 
        user['id'] == userId && user['password'] == password
      );
      
      if (kDebugMode) {
        print('Database: User validation successful - ${user['name']}');
      }
      
      return user;
    } catch (e) {
      if (kDebugMode) {
        print('Database: User validation failed - Invalid credentials');
      }
      return null;
    }
  }

  // Check if user ID exists
  Future<bool> userExists(String userId) async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (kDebugMode) {
      print('Database: Checking if user exists - ID: $userId');
    }
    
    final exists = _users.any((user) => user['id'] == userId);
    
    if (kDebugMode) {
      print('Database: User exists: $exists');
    }
    
    return exists;
  }

  // Check if email exists (for unique constraint)
  Future<bool> emailExists(String email) async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (kDebugMode) {
      print('Database: Checking if email exists - Email: $email');
    }
    
    final exists = _users.any((user) => user['email'] == email);
    
    if (kDebugMode) {
      print('Database: Email exists: $exists');
    }
    
    return exists;
  }

  // Get user statistics
  Future<Map<String, int>> getUserStatistics() async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (kDebugMode) {
      print('Database: Calculating user statistics');
    }
    
    final totalUsers = _users.length;
    final activeUsers = _users.where((user) => user['status'] == 'Active').length;
    final inactiveUsers = _users.where((user) => user['status'] == 'Inactive').length;
    
    final stats = {
      'total_users': totalUsers,
      'active_users': activeUsers,
      'inactive_users': inactiveUsers,
    };
    
    if (kDebugMode) {
      print('Database: Statistics - $stats');
    }
    
    return stats;
  }

  // Add new user (for future use)
  Future<bool> addUser(Map<String, String> userData) async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (kDebugMode) {
      print('Database: Adding new user - ${userData['id']}');
    }
    
    // Check if user ID already exists
    if (await userExists(userData['id']!)) {
      if (kDebugMode) {
        print('Database: User ID already exists');
      }
      return false;
    }
    
    // Check if email already exists
    if (await emailExists(userData['email']!)) {
      if (kDebugMode) {
        print('Database: Email already exists');
      }
      return false;
    }
    
    // Add user to "database"
    _users.add(userData);
    
    if (kDebugMode) {
      print('Database: User added successfully');
    }
    
    return true;
  }

  // Update user (for future use)
  Future<bool> updateUser(String userId, Map<String, String> updatedData) async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 400));
    
    if (kDebugMode) {
      print('Database: Updating user - $userId');
    }
    
    try {
      final userIndex = _users.indexWhere((user) => user['id'] == userId);
      if (userIndex == -1) {
        if (kDebugMode) {
          print('Database: User not found for update');
        }
        return false;
      }
      
      _users[userIndex] = {..._users[userIndex], ...updatedData};
      
      if (kDebugMode) {
        print('Database: User updated successfully');
      }
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Database: Error updating user - $e');
      }
      return false;
    }
  }

  // Delete user (for future use)
  Future<bool> deleteUser(String userId) async {
    // Simulate database delay
    await Future.delayed(const Duration(milliseconds: 300));
    
    if (kDebugMode) {
      print('Database: Deleting user - $userId');
    }
    
    try {
      _users.removeWhere((user) => user['id'] == userId);
      
      if (kDebugMode) {
        print('Database: User deleted successfully');
      }
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Database: Error deleting user - $e');
      }
      return false;
    }
  }
}
