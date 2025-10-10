import 'package:flutter/material.dart';
import '../../models/student.dart';
import '../../models/score.dart';
import '../../services/student_service.dart';
import '../../services/score_service.dart';

class MyClassesScreen extends StatefulWidget {
  const MyClassesScreen({super.key});

  @override
  State<MyClassesScreen> createState() => _MyClassesScreenState();
}

class _MyClassesScreenState extends State<MyClassesScreen> with SingleTickerProviderStateMixin {
  final StudentService _studentService = StudentService();
  final ScoreService _scoreService = ScoreService();
  late TabController _tabController;

  final List<String> _myClasses = ['10A1', '11A1', '12A1'];
  String _selectedClass = '10A1';
  List<Student> _students = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _myClasses.length, vsync: this);
    _loadStudents();
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _selectedClass = _myClasses[_tabController.index];
          _loadStudents();
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadStudents() {
    setState(() {
      _students = _studentService.getStudentsByClass(_getClassId(_selectedClass));
    });
  }

  String _getClassId(String className) {
    final classMap = {
      '10A1': '1', '10A2': '2', '10A3': '3',
      '11A1': '4', '11A2': '5', '11A3': '6',
      '12A1': '7', '12A2': '8', '12A3': '9',
    };
    return classMap[className] ?? '1';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lớp học của tôi'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: _myClasses.map((className) => Tab(text: className)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _myClasses.map((className) => _buildClassView(className)).toList(),
      ),
    );
  }

  Widget _buildClassView(String className) {
    final classStudents = _studentService.getStudentsByClass(_getClassId(className));
    
    return Column(
      children: [
        _buildClassHeader(className, classStudents.length),
        Expanded(
          child: _buildStudentList(classStudents),
        ),
      ],
    );
  }

  Widget _buildClassHeader(String className, int studentCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lớp $className',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Sĩ số: $studentCount học sinh',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildQuickStat('Giỏi', _getGradeCount(className, 'Giỏi'), Colors.green),
              const SizedBox(width: 16),
              _buildQuickStat('Khá', _getGradeCount(className, 'Khá'), Colors.blue),
              const SizedBox(width: 16),
              _buildQuickStat('TB', _getGradeCount(className, 'TB'), Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentList(List<Student> students) {
    if (students.isEmpty) {
      return const Center(
        child: Text('Không có học sinh nào trong lớp này'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
        final average = _calculateStudentAverage(student.id);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getGradeColor(average),
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(student.fullName),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('MSSV: ${student.studentCode}'),
                Text('Điểm TB: ${average.toStringAsFixed(1)} - ${_getGradeLevel(average)}'),
              ],
            ),
            trailing: PopupMenuButton(
              onSelected: (value) {
                if (value == 'scores') {
                  _showStudentScores(student);
                } else if (value == 'contact') {
                  _showContactInfo(student);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'scores',
                  child: Row(
                    children: [
                      Icon(Icons.grade, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Xem điểm'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'contact',
                  child: Row(
                    children: [
                      Icon(Icons.contact_phone, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Liên hệ'),
                    ],
                  ),
                ),
              ],
            ),
            onTap: () => _showStudentDetail(student),
          ),
        );
      },
    );
  }

  double _calculateStudentAverage(String studentId) {
    final avg1 = _scoreService.calculateOverallAverage(studentId, Semester.first);
    final avg2 = _scoreService.calculateOverallAverage(studentId, Semester.second);
    return avg2 > 0 ? (avg1 + avg2) / 2 : avg1;
  }

  int _getGradeCount(String className, String grade) {
    final students = _studentService.getStudentsByClass(_getClassId(className));
    int count = 0;
    for (final student in students) {
      final average = _calculateStudentAverage(student.id);
      if (_getGradeLevel(average) == grade) {
        count++;
      }
    }
    return count;
  }

  Color _getGradeColor(double score) {
    if (score >= 8.0) return Colors.green;
    if (score >= 6.5) return Colors.blue;
    if (score >= 5.0) return Colors.orange;
    return Colors.red;
  }

  String _getGradeLevel(double score) {
    if (score >= 8.0) return 'Giỏi';
    if (score >= 6.5) return 'Khá';
    if (score >= 5.0) return 'TB';
    return 'Yếu';
  }

  void _showStudentDetail(Student student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(student.fullName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MSSV: ${student.studentCode}'),
            Text('Lớp: ${student.className}'),
            Text('Email: ${student.email}'),
            Text('SĐT: ${student.phone}'),
            Text('Phụ huynh: ${student.parentName}'),
            Text('SĐT PH: ${student.parentPhone}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showStudentScores(Student student) {
    final scores = _scoreService.getScoresByStudent(student.id);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Điểm số - ${student.fullName}'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: scores.length,
            itemBuilder: (context, index) {
              final score = scores[index];
              return ListTile(
                title: Text(score.subjectName),
                subtitle: Text('${score.scoreTypeDisplay} - ${score.semesterDisplay}'),
                trailing: Text(
                  score.score.toStringAsFixed(1),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getGradeColor(score.score),
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showContactInfo(Student student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thông tin liên hệ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Học sinh: ${student.fullName}'),
            Text('SĐT: ${student.phone}'),
            Text('Email: ${student.email}'),
            const Divider(),
            Text('Phụ huynh: ${student.parentName}'),
            Text('SĐT PH: ${student.parentPhone}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tính năng gọi điện đang phát triển')),
              );
            },
            child: const Text('Gọi điện'),
          ),
        ],
      ),
    );
  }
}