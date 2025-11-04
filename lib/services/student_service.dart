import '../models/student.dart';
import '../database/database_helper.dart';

class StudentService {
  static final StudentService _instance = StudentService._internal();
  factory StudentService() => _instance;
  StudentService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<Student>> getAllStudents() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'isActive = 1',
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Student.fromJson(maps[i]);
    });
  }

  Future<Student?> getStudentById(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'id = ? AND isActive = 1',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Student.fromJson(maps.first);
    }
    return null;
  }

  Future<Student?> getStudentByCode(String code) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'studentCode = ? AND isActive = 1',
      whereArgs: [code],
    );

    if (maps.isNotEmpty) {
      return Student.fromJson(maps.first);
    }
    return null;
  }

  Future<List<Student>> getStudentsByClass(String classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'classId = ? AND isActive = 1',
      whereArgs: [classId],
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Student.fromJson(maps[i]);
    });
  }

  Future<List<Student>> getStudentsByGrade(int grade) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'className LIKE ? AND isActive = 1',
      whereArgs: ['$grade%'],
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Student.fromJson(maps[i]);
    });
  }

  Future<void> addStudent(Student student) async {
    final db = await _dbHelper.database;
    await db.insert('students', student.toJson());
  }

  Future<void> updateStudent(Student updatedStudent) async {
    final db = await _dbHelper.database;
    await db.update(
      'students',
      updatedStudent.toJson(),
      where: 'id = ?',
      whereArgs: [updatedStudent.id],
    );
  }

  Future<void> deleteStudent(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'students',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Student>> searchStudents(String query) async {
    if (query.isEmpty) return await getAllStudents();
    
    final db = await _dbHelper.database;
    final lowerQuery = query.toLowerCase();
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: '''isActive = 1 AND (
        LOWER(fullName) LIKE ? OR 
        LOWER(studentCode) LIKE ? OR 
        LOWER(email) LIKE ? OR 
        LOWER(className) LIKE ? OR 
        phone LIKE ?
      )''',
      whereArgs: ['%$lowerQuery%', '%$lowerQuery%', '%$lowerQuery%', '%$lowerQuery%', '%$query%'],
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Student.fromJson(maps[i]);
    });
  }

  Future<Map<String, int>> getStudentStatistics() async {
    final db = await _dbHelper.database;
    final stats = <String, int>{};
    
    // Count by grade
    final gradeResults = await db.rawQuery('''
      SELECT SUBSTR(className, 1, 2) as grade, COUNT(*) as count 
      FROM students 
      WHERE isActive = 1 
      GROUP BY SUBSTR(className, 1, 2)
    ''');
    
    for (final row in gradeResults) {
      final grade = row['grade'] as String;
      final count = row['count'] as int;
      stats['Khối $grade'] = count;
    }
    
    // Count by gender
    final genderResults = await db.rawQuery('''
      SELECT gender, COUNT(*) as count 
      FROM students 
      WHERE isActive = 1 
      GROUP BY gender
    ''');
    
    for (final row in genderResults) {
      final gender = row['gender'] as String;
      final count = row['count'] as int;
      stats[gender] = count;
    }
    
    // Total count
    final totalResult = await db.rawQuery('''
      SELECT COUNT(*) as total 
      FROM students 
      WHERE isActive = 1
    ''');
    
    stats['Tổng số'] = totalResult.first['total'] as int;
    
    return stats;
  }

  Future<List<Student>> getTopStudents({int limit = 10}) async {
    // This would normally be based on GPA or scores
    // For now, just return first N students
    final students = await getAllStudents();
    return students.take(limit).toList();
  }
}