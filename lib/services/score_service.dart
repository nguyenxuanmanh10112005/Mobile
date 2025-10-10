import '../models/score.dart';

class ScoreService {
  static final ScoreService _instance = ScoreService._internal();
  factory ScoreService() => _instance;
  ScoreService._internal();

  final List<Score> _scores = [
    // Student 1 - Nguyễn Văn An - Toán
    Score(id: '1', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '1', subjectName: 'Toán', classId: '1', scoreType: ScoreType.oral, score: 8.5, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '2', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '1', subjectName: 'Toán', classId: '1', scoreType: ScoreType.test15min, score: 7.5, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '3', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '1', subjectName: 'Toán', classId: '1', scoreType: ScoreType.test45min, score: 8.0, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '4', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '1', subjectName: 'Toán', classId: '1', scoreType: ScoreType.midterm, score: 8.5, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '5', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '1', subjectName: 'Toán', classId: '1', scoreType: ScoreType.final_exam, score: 9.0, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    
    // Student 1 - Nguyễn Văn An - Văn
    Score(id: '6', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '2', subjectName: 'Văn', classId: '1', scoreType: ScoreType.oral, score: 9.0, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '3'),
    Score(id: '7', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '2', subjectName: 'Văn', classId: '1', scoreType: ScoreType.test15min, score: 8.5, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '3'),
    Score(id: '8', studentId: '1', studentName: 'Nguyễn Văn An', subjectId: '2', subjectName: 'Văn', classId: '1', scoreType: ScoreType.final_exam, score: 8.8, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '3'),
    
    // Student 2 - Trần Thị Bình - Toán
    Score(id: '9', studentId: '2', studentName: 'Trần Thị Bình', subjectId: '1', subjectName: 'Toán', classId: '2', scoreType: ScoreType.oral, score: 7.5, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '10', studentId: '2', studentName: 'Trần Thị Bình', subjectId: '1', subjectName: 'Toán', classId: '2', scoreType: ScoreType.test15min, score: 8.0, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '11', studentId: '2', studentName: 'Trần Thị Bình', subjectId: '1', subjectName: 'Toán', classId: '2', scoreType: ScoreType.final_exam, score: 8.2, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    
    // Student 3 - Lê Văn Cường - Toán
    Score(id: '12', studentId: '3', studentName: 'Lê Văn Cường', subjectId: '1', subjectName: 'Toán', classId: '3', scoreType: ScoreType.oral, score: 9.5, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '13', studentId: '3', studentName: 'Lê Văn Cường', subjectId: '1', subjectName: 'Toán', classId: '3', scoreType: ScoreType.test15min, score: 9.0, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
    Score(id: '14', studentId: '3', studentName: 'Lê Văn Cường', subjectId: '1', subjectName: 'Toán', classId: '3', scoreType: ScoreType.final_exam, score: 9.2, semester: Semester.first, academicYear: 2024, createdAt: DateTime.now(), teacherId: '2'),
  ];

  List<Score> getAllScores() {
    return List.from(_scores);
  }

  List<Score> getScoresByStudent(String studentId) {
    return _scores.where((score) => score.studentId == studentId).toList();
  }

  List<Score> getScoresByClass(String classId) {
    return _scores.where((score) => score.classId == classId).toList();
  }

  List<Score> getScoresBySubject(String subjectId) {
    return _scores.where((score) => score.subjectId == subjectId).toList();
  }

  List<Score> getScoresByTeacher(String teacherId) {
    return _scores.where((score) => score.teacherId == teacherId).toList();
  }

  List<Score> getScoresByStudentAndSubject(String studentId, String subjectId) {
    return _scores.where((score) => 
      score.studentId == studentId && score.subjectId == subjectId
    ).toList();
  }

  void addScore(Score score) {
    _scores.add(score);
  }

  void updateScore(Score updatedScore) {
    final index = _scores.indexWhere((score) => score.id == updatedScore.id);
    if (index != -1) {
      _scores[index] = updatedScore;
    }
  }

  void deleteScore(String id) {
    _scores.removeWhere((score) => score.id == id);
  }

  double calculateSubjectAverage(String studentId, String subjectId, Semester semester) {
    final scores = _scores.where((score) => 
      score.studentId == studentId && 
      score.subjectId == subjectId && 
      score.semester == semester
    ).toList();

    if (scores.isEmpty) return 0.0;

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
        case ScoreType.final_exam:
          weight = 3.0;
          break;
      }
      
      totalWeightedScore += score.score * weight;
      totalWeight += weight;
    }

    return totalWeight > 0 ? totalWeightedScore / totalWeight : 0.0;
  }

  double calculateOverallAverage(String studentId, Semester semester) {
    final studentScores = getScoresByStudent(studentId)
        .where((score) => score.semester == semester)
        .toList();

    if (studentScores.isEmpty) return 0.0;

    final subjectAverages = <String, double>{};
    
    // Get unique subjects for this student
    final subjects = studentScores.map((s) => s.subjectId).toSet();
    
    for (final subjectId in subjects) {
      subjectAverages[subjectId] = calculateSubjectAverage(studentId, subjectId, semester);
    }

    if (subjectAverages.isEmpty) return 0.0;

    final total = subjectAverages.values.reduce((a, b) => a + b);
    return total / subjectAverages.length;
  }

  Map<String, double> getClassAverages(String classId, Semester semester) {
    final classScores = getScoresByClass(classId)
        .where((score) => score.semester == semester)
        .toList();

    final subjectAverages = <String, List<double>>{};
    
    for (final score in classScores) {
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

  List<Map<String, dynamic>> getTopStudentsBySubject(String subjectId, {int limit = 10}) {
    final subjectScores = getScoresBySubject(subjectId);
    final studentAverages = <String, double>{};

    // Calculate average for each student
    final students = subjectScores.map((s) => s.studentId).toSet();
    for (final studentId in students) {
      final avg1 = calculateSubjectAverage(studentId, subjectId, Semester.first);
      final avg2 = calculateSubjectAverage(studentId, subjectId, Semester.second);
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