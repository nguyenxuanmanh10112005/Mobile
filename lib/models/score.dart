enum ScoreType { 
  oral,      // Điểm miệng
  test15min, // Kiểm tra 15 phút
  test45min, // Kiểm tra 1 tiết
  midterm,   // Giữa kỳ
  final_exam // Cuối kỳ
}

enum Semester { first, second }

class Score {
  final String id;
  final String studentId;
  final String studentName;
  final String subjectId;
  final String subjectName;
  final String classId;
  final ScoreType scoreType;
  final double score;
  final Semester semester;
  final int academicYear;
  final DateTime createdAt;
  final String teacherId;

  Score({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subjectId,
    required this.subjectName,
    required this.classId,
    required this.scoreType,
    required this.score,
    required this.semester,
    required this.academicYear,
    required this.createdAt,
    required this.teacherId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'classId': classId,
      'scoreType': scoreType.name,
      'score': score,
      'semester': semester.name,
      'academicYear': academicYear,
      'createdAt': createdAt.toIso8601String(),
      'teacherId': teacherId,
    };
  }

  factory Score.fromJson(Map<String, dynamic> json) {
    return Score(
      id: json['id'],
      studentId: json['studentId'],
      studentName: json['studentName'],
      subjectId: json['subjectId'],
      subjectName: json['subjectName'],
      classId: json['classId'],
      scoreType: ScoreType.values.firstWhere((e) => e.name == json['scoreType']),
      score: json['score'].toDouble(),
      semester: Semester.values.firstWhere((e) => e.name == json['semester']),
      academicYear: json['academicYear'],
      createdAt: DateTime.parse(json['createdAt']),
      teacherId: json['teacherId'],
    );
  }

  String get scoreTypeDisplay {
    switch (scoreType) {
      case ScoreType.oral:
        return 'Miệng';
      case ScoreType.test15min:
        return '15 phút';
      case ScoreType.test45min:
        return '1 tiết';
      case ScoreType.midterm:
        return 'Giữa kỳ';
      case ScoreType.final_exam:
        return 'Cuối kỳ';
    }
  }

  String get semesterDisplay {
    return semester == Semester.first ? 'Học kỳ I' : 'Học kỳ II';
  }
}