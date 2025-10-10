class Subject {
  final String id;
  final String subjectCode;
  final String subjectName;
  final int credits;
  final String description;
  final bool isRequired;
  final List<int> grades; // Khối lớp áp dụng (10, 11, 12)

  Subject({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.credits,
    this.description = '',
    this.isRequired = true,
    required this.grades,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'credits': credits,
      'description': description,
      'isRequired': isRequired,
      'grades': grades,
    };
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'],
      subjectCode: json['subjectCode'],
      subjectName: json['subjectName'],
      credits: json['credits'],
      description: json['description'] ?? '',
      isRequired: json['isRequired'] ?? true,
      grades: List<int>.from(json['grades']),
    );
  }
}