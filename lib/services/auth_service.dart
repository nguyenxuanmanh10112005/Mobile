import '../models/user.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  
  // Mock users for demo
  final List<User> _users = [
    User(
      id: '1',
      username: 'admin',
      password: 'admin123',
      fullName: 'Quản trị viên',
      email: 'admin@school.edu.vn',
      phone: '0123456789',
      role: UserRole.admin,
      createdAt: DateTime.now(),
    ),
    User(
      id: '2',
      username: 'teacher1',
      password: 'teacher123',
      fullName: 'Nguyễn Văn Giáo',
      email: 'giao.nguyen@school.edu.vn',
      phone: '0987654321',
      role: UserRole.teacher,
      createdAt: DateTime.now(),
    ),
    User(
      id: '3',
      username: 'student1',
      password: 'student123',
      fullName: 'Trần Thị Học',
      email: 'hoc.tran@student.school.edu.vn',
      phone: '0369852147',
      role: UserRole.student,
      createdAt: DateTime.now(),
    ),
    User(
      id: '4',
      username: 'principal',
      password: 'principal123',
      fullName: 'Lê Văn Hiệu',
      email: 'hieu.le@school.edu.vn',
      phone: '0147258369',
      role: UserRole.principal,
      createdAt: DateTime.now(),
    ),
  ];

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> login(String username, String password) async {
    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));
    
    try {
      final user = _users.firstWhere(
        (u) => u.username == username && u.password == password && u.isActive,
      );
      _currentUser = user;
      return true;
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
    
    // In real app, this would update the database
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
  }
}