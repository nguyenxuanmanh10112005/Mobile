import '../models/subject.dart';
import '../database/database_helper.dart';

class SubjectService {
  static final SubjectService _instance = SubjectService._internal();
  factory SubjectService() => _instance;
  SubjectService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<Subject>> getAllSubjects() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subjects',
      where: 'isActive = 1',
      orderBy: 'subjectName ASC',
    );

    return List.generate(maps.length, (i) {
      return Subject.fromJson(maps[i]);
    });
  }

  Future<Subject?> getSubjectById(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subjects',
      where: 'id = ? AND isActive = 1',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Subject.fromJson(maps.first);
    }
    return null;
  }

  Future<Subject?> getSubjectByCode(String code) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subjects',
      where: 'subjectCode = ? AND isActive = 1',
      whereArgs: [code],
    );

    if (maps.isNotEmpty) {
      return Subject.fromJson(maps.first);
    }
    return null;
  }

  Future<List<Subject>> getSubjectsByGrade(int grade) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'subjects',
      where: 'grade = ? AND isActive = 1',
      whereArgs: [grade],
      orderBy: 'subjectName ASC',
    );

    return List.generate(maps.length, (i) {
      return Subject.fromJson(maps[i]);
    });
  }

  Future<void> addSubject(Subject subject) async {
    final db = await _dbHelper.database;
    await db.insert('subjects', subject.toJson());
  }

  Future<void> updateSubject(Subject updatedSubject) async {
    final db = await _dbHelper.database;
    await db.update(
      'subjects',
      updatedSubject.toJson(),
      where: 'id = ?',
      whereArgs: [updatedSubject.id],
    );
  }

  Future<void> deleteSubject(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'subjects',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Subject>> searchSubjects(String query) async {
    if (query.isEmpty) return await getAllSubjects();
    
    final db = await _dbHelper.database;
    final lowerQuery = query.toLowerCase();
    final List<Map<String, dynamic>> maps = await db.query(
      'subjects',
      where: '''isActive = 1 AND (
        LOWER(subjectName) LIKE ? OR 
        LOWER(subjectCode) LIKE ?
      )''',
      whereArgs: ['%$lowerQuery%', '%$lowerQuery%'],
      orderBy: 'subjectName ASC',
    );

    return List.generate(maps.length, (i) {
      return Subject.fromJson(maps[i]);
    });
  }

  Future<Map<String, int>> getSubjectStatistics() async {
    final db = await _dbHelper.database;
    final stats = <String, int>{};
    
    // Count by grade
    final gradeResults = await db.rawQuery('''
      SELECT grade, COUNT(*) as count 
      FROM subjects 
      WHERE isActive = 1 
      GROUP BY grade
    ''');
    
    for (final row in gradeResults) {
      final grade = row['grade'] as int;
      final count = row['count'] as int;
      stats['Khối $grade'] = count;
    }
    
    // Total count
    final totalResult = await db.rawQuery('''
      SELECT COUNT(*) as total 
      FROM subjects 
      WHERE isActive = 1
    ''');
    
    stats['Tổng số'] = totalResult.first['total'] as int;
    
    return stats;
  }
}