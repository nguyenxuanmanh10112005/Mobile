import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'services/auth_service.dart';
import 'database/database_helper.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  String _result = 'Nhấn nút để kiểm tra...';
  bool _isLoading = false;

  Future<void> _checkDatabase() async {
    setState(() {
      _isLoading = true;
      _result = 'Đang kiểm tra database...';
    });

    try {
      // Initialize database
      await DatabaseService().initialize();
      
      // Check users table
      final dbHelper = DatabaseHelper();
      final db = await dbHelper.database;
      
      final users = await db.query('users');
      
      String result = '✅ DATABASE KIỂM TRA:\n\n';
      result += 'Số lượng users: ${users.length}\n\n';
      
      for (final user in users) {
        result += 'User: ${user['username']}\n';
        result += '  - ID: ${user['id']}\n';
        result += '  - Password: ${user['password']}\n';
        result += '  - Name: ${user['fullName']}\n';
        result += '  - Role: ${user['role']}\n';
        result += '  - Active: ${user['isActive']}\n\n';
      }
      
      setState(() {
        _result = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = '❌ Lỗi: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testLogin() async {
    setState(() {
      _isLoading = true;
      _result = 'Đang test login...';
    });

    try {
      await DatabaseService().initialize();
      final authService = AuthService();
      
      String result = '🔐 LOGIN TEST:\n\n';
      
      final accounts = [
        {'username': 'admin', 'password': 'admin123'},
        {'username': 'teacher1', 'password': 'teacher123'},
        {'username': 'student1', 'password': 'student123'},
        {'username': 'principal', 'password': 'principal123'},
      ];
      
      for (final account in accounts) {
        final success = await authService.login(
          account['username']!, 
          account['password']!
        );
        
        if (success) {
          final user = authService.currentUser;
          result += '✅ ${account['username']}: THÀNH CÔNG\n';
          result += '   - Tên: ${user?.fullName}\n';
          result += '   - Role: ${user?.role.name}\n';
          result += '   - Email: ${user?.email}\n\n';
        } else {
          result += '❌ ${account['username']}: THẤT BẠI\n\n';
        }
        
        await authService.logout();
      }
      
      setState(() {
        _result = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = '❌ Lỗi: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🐛 Debug Screen'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _checkDatabase,
              child: const Text('🗄️ Kiểm tra Database'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _testLogin,
              child: const Text('🔐 Test Login'),
            ),
            const SizedBox(height: 24),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      _result,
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