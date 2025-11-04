import '../models/score.dart';
import '../database/database_helper.dart';

class ScoreService {
  static final ScoreService _instance = ScoreService._internal();
  factory ScoreService() => _instance;
  ScoreService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<Score>> getAllScores() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Score.fromJson(maps[i]);
    });
  }

  Future<List<Score>> getScoresByStudent(String studentId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Score.fromJson(maps[i]);
    });
  }

  Future<List<Score>> getScoresByClass(String classId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      where: 'classId = ?',
      whereArgs: [classId],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Score.fromJson(maps[i]);
    });
  }

  Future<List<Score>> getScoresBySubject(String subjectId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      where: 'subjectId = ?',
      whereArgs: [subjectId],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Score.fromJson(maps[i]);
    });
  }

  Future<List<Score>> getScoresByTeacher(String teacherId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      where: 'teacherId = ?',
      whereArgs: [teacherId],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Score.fromJson(maps[i]);
    });
  }

  Future<List<Score>> getScoresByStudentAndSubject(String studentId, String subjectId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      where: 'studentId = ? AND subjectId = ?',
      whereArgs: [studentId, subjectId],
      orderBy: 'createdAt DESC',
    );

    return List.generate(maps.length, (i) {
      return Score.fromJson(maps[i]);
    });
  }

  Future<void> addScore(Score score) async {
    final db = await _dbHelper.database;
    await db.insert('scores', score.toJson());
  }

  Future<void> updateScore(Score updatedScore) async {
    final db = await _dbHelper.database;
    await db.update(
      'scores',
      updatedScore.toJson(),
      where: 'id = ?',
      whereArgs: [updatedScore.id],
    );
  }

  Future<void> deleteScore(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'scores',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> calculateSubjectAverage(String studentId, String subjectId, Semester semester) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      where: 'studentId = ? AND subjectId = ? AND semester = ?',
      whereArgs: [studentId, subjectId, semester.name],
    );

    if (maps.isEmpty) return 0.0;

    final scores = List.generate(maps.length, (i) => Score.fromJson(maps[i]));

    // Calculate weighted average based on score types
    double totalWeightedScore = 0.0;
    double totalWeight = 0.0;

    for (final score in scores) {
      double weight;
      switch (score.scoreType) {
        case ScoreType.oral:
          weight = 1.0;
          break;
        case ScoreType.test15min:
          weight = 1.0;
          break;
        case ScoreType.test45min:
          weight = 2.0;
          break;
        case ScoreType.midterm:
          weight = 2.0;
          break;
        case ScoreType.finalExam:
          weight = 3.0;
          break;
      }
      
      totalWeightedScore += score.score * weight;
      totalWeight += weight;
    }

    return totalWeight > 0 ? totalWeightedScore / totalWeight : 0.0;
  }

  Future<double> calculateOverallAverage(String studentId, Semester semester) async {
    final studentScores = await getScoresByStudent(studentId);
    final semesterScores = studentScores.where((score) => score.semester == semester).toList();

    if (semesterScores.isEmpty) return 0.0;

    final subjectAverages = <String, double>{};
    
    // Get unique subjects for this student
    final subjects = semesterScores.map((s) => s.subjectId).toSet();
    
    for (final subjectId in subjects) {
      subjectAverages[subjectId] = await calculateSubjectAverage(studentId, subjectId, semester);
    }

    if (subjectAverages.isEmpty) return 0.0;

    final total = subjectAverages.values.reduce((a, b) => a + b);
    return total / subjectAverages.length;
  }

  Future<Map<String, double>> getClassAverages(String classId, Semester semester) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scores',
      where: 'classId = ? AND semester = ?',
      whereArgs: [classId, semester.name],
    );

    final subjectAverages = <String, List<double>>{};
    
    for (final map in maps) {
      final score = Score.fromJson(map);
      if (!subjectAverages.containsKey(score.subjectName)) {
        subjectAverages[score.subjectName] = [];
      }
      subjectAverages[score.subjectName]!.add(score.score);
    }

    final result = <String, double>{};
    for (final entry in subjectAverages.entries) {
      final average = entry.value.reduce((a, b) => a + b) / entry.value.length;
      result[entry.key] = average;
    }

    return result;
  }

  Future<List<Map<String, dynamic>>> getTopStudentsBySubject(String subjectId, {int limit = 10}) async {
    final subjectScores = await getScoresBySubject(subjectId);
    final studentAverages = <String, double>{};

    // Calculate average for each student
    final students = subjectScores.map((s) => s.studentId).toSet();
    for (final studentId in students) {
      final avg1 = await calculateSubjectAverage(studentId, subjectId, Semester.first);
      final avg2 = await calculateSubjectAverage(studentId, subjectId, Semester.second);
      studentAverages[studentId] = (avg1 + avg2) / 2;
    }

    // Sort and get top students
    final sortedStudents = studentAverages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedStudents.take(limit).map((entry) {
      final studentScore = subjectScores.firstWhere((s) => s.studentId == entry.key);
      return {
        'studentId': entry.key,
        'studentName': studentScore.studentName,
        'average': entry.value,
      };
    }).toList();
  }
}