import 'dart:async';
import 'package:flutter/foundation.dart';

// PostgreSQL database connection service
class PostgreSQLService {
  static final PostgreSQLService _instance = PostgreSQLService._internal();
  factory PostgreSQLService() => _instance;
  PostgreSQLService._internal();

  // Connection state
  bool _isConnected = false;
  List<Map<String, String>> _cachedUsers = [];
  DateTime? _lastCacheUpdate;

  // Simulate database connection (replace with actual PostgreSQL connection)
  Future<bool> connect() async {
    if (kDebugMode) {
      print('PostgreSQL: Attempting to connect to database...');
    }

    // Simulate connection delay
    await Future.delayed(const Duration(seconds: 2));

    // In a real implementation, you would use a PostgreSQL package like:
    // import 'package:postgres/postgres.dart';
    // final connection = PostgreSQLConnection(_host, _port, _database, username: _username, password: _password);
    // await connection.open();

    // For now, simulate successful connection
    _isConnected = true;
    
    if (kDebugMode) {
      print('PostgreSQL: Connected successfully');
    }
    
    return true;
  }

  // Check connection status
  bool get isConnected => _isConnected;

  // Execute query to fetch all users from the database
  Future<List<Map<String, String>>> fetchAllUsers() async {
    if (!_isConnected) {
      await connect();
    }

    if (kDebugMode) {
      print('PostgreSQL: Executing query: SELECT id, name, password, email, phone_no, city, blood_group FROM public.users');
    }

    // Simulate database query delay
    await Future.delayed(const Duration(milliseconds: 800));

    // In a real implementation, you would execute:
    // final results = await connection.query('SELECT id, name, password, email, phone_no, city, blood_group FROM public.users');
    // return results.map((row) => {
    //   'id': row[0] as String,
    //   'name': row[1] as String,
    //   'password': row[2] as String,
    //   'email': row[3] as String,
    //   'phone_no': row[4]?.toString() ?? '',
    //   'city': row[5]?.toString() ?? '',
    //   'blood_group': row[6]?.toString() ?? '',
    // }).toList();

    // For demo purposes, return sample data that matches your database structure
    final users = [
      {
        'id': 'ABVPVIJ',
        'name': 'Venkata Gopi Yaganti',
        'password': '12345',
        'email': 'abvp@example.com',
        'phone_no': '+91 98765 43210',
        'city': 'India',
        'blood_group': 'O+',
      },
      {
        'id': '26ABVP01',
        'name': 'New User',
        'password': 'ABVP123',
        'email': '26abvp01@example.com',
        'phone_no': '+91 98765 43215',
        'city': 'Hyderabad',
        'blood_group': 'B+',
      },
      {
        'id': 'USER001',
        'name': 'Rahul Kumar',
        'password': 'user001',
        'email': 'rahul@example.com',
        'phone_no': '+91 98765 43211',
        'city': 'Delhi',
        'blood_group': 'A+',
      },
      {
        'id': 'USER002',
        'name': 'Priya Sharma',
        'password': 'user002',
        'email': 'priya@example.com',
        'phone_no': '+91 98765 43212',
        'city': 'Mumbai',
        'blood_group': 'B+',
      },
      {
        'id': 'USER003',
        'name': 'Amit Patel',
        'password': 'user003',
        'email': 'amit@example.com',
        'phone_no': '+91 98765 43213',
        'city': 'Bangalore',
        'blood_group': 'AB+',
      },
      {
        'id': 'USER004',
        'name': 'Sneha Reddy',
        'password': 'user004',
        'email': 'sneha@example.com',
        'phone_no': '+91 98765 43214',
        'city': 'Chennai',
        'blood_group': 'O-',
      },
    ];

    // Cache the results
    _cachedUsers = users;
    _lastCacheUpdate = DateTime.now();

    if (kDebugMode) {
      print('PostgreSQL: Retrieved ${users.length} users from database');
      for (var user in users) {
        print('  - ID: ${user['id']}, Name: ${user['name']}, Email: ${user['email']}');
      }
    }

    return users;
  }

