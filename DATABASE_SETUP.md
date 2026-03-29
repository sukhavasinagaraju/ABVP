# PostgreSQL Database Integration Setup Guide

## Current Implementation
The app currently uses a simulated PostgreSQL connection with sample data. To connect to your real database, follow these steps:

## 1. Add PostgreSQL Package
Add this to your `pubspec.yaml`:
```yaml
dependencies:
  postgres: ^2.6.0
```

## 2. Update PostgreSQL Service Configuration
In `lib/postgresql_service.dart`, update these variables:

```dart
static const String _host = 'your_database_host'; // Your PostgreSQL host
static const int _port = 5432; // Your PostgreSQL port
static const String _database = 'your_database_name'; // Your database name
static const String _username = 'your_db_username'; // Your database username
static const String _password = 'your_db_password'; // Your database password
```

## 3. Replace Simulated Methods with Real Database Calls

### Connect Method:
```dart
Future<bool> connect() async {
  try {
    final connection = PostgreSQLConnection(_host, _port, _database, 
        username: _username, password: _password);
    await connection.open();
    _connection = connection;
    _isConnected = true;
    return true;
  } catch (e) {
    print('Database connection failed: $e');
    return false;
  }
}
```

### Fetch All Users:
```dart
Future<List<Map<String, String>>> fetchAllUsers() async {
  if (!_isConnected) await connect();
  
  final results = await _connection.query('''
    SELECT id, name, password, email, phone_no, city, blood_group 
    FROM public.users
    ORDER BY id
  ''');
  
  return results.map((row) => {
    'id': row[0] as String,
    'name': row[1] as String,
    'password': row[2] as String,
    'email': row[3] as String,
    'phone_no': row[4]?.toString() ?? '',
    'city': row[5]?.toString() ?? '',
    'blood_group': row[6]?.toString() ?? '',
  }).toList();
}
```

### Validate User:
```dart
Future<Map<String, String>?> validateUser(String userId, String password) async {
  if (!_isConnected) await connect();
  
  final results = await _connection.query('''
    SELECT id, name, password, email, phone_no, city, blood_group 
    FROM public.users 
    WHERE id = @id AND password = @password
  ''', substitutionValues: {
    'id': userId,
    'password': password,
  });
  
  if (results.isEmpty) return null;
  
  final row = results.first;
  return {
    'id': row[0] as String,
    'name': row[1] as String,
    'password': row[2] as String,
    'email': row[3] as String,
    'phone_no': row[4]?.toString() ?? '',
    'city': row[5]?.toString() ?? '',
    'blood_group': row[6]?.toString() ?? '',
  };
}
```

## 4. Database Schema Requirements
Your PostgreSQL table should match this structure:

```sql
CREATE TABLE public.users (
    id character varying(50) NOT NULL,
    name character varying(100) NOT NULL,
    password character varying(255) NOT NULL,
    email character varying(150) NOT NULL,
    phone_no character varying(15) NULL,
    city character varying(100) NULL,
    blood_group character varying(5) NULL,
    CONSTRAINT users_pkey PRIMARY KEY (id),
    CONSTRAINT users_email_key UNIQUE (email)
) TABLESPACE pg_default;
```

## 5. Security Considerations
- Store database credentials securely (environment variables)
- Use parameterized queries to prevent SQL injection
- Consider password hashing in the database
- Implement proper connection pooling for production

## 6. Testing
After setup, test with these credentials from your database:
- User ID: `ABVPVIJ`, Password: `12345`
- User ID: `26ABVP01`, Password: `ABVP123`

## 7. Network Configuration
Ensure your PostgreSQL server allows remote connections:
- Update `postgresql.conf`: `listen_addresses = '*'`
- Update `pg_hba.conf` to allow your app's IP
- Configure firewall rules if needed

## 8. Error Handling
Add proper error handling for:
- Connection timeouts
- Network issues
- Database query errors
- Invalid credentials

The current implementation provides a complete foundation that can be easily adapted to connect to your real PostgreSQL database.
