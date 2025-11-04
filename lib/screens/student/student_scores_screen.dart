import 'package:flutter/material.dart';
import '../../models/score.dart';
import '../../services/score_service.dart';
// import '../../services/auth_service.dart'; // Unused for now
import '../../utils/app_colors.dart';

class StudentScoresScreen extends StatefulWidget {
  const StudentScoresScreen({super.key});

  @override
  State<StudentScoresScreen> createState() => _StudentScoresScreenState();
}

class _StudentScoresScreenState extends State<StudentScoresScreen> with SingleTickerProviderStateMixin {
  final ScoreService _scoreService = ScoreService();
  // final AuthService _authService = AuthService(); // Unused for now
  late TabController _tabController;
  
  List<Score> _semester1Scores = [];
  List<Score> _semester2Scores = [];
  Map<String, List<Score>> _groupedScores1 = {};
  Map<String, List<Score>> _groupedScores2 = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadScores();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadScores() async {
    // In real app, get student ID from current user
    const studentId = '1'; // Mock student ID
    
    final allScores = await _scoreService.getScoresByStudent(studentId);
    
    setState(() {
      _semester1Scores = allScores.where((s) => s.semester == Semester.first).toList();
      _semester2Scores = allScores.where((s) => s.semester == Semester.second).toList();
      
      _groupedScores1 = _groupScoresBySubject(_semester1Scores);
      _groupedScores2 = _groupScoresBySubject(_semester2Scores);
    });
  }

  Map<String, List<Score>> _groupScoresBySubject(List<Score> scores) {
    final grouped = <String, List<Score>>{};
    for (final score in scores) {
      if (!grouped.containsKey(score.subjectName)) {
        grouped[score.subjectName] = [];
      }
      grouped[score.subjectName]!.add(score);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Điểm số của tôi'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Học kỳ I'),
            Tab(text: 'Học kỳ II'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildScoresList(_groupedScores1, Semester.first),
          _buildScoresList(_groupedScores2, Semester.second),
        ],
      ),
    );
  }

  Widget _buildScoresList(Map<String, List<Score>> groupedScores, Semester semester) {
    if (groupedScores.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.grade, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Chưa có điểm số',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedScores.length,
      itemBuilder: (context, index) {
        final subject = groupedScores.keys.elementAt(index);
        final scores = groupedScores[subject]!;
        final averageFuture = _scoreService.calculateSubjectAverage('1', scores.first.subjectId, semester);

        return FutureBuilder<double>(
          future: averageFuture,
          builder: (context, snapshot) {
            final average = snapshot.data ?? 0.0;
            
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: _getSubjectColor(subject),
                  child: Text(
                    subject[0],
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  subject,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Điểm TB: ${average.toStringAsFixed(1)} - ${_getGradeLevel(average)}',
                  style: TextStyle(
                    color: _getGradeColor(average),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildScoreHeader(),
                        const Divider(),
                        ...scores.map((score) => _buildScoreRow(score)),
                        const Divider(),
                        _buildAverageRow(average),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildScoreHeader() {
    return const Row(
      children: [
        Expanded(flex: 2, child: Text('Loại điểm', style: TextStyle(fontWeight: FontWeight.bold))),
        Expanded(flex: 1, child: Text('Điểm', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
        Expanded(flex: 1, child: Text('Hệ số', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
      ],
    );
  }

  Widget _buildScoreRow(Score score) {
    final weight = _getScoreWeight(score.scoreType);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(score.scoreTypeDisplay)),
          Expanded(
            flex: 1,
            child: Text(
              score.score.toStringAsFixed(1),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _getGradeColor(score.score),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              weight.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAverageRow(double average) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primarySurface, AppColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Expanded(flex: 2, child: Text('Điểm trung bình', style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
            flex: 1,
            child: Text(
              average.toStringAsFixed(1),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _getGradeColor(average),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              _getGradeLevel(average),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _getGradeColor(average),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getScoreWeight(ScoreType scoreType) {
    switch (scoreType) {
      case ScoreType.oral:
      case ScoreType.test15min:
        return 1.0;
      case ScoreType.test45min:
      case ScoreType.midterm:
        return 2.0;
      case ScoreType.finalExam:
        return 3.0;
    }
  }

  Color _getSubjectColor(String subject) {
    switch (subject) {
      case 'Toán':
        return AppColors.subjectMath;
      case 'Văn':
        return AppColors.subjectLiterature;
      case 'Anh':
        return AppColors.subjectEnglish;
      case 'Lý':
        return AppColors.subjectPhysics;
      case 'Hóa':
        return AppColors.subjectChemistry;
      case 'Sinh':
        return AppColors.subjectBiology;
      default:
        return AppColors.subjectDefault;
    }
  }

  Color _getGradeColor(double score) {
    if (score >= 8.0) return AppColors.gradeExcellent;
    if (score >= 6.5) return AppColors.gradeGood;
    if (score >= 5.0) return AppColors.gradeAverage;
    return AppColors.gradePoor;
  }

  String _getGradeLevel(double score) {
    if (score >= 8.0) return 'Giỏi';
    if (score >= 6.5) return 'Khá';
    if (score >= 5.0) return 'TB';
    return 'Yếu';
  }
}