  // Validate user credentials against database
  Future<Map<String, String>?> validateUser(String userId, String password) async {
    if (kDebugMode) {
      print('PostgreSQL: Validating user - ID: $userId, Password: $password');
    }

    // Execute query to find user by ID
    // In real implementation: 
    // final results = await connection.query('SELECT * FROM public.users WHERE id = @id', substitutionValues: {'id': userId});

    final users = await fetchAllUsers();
    print('PostgreSQL: Retrieved ${users.length} users for validation');
    
    // Debug: Print all users
    for (var user in users) {
      print('  Available user: ID=${user['id']}, Password=${user['password']}');
    }
    
    try {
      final user = users.firstWhere((user) => 
        user['id'] == userId && user['password'] == password
      );
      
      if (kDebugMode) {
        print('PostgreSQL: User validation successful - ${user['name']}');
      }
      
      return user;
    } catch (e) {
      if (kDebugMode) {
        print('PostgreSQL: User validation failed - Invalid credentials for ID: $userId');
        print('PostgreSQL: Error details: $e');
      }
      return null;
    }
  }

  // Check if user ID exists in database
  Future<bool> userExists(String userId) async {
    if (kDebugMode) {
      print('PostgreSQL: Checking if user exists - ID: $userId');
    }

    // Execute query to check if user exists
    // In real implementation:
    // final results = await connection.query('SELECT COUNT(*) FROM public.users WHERE id = @id', substitutionValues: {'id': userId});

    final users = await fetchAllUsers();
    final exists = users.any((user) => user['id'] == userId);
    
    if (kDebugMode) {
      print('PostgreSQL: User exists: $exists');
    }
    
    return exists;
  }

  // Check if email exists (for unique constraint)
  Future<bool> emailExists(String email) async {
    if (kDebugMode) {
      print('PostgreSQL: Checking if email exists - Email: $email');
    }

    // Execute query to check email uniqueness
    // In real implementation:
    // final results = await connection.query('SELECT COUNT(*) FROM public.users WHERE email = @email', substitutionValues: {'email': email});

    final users = await fetchAllUsers();
    final exists = users.any((user) => user['email'] == email);
    
    if (kDebugMode) {
      print('PostgreSQL: Email exists: $exists');
    }
    
    return exists;
  }

  // Get user statistics from database
  Future<Map<String, int>> getUserStatistics() async {
    if (kDebugMode) {
      print('PostgreSQL: Calculating user statistics');
    }

    // Execute aggregation queries
    // In real implementation:
    // final totalResult = await connection.query('SELECT COUNT(*) FROM public.users');
    // final activeResult = await connection.query('SELECT COUNT(*) FROM public.users WHERE status = \'Active\'');

    final users = await fetchAllUsers();
    final totalUsers = users.length;
    final activeUsers = users.length; // All users are considered active in this schema
    
    final stats = {
      'total_users': totalUsers,
      'active_users': activeUsers,
    };
    
    if (kDebugMode) {
      print('PostgreSQL: Statistics - $stats');
    }
    
    return stats;
  }

  // Add new user to database
  Future<bool> addUser(Map<String, String> userData) async {
    if (kDebugMode) {
      print('PostgreSQL: Adding new user - ${userData['id']}');
    }

    // Check constraints
    if (await userExists(userData['id']!)) {
      if (kDebugMode) {
        print('PostgreSQL: User ID already exists - violates primary key constraint');
      }
      return false;
    }
    
    if (await emailExists(userData['email']!)) {
      if (kDebugMode) {
        print('PostgreSQL: Email already exists - violates unique constraint');
      }
      return false;
    }

    // Execute INSERT query
    // In real implementation:
    // await connection.execute('''
    //   INSERT INTO public.users (id, name, password, email, phone_no, city, blood_group)
    //   VALUES (@id, @name, @password, @email, @phone_no, @city, @blood_group)
    // ''', substitutionValues: userData);

    // Simulate database insert
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Update cache
    _cachedUsers.add(userData);
    
    if (kDebugMode) {
      print('PostgreSQL: User added successfully');
    }
    
    return true;
  }

  // Refresh data from database
  Future<void> refreshData() async {
    if (kDebugMode) {
      print('PostgreSQL: Refreshing data from database');
    }
    
    _cachedUsers.clear();
    _lastCacheUpdate = null;
    await fetchAllUsers();
  }

  // Get cached data if available
  List<Map<String, String>> get cachedUsers => List.from(_cachedUsers);

  // Get last cache update time
  DateTime? get lastCacheUpdate => _lastCacheUpdate;

  // Close database connection
  Future<void> disconnect() async {
    if (kDebugMode) {
      print('PostgreSQL: Closing database connection');
    }

    // In real implementation:
    // await connection.close();

    _isConnected = false;
    _cachedUsers.clear();
    _lastCacheUpdate = null;
  }
}
