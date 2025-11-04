class SchoolClass {
  final String id;
  final String className;
  final int grade;
  final String homeroomTeacherId;
  final String homeroomTeacherName;
  final int academicYear;
  final int maxStudents;
  final int currentStudents;
  final bool isActive;

  SchoolClass({
    required this.id,
    required this.className,
    required this.grade,
    required this.homeroomTeacherId,
    required this.homeroomTeacherName,
    required this.academicYear,
    this.maxStudents = 40,
    this.currentStudents = 0,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'className': className,
      'grade': grade,
      'homeroomTeacherId': homeroomTeacherId,
      'homeroomTeacherName': homeroomTeacherName,
      'academicYear': academicYear,
      'maxStudents': maxStudents,
      'currentStudents': currentStudents,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory SchoolClass.fromJson(Map<String, dynamic> json) {
    return SchoolClass(
      id: json['id'],
      className: json['className'],
      grade: json['grade'],
      homeroomTeacherId: json['homeroomTeacherId'],
      homeroomTeacherName: json['homeroomTeacherName'],
      academicYear: json['academicYear'],
      maxStudents: json['maxStudents'] ?? 40,
      currentStudents: json['currentStudents'] ?? 0,
      isActive: json['isActive'] == 1,
    );
  }

  bool get isFull => currentStudents >= maxStudents;
  double get occupancyRate => currentStudents / maxStudents;
}