import 'package:flutter/material.dart';
import '../../models/score.dart';
import '../../models/student.dart';
import '../../services/score_service.dart';
import '../../services/student_service.dart';
import '../../services/auth_service.dart';

class ScoreEntryScreen extends StatefulWidget {
  const ScoreEntryScreen({super.key});

  @override
  State<ScoreEntryScreen> createState() => _ScoreEntryScreenState();
}

class _ScoreEntryScreenState extends State<ScoreEntryScreen> {
  final ScoreService _scoreService = ScoreService();
  final StudentService _studentService = StudentService();
  final AuthService _authService = AuthService();

  String _selectedClass = '10A1';
  String _selectedSubject = 'Toán';
  ScoreType _selectedScoreType = ScoreType.oral;
  Semester _selectedSemester = Semester.first;

  final List<String> _classes = ['10A1', '10A2', '10A3', '11A1', '11A2', '11A3', '12A1', '12A2', '12A3'];
  final List<String> _subjects = ['Toán', 'Văn', 'Anh', 'Lý', 'Hóa', 'Sinh', 'Sử', 'Địa'];

  List<Student> _students = [];
  final Map<String, TextEditingController> _scoreControllers = {};

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    for (final controller in _scoreControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadStudents() async {
    try {
      final students = await _studentService.getStudentsByClass(_getClassId(_selectedClass));
      setState(() {
        _students = students;
        _scoreControllers.clear();
        for (final student in _students) {
          _scoreControllers[student.id] = TextEditingController();
        }
      });
    } catch (e) {
      // Handle error
    }
  }

  String _getClassId(String className) {
    final classMap = {
      '10A1': '1', '10A2': '2', '10A3': '3',
      '11A1': '4', '11A2': '5', '11A3': '6',
      '12A1': '7', '12A2': '8', '12A3': '9',
    };
    return classMap[className] ?? '1';
  }

  String _getSubjectId(String subjectName) {
    final subjectMap = {
      'Toán': '1', 'Văn': '2', 'Anh': '3', 'Lý': '4',
      'Hóa': '5', 'Sinh': '6', 'Sử': '7', 'Địa': '8',
    };
    return subjectMap[subjectName] ?? '1';
  }

  void _saveScores() {
    final validScores = <Score>[];
    
    for (final student in _students) {
      final scoreText = _scoreControllers[student.id]?.text ?? '';
      if (scoreText.isNotEmpty) {
        final score = double.tryParse(scoreText);
        if (score != null && score >= 0 && score <= 10) {
          validScores.add(Score(
            id: DateTime.now().millisecondsSinceEpoch.toString() + student.id,
            studentId: student.id,
            studentName: student.fullName,
            subjectId: _getSubjectId(_selectedSubject),
            subjectName: _selectedSubject,
            classId: student.classId,
            scoreType: _selectedScoreType,
            score: score,
            semester: _selectedSemester,
            academicYear: 2024,
            createdAt: DateTime.now(),
            teacherId: _authService.currentUser?.id ?? '2',
          ));
        }
      }
    }

    if (validScores.isNotEmpty) {
      for (final score in validScores) {
        _scoreService.addScore(score);
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã lưu ${validScores.length} điểm thành công')),
      );
      
      // Clear controllers
      for (final controller in _scoreControllers.values) {
        controller.clear();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập ít nhất một điểm hợp lệ'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nhập điểm'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveScores,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: _buildStudentList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _saveScores,
        child: const Icon(Icons.save),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thông tin nhập điểm',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedClass,
                    decoration: const InputDecoration(
                      labelText: 'Lớp',
                      border: OutlineInputBorder(),
                    ),
                    items: _classes.map((className) {
                      return DropdownMenuItem(
                        value: className,
                        child: Text(className),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedClass = value!;
                        _loadStudents();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedSubject,
                    decoration: const InputDecoration(
                      labelText: 'Môn học',
                      border: OutlineInputBorder(),
                    ),
                    items: _subjects.map((subject) {
                      return DropdownMenuItem(
                        value: subject,
                        child: Text(subject),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSubject = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ScoreType>(
                    initialValue: _selectedScoreType,
                    decoration: const InputDecoration(
                      labelText: 'Loại điểm',
                      border: OutlineInputBorder(),
                    ),
                    items: ScoreType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(_getScoreTypeDisplay(type)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedScoreType = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<Semester>(
                    initialValue: _selectedSemester,
                    decoration: const InputDecoration(
                      labelText: 'Học kỳ',
                      border: OutlineInputBorder(),
                    ),
                    items: Semester.values.map((semester) {
                      return DropdownMenuItem(
                        value: semester,
                        child: Text(semester == Semester.first ? 'Học kỳ I' : 'Học kỳ II'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSemester = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentList() {
    if (_students.isEmpty) {
      return const Center(
        child: Text('Không có học sinh nào trong lớp này'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              child: Text('${index + 1}'),
            ),
            title: Text(student.fullName),
            subtitle: Text('MSSV: ${student.studentCode}'),
            trailing: SizedBox(
              width: 100,
              child: TextFormField(
                controller: _scoreControllers[student.id],
                decoration: const InputDecoration(
                  hintText: 'Điểm',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final score = double.tryParse(value);
                    if (score == null || score < 0 || score > 10) {
                      return 'Điểm từ 0-10';
                    }
                  }
                  return null;
                },
              ),
            ),
          ),
        );
      },
    );
  }

  String _getScoreTypeDisplay(ScoreType type) {
    switch (type) {
      case ScoreType.oral:
        return 'Miệng';
      case ScoreType.test15min:
        return '15 phút';
      case ScoreType.test45min:
        return '1 tiết';
      case ScoreType.midterm:
        return 'Giữa kỳ';
      case ScoreType.finalExam:
        return 'Cuối kỳ';
    }
  }
}