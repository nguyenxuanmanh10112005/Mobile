import '../models/teacher.dart';
import '../database/database_helper.dart';

class TeacherService {
  static final TeacherService _instance = TeacherService._internal();
  factory TeacherService() => _instance;
  TeacherService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<Teacher>> getAllTeachers() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'teachers',
      where: 'isActive = 1',
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Teacher.fromJson(maps[i]);
    });
  }

  Future<Teacher?> getTeacherById(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'teachers',
      where: 'id = ? AND isActive = 1',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Teacher.fromJson(maps.first);
    }
    return null;
  }

  Future<Teacher?> getTeacherByCode(String code) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'teachers',
      where: 'teacherCode = ? AND isActive = 1',
      whereArgs: [code],
    );

    if (maps.isNotEmpty) {
      return Teacher.fromJson(maps.first);
    }
    return null;
  }

  Future<List<Teacher>> getTeachersBySubject(String subject) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'teachers',
      where: 'subjects LIKE ? AND isActive = 1',
      whereArgs: ['%$subject%'],
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Teacher.fromJson(maps[i]);
    });
  }

  Future<List<Teacher>> getTeachersByClass(String classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'teachers',
      where: 'classIds LIKE ? AND isActive = 1',
      whereArgs: ['%$classId%'],
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Teacher.fromJson(maps[i]);
    });
  }

  Future<void> addTeacher(Teacher teacher) async {
    final db = await _dbHelper.database;
    await db.insert('teachers', teacher.toJson());
  }

  Future<void> updateTeacher(Teacher updatedTeacher) async {
    final db = await _dbHelper.database;
    await db.update(
      'teachers',
      updatedTeacher.toJson(),
      where: 'id = ?',
      whereArgs: [updatedTeacher.id],
    );
  }

  Future<void> deleteTeacher(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'teachers',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Teacher>> searchTeachers(String query) async {
    if (query.isEmpty) return await getAllTeachers();
    
    final db = await _dbHelper.database;
    final lowerQuery = query.toLowerCase();
    final List<Map<String, dynamic>> maps = await db.query(
      'teachers',
      where: '''isActive = 1 AND (
        LOWER(fullName) LIKE ? OR 
        LOWER(teacherCode) LIKE ? OR 
        LOWER(email) LIKE ? OR 
        LOWER(subjects) LIKE ? OR 
        phone LIKE ?
      )''',
      whereArgs: ['%$lowerQuery%', '%$lowerQuery%', '%$lowerQuery%', '%$lowerQuery%', '%$query%'],
      orderBy: 'fullName ASC',
    );

    return List.generate(maps.length, (i) {
      return Teacher.fromJson(maps[i]);
    });
  }

  Future<Map<String, int>> getTeacherStatistics() async {
    final db = await _dbHelper.database;
    final stats = <String, int>{};
    
    // Count by gender
    final genderResults = await db.rawQuery('''
      SELECT gender, COUNT(*) as count 
      FROM teachers 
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
      FROM teachers 
      WHERE isActive = 1
    ''');
    
    stats['Tổng số'] = totalResult.first['total'] as int;
    
    return stats;
  }

  Future<List<Teacher>> getTopTeachers({int limit = 10}) async {
    // This would normally be based on performance metrics
    // For now, just return first N teachers
    final teachers = await getAllTeachers();
    return teachers.take(limit).toList();
  }
}