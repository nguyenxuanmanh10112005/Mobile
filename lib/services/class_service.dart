import '../models/class.dart';
import '../models/student.dart';
import '../database/database_helper.dart';
import 'student_service.dart';

class ClassService {
  static final ClassService _instance = ClassService._internal();
  factory ClassService() => _instance;
  ClassService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  final StudentService _studentService = StudentService();

  Future<List<SchoolClass>> getAllClasses() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'classes',
      where: 'isActive = 1',
      orderBy: 'grade ASC, className ASC',
    );

    // Get all students to calculate real student counts
    final allStudents = await _studentService.getAllStudents();
    
    return List.generate(maps.length, (i) {
      final classData = maps[i];
      final classId = classData['id'] as String;
      
      // Count actual students in this class
      final studentsInClass = allStudents.where((student) => 
        student.classId == classId
      ).length;
      
      // Update the currentStudents with real count
      classData['currentStudents'] = studentsInClass;
      
      return SchoolClass.fromJson(classData);
    });
  }

  Future<SchoolClass?> getClassById(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'classes',
      where: 'id = ? AND isActive = 1',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      final classData = maps.first;
      
      // Count actual students in this class
      final studentsInClass = await _studentService.getStudentsByClass(id);
      classData['currentStudents'] = studentsInClass.length;
      
      return SchoolClass.fromJson(classData);
    }
    return null;
  }

  Future<SchoolClass?> getClassByName(String className) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'classes',
      where: 'className = ? AND isActive = 1',
      whereArgs: [className],
    );

    if (maps.isNotEmpty) {
      return SchoolClass.fromJson(maps.first);
    }
    return null;
  }

  Future<List<SchoolClass>> getClassesByGrade(int grade) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'classes',
      where: 'grade = ? AND isActive = 1',
      whereArgs: [grade],
      orderBy: 'className ASC',
    );

    return List.generate(maps.length, (i) {
      return SchoolClass.fromJson(maps[i]);
    });
  }

  Future<List<SchoolClass>> getClassesByTeacher(String teacherId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'classes',
      where: 'homeroomTeacherId = ? AND isActive = 1',
      whereArgs: [teacherId],
      orderBy: 'className ASC',
    );

    return List.generate(maps.length, (i) {
      return SchoolClass.fromJson(maps[i]);
    });
  }

  Future<void> addClass(SchoolClass schoolClass) async {
    final db = await _dbHelper.database;
    await db.insert('classes', schoolClass.toJson());
  }

  Future<void> updateClass(SchoolClass updatedClass) async {
    final db = await _dbHelper.database;
    await db.update(
      'classes',
      updatedClass.toJson(),
      where: 'id = ?',
      whereArgs: [updatedClass.id],
    );
  }

  Future<void> deleteClass(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      'classes',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<SchoolClass>> searchClasses(String query) async {
    if (query.isEmpty) return await getAllClasses();
    
    final db = await _dbHelper.database;
    final lowerQuery = query.toLowerCase();
    final List<Map<String, dynamic>> maps = await db.query(
      'classes',
      where: '''isActive = 1 AND (
        LOWER(className) LIKE ? OR 
        LOWER(homeroomTeacherName) LIKE ? OR 
        CAST(grade AS TEXT) LIKE ?
      )''',
      whereArgs: ['%$lowerQuery%', '%$lowerQuery%', '%$query%'],
      orderBy: 'grade ASC, className ASC',
    );

    return List.generate(maps.length, (i) {
      return SchoolClass.fromJson(maps[i]);
    });
  }

  Future<Map<String, dynamic>> getClassStatistics() async {
    final stats = <String, dynamic>{};
    
    // Get all classes and students for real-time calculation
    final allClasses = await getAllClasses(); // This now includes real student counts
    final allStudents = await _studentService.getAllStudents();
    
    // Count classes by grade
    final gradeClassCounts = <int, int>{};
    final gradeStudentCounts = <int, int>{};
    
    for (final schoolClass in allClasses) {
      gradeClassCounts[schoolClass.grade] = (gradeClassCounts[schoolClass.grade] ?? 0) + 1;
    }
    
    // Count students by grade from actual student data
    for (final student in allStudents) {
      // Extract grade from className (e.g., "10A1" -> 10)
      final gradeMatch = RegExp(r'^(\d+)').firstMatch(student.className);
      if (gradeMatch != null) {
        final grade = int.parse(gradeMatch.group(1)!);
        gradeStudentCounts[grade] = (gradeStudentCounts[grade] ?? 0) + 1;
      }
    }
    
    // Add grade statistics
    for (final grade in [10, 11, 12]) {
      stats['Lớp khối $grade'] = gradeClassCounts[grade] ?? 0;
      stats['HS khối $grade'] = gradeStudentCounts[grade] ?? 0;
    }
    
    // Total statistics
    stats['Tổng số lớp'] = allClasses.length;
    stats['Tổng học sinh'] = allStudents.length;
    
    // Calculate total capacity and occupancy
    final totalCapacity = allClasses.fold<int>(0, (sum, c) => sum + c.maxStudents);
    final totalStudents = allStudents.length;
    
    stats['Tổng sức chứa'] = totalCapacity;
    stats['Tỷ lệ lấp đầy'] = totalCapacity > 0 ? (totalStudents / totalCapacity * 100).round() : 0;
    
    // Average students per class
    stats['TB HS/lớp'] = allClasses.isNotEmpty ? (totalStudents / allClasses.length).round() : 0;
    
    // Count full and nearly full classes
    int fullClasses = 0;
    int nearlyFullClasses = 0;
    
    for (final schoolClass in allClasses) {
      final occupancyRate = schoolClass.maxStudents > 0 
          ? schoolClass.currentStudents / schoolClass.maxStudents 
          : 0.0;
      
      if (occupancyRate >= 1.0) {
        fullClasses++;
      } else if (occupancyRate >= 0.9) {
        nearlyFullClasses++;
      }
    }
    
    stats['Lớp đầy'] = fullClasses;
    stats['Lớp gần đầy'] = nearlyFullClasses;
    
    return stats;
  }

  /// Get detailed information about a specific class
  Future<Map<String, dynamic>> getClassDetails(String classId) async {
    final schoolClass = await getClassById(classId);
    if (schoolClass == null) return {};
    
    final studentsInClass = await _studentService.getStudentsByClass(classId);
    
    // Gender distribution
    final maleCount = studentsInClass.where((s) => s.gender == 'Nam').length;
    final femaleCount = studentsInClass.where((s) => s.gender == 'Nữ').length;
    
    // Age distribution
    final now = DateTime.now();
    final ages = studentsInClass.map((s) => now.year - s.dateOfBirth.year).toList();
    final avgAge = ages.isNotEmpty ? ages.reduce((a, b) => a + b) / ages.length : 0;
    
    return {
      'class': schoolClass,
      'totalStudents': studentsInClass.length,
      'maleStudents': maleCount,
      'femaleStudents': femaleCount,
      'averageAge': avgAge.round(),
      'students': studentsInClass,
      'occupancyRate': schoolClass.maxStudents > 0 
          ? studentsInClass.length / schoolClass.maxStudents 
          : 0.0,
    };
  }
  
  /// Get students in a specific class
  Future<List<Student>> getStudentsInClass(String classId) async {
    return await _studentService.getStudentsByClass(classId);
  }
  
  /// Update student count automatically when students are added/removed
  /// This method is no longer needed as we calculate real-time from students table
  @Deprecated('Student counts are now calculated in real-time from students table')
  Future<void> updateStudentCount(String classId, int newCount) async {
    // This method is deprecated - student counts are now calculated automatically
    // from the students table in real-time
  }
  
  /// Refresh all class student counts (for migration purposes)
  Future<void> refreshAllStudentCounts() async {
    final db = await _dbHelper.database;
    final allClasses = await db.query('classes', where: 'isActive = 1');
    
    for (final classData in allClasses) {
      final classId = classData['id'] as String;
      final studentsInClass = await _studentService.getStudentsByClass(classId);
      
      await db.update(
        'classes',
        {'currentStudents': studentsInClass.length},
        where: 'id = ?',
        whereArgs: [classId],
      );
    }
  }
}