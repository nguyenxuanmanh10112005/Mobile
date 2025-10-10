import '../models/student.dart';

class StudentService {
  static final StudentService _instance = StudentService._internal();
  factory StudentService() => _instance;
  StudentService._internal();

  final List<Student> _students = [
    Student(
      id: '1',
      studentCode: 'HS001',
      fullName: 'Nguyễn Văn An',
      dateOfBirth: DateTime(2006, 3, 15),
      gender: 'Nam',
      address: '123 Đường ABC, Quận 1, TP.HCM',
      phone: '0123456789',
      email: 'an.nguyen@student.school.edu.vn',
      parentName: 'Nguyễn Văn Bình',
      parentPhone: '0987654321',
      classId: '1',
      className: '10A1',
      academicYear: 2024,
    ),
    Student(
      id: '2',
      studentCode: 'HS002',
      fullName: 'Trần Thị Bình',
      dateOfBirth: DateTime(2005, 7, 22),
      gender: 'Nữ',
      address: '456 Đường DEF, Quận 2, TP.HCM',
      phone: '0369852147',
      email: 'binh.tran@student.school.edu.vn',
      parentName: 'Trần Văn Cường',
      parentPhone: '0147258369',
      classId: '2',
      className: '11A1',
      academicYear: 2024,
    ),
    Student(
      id: '3',
      studentCode: 'HS003',
      fullName: 'Lê Văn Cường',
      dateOfBirth: DateTime(2004, 12, 8),
      gender: 'Nam',
      address: '789 Đường GHI, Quận 3, TP.HCM',
      phone: '0258147369',
      email: 'cuong.le@student.school.edu.vn',
      parentName: 'Lê Thị Dung',
      parentPhone: '0963852741',
      classId: '3',
      className: '12A1',
      academicYear: 2024,
    ),
  ];

  List<Student> getAllStudents() {
    return List.from(_students);
  }

  Student? getStudentById(String id) {
    try {
      return _students.firstWhere((student) => student.id == id);
    } catch (e) {
      return null;
    }
  }

  Student? getStudentByCode(String code) {
    try {
      return _students.firstWhere((student) => student.studentCode == code);
    } catch (e) {
      return null;
    }
  }

  List<Student> getStudentsByClass(String classId) {
    return _students.where((student) => student.classId == classId).toList();
  }

  List<Student> getStudentsByGrade(int grade) {
    return _students.where((student) {
      // Extract grade from class name (e.g., "10A1" -> 10)
      final classGrade = int.tryParse(student.className.substring(0, 2));
      return classGrade == grade;
    }).toList();
  }

  void addStudent(Student student) {
    _students.add(student);
  }

  void updateStudent(Student updatedStudent) {
    final index = _students.indexWhere((student) => student.id == updatedStudent.id);
    if (index != -1) {
      _students[index] = updatedStudent;
    }
  }

  void deleteStudent(String id) {
    _students.removeWhere((student) => student.id == id);
  }

  List<Student> searchStudents(String query) {
    if (query.isEmpty) return getAllStudents();
    
    final lowerQuery = query.toLowerCase();
    return _students.where((student) {
      return student.fullName.toLowerCase().contains(lowerQuery) ||
             student.studentCode.toLowerCase().contains(lowerQuery) ||
             student.email.toLowerCase().contains(lowerQuery) ||
             student.className.toLowerCase().contains(lowerQuery) ||
             student.phone.contains(query);
    }).toList();
  }

  Map<String, int> getStudentStatistics() {
    final stats = <String, int>{};
    
    // Count by grade
    for (final student in _students) {
      final grade = student.className.substring(0, 2);
      stats['Khối $grade'] = (stats['Khối $grade'] ?? 0) + 1;
    }
    
    // Count by gender
    final maleCount = _students.where((s) => s.gender == 'Nam').length;
    final femaleCount = _students.where((s) => s.gender == 'Nữ').length;
    
    stats['Nam'] = maleCount;
    stats['Nữ'] = femaleCount;
    stats['Tổng số'] = _students.length;
    
    return stats;
  }

  List<Student> getTopStudents({int limit = 10}) {
    // This would normally be based on GPA or scores
    // For now, just return first N students
    return _students.take(limit).toList();
  }
}