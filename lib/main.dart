import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'screens/login_screen.dart';
import 'utils/app_colors.dart';
import 'debug_screen.dart';

/// Entry point của ứng dụng Hệ thống Quản lý Học sinh THPT
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Khởi tạo database với error handling
  try {
    await DatabaseService().initialize();
  } catch (e) {
    // Log error but continue - app should still work
    debugPrint('Database initialization warning: $e');
  }
  
  runApp(const HighSchoolManagementApp());
}

/// Widget chính của ứng dụng
class HighSchoolManagementApp extends StatelessWidget {
  const HighSchoolManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hệ thống Quản lý Học sinh THPT',
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _showDebug = false;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _checkSystemHealth();
  }

  Future<void> _checkSystemHealth() async {
    try {
      // Verify database service
      final dbService = DatabaseService();
      if (!dbService.isInitialized) {
        await dbService.initialize();
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showDebug) {
      return const DebugScreen();
    }

    if (_hasError) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('System Error'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Hệ thống gặp lỗi',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _hasError = false;
                      _errorMessage = '';
                    });
                    _checkSystemHealth();
                  },
                  child: const Text('Thử lại'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _showDebug = true;
                    });
                  },
                  child: const Text('Debug Mode'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hệ thống Quản lý Học sinh THPT'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              setState(() {
                _showDebug = true;
              });
            },
            tooltip: 'Debug Mode',
          ),
        ],
      ),
      body: const SafeArea(
        child: LoginScreen(),
      ),
    );
  }
}
