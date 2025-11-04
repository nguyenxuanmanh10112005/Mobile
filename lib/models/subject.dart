class Subject {
  final String id;
  final String subjectCode;
  final String subjectName;
  final int grade;
  final bool isActive;

  Subject({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.grade,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'grade': grade,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      subjectCode: json['subjectCode'],
      subjectName: json['subjectName'],
      grade: json['grade'],
      isActive: json['isActive'] == 1,
    );
  }
}