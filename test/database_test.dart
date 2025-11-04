import 'package:flutter_test/flutter_test.dart';
import 'package:project_management_students/services/database_service.dart';
import 'package:project_management_students/services/auth_service.dart';
import 'package:project_management_students/services/student_service.dart';

void main() {
  group('Database Tests', () {
    test('Database initialization should work', () async {
      final databaseService = DatabaseService();
      await databaseService.initialize();
      expect(databaseService.isInitialized, true);
    });

    test('Auth service login should work with demo accounts', () async {
      final databaseService = DatabaseService();
      await databaseService.initialize();
      
      final authService = AuthService();
      
      // Test admin login
      final adminLogin = await authService.login('admin', 'admin123');
      expect(adminLogin, true);
      expect(authService.currentUser?.username, 'admin');
      
      // Test teacher login
      final teacherLogin = await authService.login('teacher1', 'teacher123');
      expect(teacherLogin, true);
      expect(authService.currentUser?.username, 'teacher1');
      
      // Test invalid login
      final invalidLogin = await authService.login('invalid', 'invalid');
      expect(invalidLogin, false);
    });

    test('Student service should return students', () async {
      final databaseService = DatabaseService();
      await databaseService.initialize();
      
      final studentService = StudentService();
      final students = await studentService.getAllStudents();
      
      expect(students, isNotEmpty);
      expect(students.first.fullName, isNotEmpty);
    });
  });
}