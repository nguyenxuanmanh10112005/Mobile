import 'package:flutter/material.dart';
import '../../services/student_service.dart';
import '../../services/score_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> with SingleTickerProviderStateMixin {
  final StudentService _studentService = StudentService();
  final ScoreService _scoreService = ScoreService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê chi tiết'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Tổng quan'),
            Tab(text: 'Học lực'),
            Tab(text: 'Top học sinh'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildAcademicTab(),
          _buildTopStudentsTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    final stats = _studentService.getStudentStatistics();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thống kê tổng quan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildStatCard(
            'Tổng số học sinh',
            stats['Tổng số']?.toString() ?? '0',
            Icons.people,
            Colors.blue,
            'Toàn trường',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Nam',
                  stats['Nam']?.toString() ?? '0',
                  Icons.male,
                  Colors.blue,
                  '${((stats['Nam'] ?? 0) / (stats['Tổng số'] ?? 1) * 100).toStringAsFixed(1)}%',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Nữ',
                  stats['Nữ']?.toString() ?? '0',
                  Icons.female,
                  Colors.pink,
                  '${((stats['Nữ'] ?? 0) / (stats['Tổng số'] ?? 1) * 100).toStringAsFixed(1)}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Phân bố theo khối',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildGradeDistribution(stats),
          const SizedBox(height: 24),
          const Text(
            'Thống kê lớp học',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildClassStatistics(),
        ],
      ),
    );
  }

  Widget _buildAcademicTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thống kê học lực',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildAcademicOverview(),
          const SizedBox(height: 24),
          const Text(
            'Điểm trung bình theo lớp',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildClassAverages(),
          const SizedBox(height: 24),
          const Text(
            'Phân loại học lực',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildGradeDistributionChart(),
        ],
      ),
    );
  }

  Widget _buildTopStudentsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top học sinh giỏi',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildTopStudentsBySubject('Toán'),
          const SizedBox(height: 24),
          _buildTopStudentsBySubject('Văn'),
          const SizedBox(height: 24),
          const Text(
            'Học sinh cần quan tâm',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildLowPerformingStudents(),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              radius: 30,
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeDistribution(Map<String, int> stats) {
    final grades = ['Khối 10', 'Khối 11', 'Khối 12'];
    final colors = [Colors.green, Colors.orange, Colors.red];
    
    return Column(
      children: grades.asMap().entries.map((entry) {
        final index = entry.key;
        final grade = entry.value;
        final count = stats[grade] ?? 0;
        final total = stats['Tổng số'] ?? 1;
        final percentage = count / total;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(grade),
                  Text('$count học sinh'),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: percentage,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(colors[index]),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildClassStatistics() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildClassStatRow('10A1', 35, 40),
            _buildClassStatRow('11A1', 38, 40),
            _buildClassStatRow('12A1', 32, 40),
          ],
        ),
      ),
    );
  }

  Widget _buildClassStatRow(String className, int current, int max) {
    final percentage = current / max;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(className, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                percentage > 0.9 ? Colors.red : Colors.green,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$current/$max'),
        ],
      ),
    );
  }

  Widget _buildAcademicOverview() {
    return Row(
      children: [
        Expanded(
          child: _buildGradeCard('Giỏi', 15, Colors.green),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildGradeCard('Khá', 45, Colors.blue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildGradeCard('TB', 35, Colors.orange),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildGradeCard('Yếu', 5, Colors.red),
        ),
      ],
    );
  }

  Widget _buildGradeCard(String grade, int count, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(grade),
            Text(
              '${(count / 100 * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassAverages() {
    final classAverages = {
      '10A1': 7.8,
      '11A1': 8.2,
      '12A1': 8.5,
    };

    return Column(
      children: classAverages.entries.map((entry) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getGradeColor(entry.value),
              child: Text(
                entry.key.substring(0, 2),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text('Lớp ${entry.key}'),
            trailing: Text(
              entry.value.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _getGradeColor(entry.value),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGradeDistributionChart() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildGradeBar('Giỏi (8.0-10)', 0.15, Colors.green),
            _buildGradeBar('Khá (6.5-7.9)', 0.45, Colors.blue),
            _buildGradeBar('TB (5.0-6.4)', 0.35, Colors.orange),
            _buildGradeBar('Yếu (<5.0)', 0.05, Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeBar(String label, double percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text('${(percentage * 100).toStringAsFixed(0)}%'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ],
      ),
    );
  }

  Widget _buildTopStudentsBySubject(String subject) {
    final topStudents = _scoreService.getTopStudentsBySubject('1', limit: 5);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top 5 môn $subject',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...topStudents.asMap().entries.map((entry) {
              final index = entry.key;
              final student = entry.value;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getRankColor(index),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(student['studentName']),
                trailing: Text(
                  student['average'].toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _getGradeColor(student['average']),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildLowPerformingStudents() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Học sinh cần hỗ trợ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(Icons.warning, color: Colors.white),
              ),
              title: const Text('Nguyễn Văn B'),
              subtitle: const Text('Lớp 10A2 - Nhiều môn dưới TB'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Cần quan tâm',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getGradeColor(double score) {
    if (score >= 8.0) return Colors.green;
    if (score >= 6.5) return Colors.blue;
    if (score >= 5.0) return Colors.orange;
    return Colors.red;
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey;
      case 2:
        return Colors.brown;
      default:
        return Colors.blue;
    }
  }
}