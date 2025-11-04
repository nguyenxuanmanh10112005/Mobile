import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/student_service.dart';
import '../../services/teacher_service.dart';
import '../../services/class_service.dart';
import '../login_screen.dart';
import '../principal/statistics_screen.dart';
import '../../utils/app_colors.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/animated_counter.dart';

class PrincipalDashboard extends StatefulWidget {
  const PrincipalDashboard({super.key});

  @override
  State<PrincipalDashboard> createState() => _PrincipalDashboardState();
}

class _PrincipalDashboardState extends State<PrincipalDashboard> {
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const PrincipalHomeTab(),
    const StatisticsScreen(),
    const ReportsTab(),
    const PrincipalProfileTab(),
  ];

  void _logout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Đăng xuất'),
          content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                _authService.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ban Giám hiệu'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Tổng quan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Thống kê',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Báo cáo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }
}

class PrincipalHomeTab extends StatefulWidget {
  const PrincipalHomeTab({super.key});

  @override
  State<PrincipalHomeTab> createState() => _PrincipalHomeTabState();
}

class _PrincipalHomeTabState extends State<PrincipalHomeTab> {
  final AuthService authService = AuthService();
  final StudentService studentService = StudentService();
  final TeacherService teacherService = TeacherService();
  final ClassService classService = ClassService();
  
  Map<String, int> studentStats = {};
  Map<String, int> teacherStats = {};
  Map<String, dynamic> classStats = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      final studentStatsResult = await studentService.getStudentStatistics();
      final teacherStatsResult = await teacherService.getTeacherStatistics();
      final classStatsResult = await classService.getClassStatistics();
      
      setState(() {
        studentStats = studentStatsResult;
        teacherStats = teacherStatsResult;
        classStats = classStatsResult;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Đang tải dữ liệu...'),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Xin chào, ${authService.currentUser?.fullName}!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Tổng quan trường học',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildStatCard(
                'Tổng học sinh',
                studentStats['Tổng số']?.toString() ?? '0',
                Icons.people,
                AppColors.primary,
                '↑ 5% so với năm trước',
              ),
              _buildStatCard(
                'Giáo viên',
                teacherStats['Tổng số']?.toString() ?? '0',
                Icons.person_outline,
                AppColors.success,
                '${teacherStats['Nữ'] ?? 0} nữ, ${teacherStats['Nam'] ?? 0} nam',
              ),
              _buildStatCard(
                'Lớp học',
                classStats['Tổng số lớp']?.toString() ?? '0',
                Icons.class_,
                AppColors.warning,
                'Tỷ lệ lấp đầy ${classStats['Tỷ lệ lấp đầy'] ?? 0}%',
              ),
              _buildStatCard(
                'Tỷ lệ đậu',
                '98.5%',
                Icons.trending_up,
                AppColors.secondary,
                'Năm học 2023-2024',
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Phân bố theo khối',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildGradeCard(
                  'Khối 10',
                  studentStats['Khối 10']?.toString() ?? '0',
                  classStats['Khối 10']?.toString() ?? '0',
                  AppColors.grade10,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGradeCard(
                  'Khối 11',
                  studentStats['Khối 11']?.toString() ?? '0',
                  classStats['Khối 11']?.toString() ?? '0',
                  AppColors.grade11,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildGradeCard(
                  'Khối 12',
                  studentStats['Khối 12']?.toString() ?? '0',
                  classStats['Khối 12']?.toString() ?? '0',
                  AppColors.grade12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildRecentActivities(),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return GradientCard(
      colors: [
        color.withValues(alpha: 0.1),
        color.withValues(alpha: 0.05),
        AppColors.surface,
      ],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 28, color: color),
          ),
          const SizedBox(height: 12),
          AnimatedCounter(
            value: int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
            textStyle: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGradeCard(String title, String students, String classes, Color color) {
    return GradientCard(
      colors: [color.withValues(alpha: 0.1), AppColors.surface],
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            students,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            'học sinh',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$classes lớp',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivities() {
    return GradientCard(
      colors: [AppColors.surface, AppColors.surfaceVariant],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hoạt động gần đây',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildActivityItem(
            'Cập nhật điểm học kỳ I',
            'Hoàn thành 95% lớp học',
            Icons.grade,
            AppColors.success,
          ),
          _buildActivityItem(
            'Họp phụ huynh khối 12',
            'Thứ 7 tuần này - 8:00 AM',
            Icons.meeting_room,
            AppColors.warning,
          ),
          _buildActivityItem(
            'Thi học kỳ II',
            'Bắt đầu từ 15/04/2024',
            Icons.quiz,
            AppColors.info,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Báo cáo Tổng hợp',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('Tính năng đang được phát triển'),
        ],
      ),
    );
  }
}

class PrincipalProfileTab extends StatelessWidget {
  const PrincipalProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();
    final user = authService.currentUser!;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            child: Icon(Icons.person, size: 50),
          ),
          const SizedBox(height: 16),
          Text(
            user.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ban Giám hiệu',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoRow('Email:', user.email),
                  _buildInfoRow('Điện thoại:', user.phone),
                  _buildInfoRow('Chức vụ:', 'Hiệu trưởng'),
                  _buildInfoRow('Kinh nghiệm:', '15 năm'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}