import '../models/user.dart';
import '../database/database_helper.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> login(String username, String password) async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));
    
    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'username = ? AND password = ? AND isActive = 1',
        whereArgs: [username, password],
      );

      if (maps.isNotEmpty) {
        _currentUser = User.fromJson(maps.first);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
  }

  bool hasRole(UserRole role) {
    return _currentUser?.role == role;
  }

  bool hasAnyRole(List<UserRole> roles) {
    return _currentUser != null && roles.contains(_currentUser!.role);
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (_currentUser == null) return false;
    
    if (_currentUser!.password != oldPassword) return false;
    
    try {
      final db = await _dbHelper.database;
      await db.update(
        'users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [_currentUser!.id],
      );
      
      final updatedUser = User(
        id: _currentUser!.id,
        username: _currentUser!.username,
        password: newPassword,
        fullName: _currentUser!.fullName,
        email: _currentUser!.email,
        phone: _currentUser!.phone,
        role: _currentUser!.role,
        isActive: _currentUser!.isActive,
        createdAt: _currentUser!.createdAt,
      );
      
      _currentUser = updatedUser;
      return true;
    } catch (e) {
      return false;
    }
  }
}