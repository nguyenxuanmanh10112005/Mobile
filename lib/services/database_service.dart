import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';

// Conditional imports for platform-specific implementations
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (!_isInitialized) {
      try {
        // Check if running on web
        if (kIsWeb) {
          // For web, just mark as initialized (no SQLite)
          _isInitialized = true;
          debugPrint('Web platform - skipping SQLite initialization');
          return;
        }

        // For mobile/desktop platforms
        try {
          // Initialize FFI for desktop platforms
          if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
            sqfliteFfiInit();
            databaseFactory = databaseFactoryFfi;
          }
          
          await _dbHelper.database; // This will create and initialize the database
          _isInitialized = true;
          debugPrint('Database initialized successfully');
        } catch (e) {
          debugPrint('Database initialization error: $e');
          // Don't rethrow on mobile - let app continue
          _isInitialized = true;
        }
      } catch (e) {
        debugPrint('Platform detection error: $e');
        _isInitialized = true; // Continue anyway
      }
    }
  }

  bool get isInitialized => _isInitialized;
}