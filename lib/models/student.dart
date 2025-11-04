class Student {
  final String id;
  final String studentCode;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String address;
  final String phone;
  final String email;
  final String parentName;
  final String parentPhone;
  final String classId;
  final String className;
  final int academicYear;
  final bool isActive;

  Student({
    required this.id,
    required this.studentCode,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    required this.phone,
    required this.email,
    required this.parentName,
    required this.parentPhone,
    required this.classId,
    required this.className,
    required this.academicYear,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentCode': studentCode,
      'fullName': fullName,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'address': address,
      'phone': phone,
      'email': email,
      'parentName': parentName,
      'parentPhone': parentPhone,
      'classId': classId,
      'className': className,
      'academicYear': academicYear,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'],
      studentCode: json['studentCode'],
      fullName: json['fullName'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      gender: json['gender'],
      address: json['address'],
      phone: json['phone'],
      email: json['email'],
      parentName: json['parentName'],
      parentPhone: json['parentPhone'],
      classId: json['classId'],
      className: json['className'],
      academicYear: json['academicYear'],
      isActive: json['isActive'] == 1,
    );
  }

  int get age {
    return DateTime.now().year - dateOfBirth.year;
  }
}