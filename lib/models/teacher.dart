class Teacher {
  final String id;
  final String teacherCode;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String address;
  final String phone;
  final String email;
  final String qualification;
  final List<String> subjects;
  final List<String> classIds;
  final bool isActive;

  Teacher({
    required this.id,
    required this.teacherCode,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    required this.phone,
    required this.email,
    required this.qualification,
    required this.subjects,
    required this.classIds,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacherCode': teacherCode,
      'fullName': fullName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'address': address,
      'phone': phone,
      'email': email,
      'qualification': qualification,
      'subjects': subjects.join(','),
      'classIds': classIds.join(','),
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'],
      teacherCode: json['teacherCode'],
      fullName: json['fullName'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      gender: json['gender'],
      address: json['address'],
      phone: json['phone'],
      email: json['email'],
      qualification: json['qualification'],
      subjects: json['subjects'].toString().split(',').where((s) => s.isNotEmpty).toList(),
      classIds: json['classIds'].toString().split(',').where((s) => s.isNotEmpty).toList(),
      isActive: json['isActive'] == 1,
    );
  }
}