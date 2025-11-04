import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'school_management.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        fullName TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        role TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL
      )
    ''');

    // Students table
    await db.execute('''
      CREATE TABLE students (
        id TEXT PRIMARY KEY,
        studentCode TEXT UNIQUE NOT NULL,
        fullName TEXT NOT NULL,
        dateOfBirth TEXT NOT NULL,
        gender TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        parentName TEXT NOT NULL,
        parentPhone TEXT NOT NULL,
        classId TEXT NOT NULL,
        className TEXT NOT NULL,
        academicYear INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Teachers table
    await db.execute('''
      CREATE TABLE teachers (
        id TEXT PRIMARY KEY,
        teacherCode TEXT UNIQUE NOT NULL,
        fullName TEXT NOT NULL,
        dateOfBirth TEXT NOT NULL,
        gender TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        qualification TEXT NOT NULL,
        subjects TEXT NOT NULL,
        classIds TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Classes table
    await db.execute('''
      CREATE TABLE classes (
        id TEXT PRIMARY KEY,
        className TEXT UNIQUE NOT NULL,
        grade INTEGER NOT NULL,
        homeroomTeacherId TEXT NOT NULL,
        homeroomTeacherName TEXT NOT NULL,
        academicYear INTEGER NOT NULL,
        maxStudents INTEGER NOT NULL DEFAULT 40,
        currentStudents INTEGER NOT NULL DEFAULT 0,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Subjects table
    await db.execute('''
      CREATE TABLE subjects (
        id TEXT PRIMARY KEY,
        subjectCode TEXT UNIQUE NOT NULL,
        subjectName TEXT NOT NULL,
        grade INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Scores table
    await db.execute('''
      CREATE TABLE scores (
        id TEXT PRIMARY KEY,
        studentId TEXT NOT NULL,
        studentName TEXT NOT NULL,
        subjectId TEXT NOT NULL,
        subjectName TEXT NOT NULL,
        classId TEXT NOT NULL,
        scoreType TEXT NOT NULL,
        score REAL NOT NULL,
        semester TEXT NOT NULL,
        academicYear INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        teacherId TEXT NOT NULL,
        FOREIGN KEY (studentId) REFERENCES students (id),
        FOREIGN KEY (subjectId) REFERENCES subjects (id),
        FOREIGN KEY (classId) REFERENCES classes (id),
        FOREIGN KEY (teacherId) REFERENCES teachers (id)
      )
    ''');

    // Insert initial data
    await _insertInitialData(db);
  }

  Future<void> _insertInitialData(Database db) async {
    // Insert default users
    await db.insert('users', {
      'id': '1',
      'username': 'admin',
      'password': 'admin123',
      'fullName': 'Quản trị viên',
      'email': 'admin@school.edu.vn',
      'phone': '0123456789',
      'role': 'admin',
      'isActive': 1,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await db.insert('users', {
      'id': '2',
      'username': 'teacher1',
      'password': 'teacher123',
      'fullName': 'Nguyễn Văn Giáo',
      'email': 'giao.nguyen@school.edu.vn',
      'phone': '0987654321',
      'role': 'teacher',
      'isActive': 1,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await db.insert('users', {
      'id': '3',
      'username': 'student1',
      'password': 'student123',
      'fullName': 'Trần Thị Học',
      'email': 'hoc.tran@student.school.edu.vn',
      'phone': '0369852147',
      'role': 'student',
      'isActive': 1,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await db.insert('users', {
      'id': '4',
      'username': 'principal',
      'password': 'principal123',
      'fullName': 'Lê Văn Hiệu',
      'email': 'hieu.le@school.edu.vn',
      'phone': '0147258369',
      'role': 'principal',
      'isActive': 1,
      'createdAt': DateTime.now().toIso8601String(),
    });

    // Insert default subjects
    final subjects = [
      {'id': '1', 'subjectCode': 'TOAN', 'subjectName': 'Toán', 'grade': 10},
      {'id': '2', 'subjectCode': 'VAN', 'subjectName': 'Văn', 'grade': 10},
      {'id': '3', 'subjectCode': 'ANH', 'subjectName': 'Tiếng Anh', 'grade': 10},
      {'id': '4', 'subjectCode': 'LY', 'subjectName': 'Vật lý', 'grade': 10},
      {'id': '5', 'subjectCode': 'HOA', 'subjectName': 'Hóa học', 'grade': 10},
      {'id': '6', 'subjectCode': 'SINH', 'subjectName': 'Sinh học', 'grade': 10},
      {'id': '7', 'subjectCode': 'SU', 'subjectName': 'Lịch sử', 'grade': 10},
      {'id': '8', 'subjectCode': 'DIA', 'subjectName': 'Địa lý', 'grade': 10},
    ];

    for (final subject in subjects) {
      await db.insert('subjects', {
        ...subject,
        'isActive': 1,
      });
    }

    // Insert default teachers
    await db.insert('teachers', {
      'id': '1',
      'teacherCode': 'GV001',
      'fullName': 'Nguyễn Văn Giáo',
      'dateOfBirth': DateTime(1980, 5, 15).toIso8601String(),
      'gender': 'Nam',
      'address': '123 Đường Giáo Dục, Quận 1, TP.HCM',
      'phone': '0987654321',
      'email': 'giao.nguyen@school.edu.vn',
      'qualification': 'Thạc sĩ Toán học',
      'subjects': 'Toán',
      'classIds': '1,4,7',
      'isActive': 1,
    });

    await db.insert('teachers', {
      'id': '2',
      'teacherCode': 'GV002',
      'fullName': 'Trần Thị Lan',
      'dateOfBirth': DateTime(1985, 8, 22).toIso8601String(),
      'gender': 'Nữ',
      'address': '456 Đường Văn Học, Quận 2, TP.HCM',
      'phone': '0123456789',
      'email': 'lan.tran@school.edu.vn',
      'qualification': 'Cử nhân Ngữ văn',
      'subjects': 'Văn',
      'classIds': '2,5,8',
      'isActive': 1,
    });

    await db.insert('teachers', {
      'id': '3',
      'teacherCode': 'GV003',
      'fullName': 'Lê Văn Anh',
      'dateOfBirth': DateTime(1982, 12, 10).toIso8601String(),
      'gender': 'Nam',
      'address': '789 Đường Ngoại Ngữ, Quận 3, TP.HCM',
      'phone': '0369852147',
      'email': 'anh.le@school.edu.vn',
      'qualification': 'Thạc sĩ Tiếng Anh',
      'subjects': 'Tiếng Anh',
      'classIds': '3,6,9',
      'isActive': 1,
    });

    // Insert default classes
    final classes = [
      {'id': '1', 'className': '10A1', 'grade': 10, 'homeroomTeacherId': '1', 'homeroomTeacherName': 'Nguyễn Văn Giáo', 'currentStudents': 35},
      {'id': '2', 'className': '10A2', 'grade': 10, 'homeroomTeacherId': '2', 'homeroomTeacherName': 'Trần Thị Lan', 'currentStudents': 38},
      {'id': '3', 'className': '10A3', 'grade': 10, 'homeroomTeacherId': '3', 'homeroomTeacherName': 'Lê Văn Anh', 'currentStudents': 32},
      {'id': '4', 'className': '11A1', 'grade': 11, 'homeroomTeacherId': '1', 'homeroomTeacherName': 'Nguyễn Văn Giáo', 'currentStudents': 36},
      {'id': '5', 'className': '11A2', 'grade': 11, 'homeroomTeacherId': '2', 'homeroomTeacherName': 'Trần Thị Lan', 'currentStudents': 39},
      {'id': '6', 'className': '11A3', 'grade': 11, 'homeroomTeacherId': '3', 'homeroomTeacherName': 'Lê Văn Anh', 'currentStudents': 34},
      {'id': '7', 'className': '12A1', 'grade': 12, 'homeroomTeacherId': '1', 'homeroomTeacherName': 'Nguyễn Văn Giáo', 'currentStudents': 33},
      {'id': '8', 'className': '12A2', 'grade': 12, 'homeroomTeacherId': '2', 'homeroomTeacherName': 'Trần Thị Lan', 'currentStudents': 37},
      {'id': '9', 'className': '12A3', 'grade': 12, 'homeroomTeacherId': '3', 'homeroomTeacherName': 'Lê Văn Anh', 'currentStudents': 31},
    ];

    for (final classData in classes) {
      await db.insert('classes', {
        ...classData,
        'academicYear': 2024,
        'maxStudents': 40,
        'isActive': 1,
      });
    }

    // Insert sample students
    await db.insert('students', {
      'id': '1',
      'studentCode': 'HS001',
      'fullName': 'Nguyễn Văn An',
      'dateOfBirth': DateTime(2006, 3, 15).toIso8601String(),
      'gender': 'Nam',
      'address': '123 Đường ABC, Quận 1, TP.HCM',
      'phone': '0123456789',
      'email': 'an.nguyen@student.school.edu.vn',
      'parentName': 'Nguyễn Văn Bình',
      'parentPhone': '0987654321',
      'classId': '1',
      'className': '10A1',
      'academicYear': 2024,
      'isActive': 1,
    });

    await db.insert('students', {
      'id': '2',
      'studentCode': 'HS002',
      'fullName': 'Trần Thị Bình',
      'dateOfBirth': DateTime(2005, 7, 22).toIso8601String(),
      'gender': 'Nữ',
      'address': '456 Đường DEF, Quận 2, TP.HCM',
      'phone': '0369852147',
      'email': 'binh.tran@student.school.edu.vn',
      'parentName': 'Trần Văn Cường',
      'parentPhone': '0147258369',
      'classId': '4',
      'className': '11A1',
      'academicYear': 2024,
      'isActive': 1,
    });

    await db.insert('students', {
      'id': '3',
      'studentCode': 'HS003',
      'fullName': 'Lê Văn Cường',
      'dateOfBirth': DateTime(2004, 12, 8).toIso8601String(),
      'gender': 'Nam',
      'address': '789 Đường GHI, Quận 3, TP.HCM',
      'phone': '0258147369',
      'email': 'cuong.le@student.school.edu.vn',
      'parentName': 'Lê Thị Dung',
      'parentPhone': '0963852741',
      'classId': '7',
      'className': '12A1',
      'academicYear': 2024,
      'isActive': 1,
    });

    // Insert sample scores
    final sampleScores = [
      // Student 1 - Nguyễn Văn An - Toán
      {'id': '1', 'studentId': '1', 'studentName': 'Nguyễn Văn An', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '1', 'scoreType': 'oral', 'score': 8.5, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      {'id': '2', 'studentId': '1', 'studentName': 'Nguyễn Văn An', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '1', 'scoreType': 'test15min', 'score': 7.5, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      {'id': '3', 'studentId': '1', 'studentName': 'Nguyễn Văn An', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '1', 'scoreType': 'test45min', 'score': 8.0, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      {'id': '4', 'studentId': '1', 'studentName': 'Nguyễn Văn An', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '1', 'scoreType': 'finalExam', 'score': 9.0, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      
      // Student 1 - Nguyễn Văn An - Văn
      {'id': '5', 'studentId': '1', 'studentName': 'Nguyễn Văn An', 'subjectId': '2', 'subjectName': 'Văn', 'classId': '1', 'scoreType': 'oral', 'score': 9.0, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '2'},
      {'id': '6', 'studentId': '1', 'studentName': 'Nguyễn Văn An', 'subjectId': '2', 'subjectName': 'Văn', 'classId': '1', 'scoreType': 'test15min', 'score': 8.5, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '2'},
      {'id': '7', 'studentId': '1', 'studentName': 'Nguyễn Văn An', 'subjectId': '2', 'subjectName': 'Văn', 'classId': '1', 'scoreType': 'finalExam', 'score': 8.8, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '2'},
      
      // Student 2 - Trần Thị Bình - Toán
      {'id': '8', 'studentId': '2', 'studentName': 'Trần Thị Bình', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '4', 'scoreType': 'oral', 'score': 7.5, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      {'id': '9', 'studentId': '2', 'studentName': 'Trần Thị Bình', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '4', 'scoreType': 'test15min', 'score': 8.0, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      {'id': '10', 'studentId': '2', 'studentName': 'Trần Thị Bình', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '4', 'scoreType': 'finalExam', 'score': 8.2, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      
      // Student 3 - Lê Văn Cường - Toán
      {'id': '11', 'studentId': '3', 'studentName': 'Lê Văn Cường', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '7', 'scoreType': 'oral', 'score': 9.5, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      {'id': '12', 'studentId': '3', 'studentName': 'Lê Văn Cường', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '7', 'scoreType': 'test15min', 'score': 9.0, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
      {'id': '13', 'studentId': '3', 'studentName': 'Lê Văn Cường', 'subjectId': '1', 'subjectName': 'Toán', 'classId': '7', 'scoreType': 'finalExam', 'score': 9.2, 'semester': 'first', 'academicYear': 2024, 'createdAt': DateTime.now().toIso8601String(), 'teacherId': '1'},
    ];

    for (final score in sampleScores) {
      await db.insert('scores', score);
    }
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }

  Future<void> deleteDatabase() async {
    String path = join(await getDatabasesPath(), 'school_management.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}