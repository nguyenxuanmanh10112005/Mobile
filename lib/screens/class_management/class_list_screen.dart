import 'package:flutter/material.dart';
import '../../models/class.dart';
import '../../services/class_service.dart';

import '../../utils/app_colors.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/custom_progress_indicator.dart';

class ClassListScreen extends StatefulWidget {
  const ClassListScreen({super.key});

  @override
  State<ClassListScreen> createState() => _ClassListScreenState();
}

class _ClassListScreenState extends State<ClassListScreen> with SingleTickerProviderStateMixin {
  final ClassService _classService = ClassService();

  late TabController _tabController;

  List<SchoolClass> _allClasses = [];
  List<SchoolClass> _grade10Classes = [];
  List<SchoolClass> _grade11Classes = [];
  List<SchoolClass> _grade12Classes = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadClasses();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    try {
      final allClasses = await _classService.getAllClasses();
      final grade10Classes = await _classService.getClassesByGrade(10);
      final grade11Classes = await _classService.getClassesByGrade(11);
      final grade12Classes = await _classService.getClassesByGrade(12);
      
      setState(() {
        _allClasses = allClasses;
        _grade10Classes = grade10Classes;
        _grade11Classes = grade11Classes;
        _grade12Classes = grade12Classes;
      });
    } catch (e) {
      // Handle error
    }
  }

  Color _getGradeColor(int grade) {
    switch (grade) {
      case 10:
        return AppColors.grade10;
      case 11:
        return AppColors.grade11;
      case 12:
        return AppColors.grade12;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primarySurface, AppColors.surface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: _buildStatistics(),
          ),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Tất cả'),
              Tab(text: 'Khối 10'),
              Tab(text: 'Khối 11'),
              Tab(text: 'Khối 12'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildClassList(_allClasses),
                _buildClassList(_grade10Classes),
                _buildClassList(_grade11Classes),
                _buildClassList(_grade12Classes),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _classService.getClassStatistics(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final stats = snapshot.data ?? {};
        
        return Column(
          children: [
            // Main statistics row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Tổng lớp',
                    stats['Tổng số lớp']?.toString() ?? '0',
                    Icons.class_,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Học sinh',
                    stats['Tổng học sinh']?.toString() ?? '0',
                    Icons.people,
                    AppColors.info,
                    subtitle: 'Dữ liệu thực tế',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'TB/Lớp',
                    stats['TB HS/lớp']?.toString() ?? '0',
                    Icons.group,
                    AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Occupancy and capacity row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Lấp đầy',
                    '${stats['Tỷ lệ lấp đầy'] ?? 0}%',
                    Icons.trending_up,
                    _getOccupancyColor(stats['Tỷ lệ lấp đầy'] ?? 0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Lớp đầy',
                    stats['Lớp đầy']?.toString() ?? '0',
                    Icons.warning,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Gần đầy',
                    stats['Lớp gần đầy']?.toString() ?? '0',
                    Icons.info,
                    Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Grade distribution - Classes
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Phân bố theo khối',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildGradeDistribution(
                          'Khối 10',
                          stats['Lớp khối 10'] ?? 0,
                          stats['HS khối 10'] ?? 0,
                          AppColors.grade10,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildGradeDistribution(
                          'Khối 11',
                          stats['Lớp khối 11'] ?? 0,
                          stats['HS khối 11'] ?? 0,
                          AppColors.grade11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildGradeDistribution(
                          'Khối 12',
                          stats['Lớp khối 12'] ?? 0,
                          stats['HS khối 12'] ?? 0,
                          AppColors.grade12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
  
  Color _getOccupancyColor(int occupancyRate) {
    if (occupancyRate >= 90) return Colors.red;
    if (occupancyRate >= 70) return Colors.orange;
    if (occupancyRate >= 50) return Colors.green;
    return Colors.blue;
  }
  
  Widget _buildGradeDistribution(String grade, int classCount, int studentCount, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            grade,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$classCount lớp',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            '$studentCount HS',
            style: TextStyle(
              fontSize: 11,
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 8,
                color: Colors.green.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildClassList(List<SchoolClass> classes) {
    if (classes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.class_, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Không có lớp học nào',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      itemBuilder: (context, index) {
        final schoolClass = classes[index];
        return GradientCard(
          margin: const EdgeInsets.only(bottom: 12),
          colors: [
            AppColors.surface,
            _getGradeColor(schoolClass.grade).withValues(alpha: 0.05),
          ],
          onTap: () => _showClassDetail(schoolClass),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getGradeColor(schoolClass.grade),
                          _getGradeColor(schoolClass.grade).withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      schoolClass.className,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lớp ${schoolClass.className}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'GVCN: ${schoolClass.homeroomTeacherName}',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: schoolClass.isFull ? AppColors.error.withValues(alpha: 0.1) : AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: schoolClass.isFull ? AppColors.error : AppColors.success,
                      ),
                    ),
                    child: Text(
                      schoolClass.isFull ? 'Đầy' : 'Còn chỗ',
                      style: TextStyle(
                        color: schoolClass.isFull ? AppColors.error : AppColors.success,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sĩ số: ${schoolClass.currentStudents}/${schoolClass.maxStudents}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        CustomProgressIndicator(
                          value: schoolClass.occupancyRate,
                          color: schoolClass.occupancyRate > 0.9 
                              ? AppColors.error 
                              : schoolClass.occupancyRate > 0.7 
                                  ? AppColors.warning 
                                  : AppColors.success,
                          height: 6,
                          showPercentage: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${(schoolClass.occupancyRate * 100).toInt()}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: schoolClass.occupancyRate > 0.9 
                          ? AppColors.error 
                          : schoolClass.occupancyRate > 0.7 
                              ? AppColors.warning 
                              : AppColors.success,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showClassDetail(SchoolClass schoolClass) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    
    try {
      final classDetails = await _classService.getClassDetails(schoolClass.id);
      final students = classDetails['students'] as List<dynamic>;
      
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getGradeColor(schoolClass.grade).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.class_,
                  color: _getGradeColor(schoolClass.grade),
                ),
              ),
              const SizedBox(width: 12),
              Text('Lớp ${schoolClass.className}'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Basic info
                  _buildDetailRow('GVCN', schoolClass.homeroomTeacherName),
                  _buildDetailRow('Khối', 'Lớp ${schoolClass.grade}'),
                  _buildDetailRow('Năm học', schoolClass.academicYear.toString()),
                  _buildDetailRow('Sĩ số thực tế', '${classDetails['totalStudents']}/${schoolClass.maxStudents} học sinh'),
                  
                  const Divider(height: 24),
                  
                  // Statistics
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${classDetails['maleStudents']}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              const Text('Nam', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.pink.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${classDetails['femaleStudents']}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.pink,
                                ),
                              ),
                              const Text('Nữ', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${classDetails['averageAge']}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const Text('Tuổi TB', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Occupancy indicator
                  Row(
                    children: [
                      Expanded(
                        child: CustomProgressIndicator(
                          value: classDetails['occupancyRate'] as double,
                          color: (classDetails['occupancyRate'] as double) > 0.9 
                              ? AppColors.error 
                              : (classDetails['occupancyRate'] as double) > 0.7 
                                  ? AppColors.warning 
                                  : AppColors.success,
                          height: 8,
                          showPercentage: false,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${((classDetails['occupancyRate'] as double) * 100).toInt()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: (classDetails['occupancyRate'] as double) > 0.9 
                              ? AppColors.error 
                              : (classDetails['occupancyRate'] as double) > 0.7 
                                  ? AppColors.warning 
                                  : AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Student list
                  Row(
                    children: [
                      const Text(
                        'Danh sách học sinh',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Dữ liệu thực tế',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  if (students.isNotEmpty)
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: student.gender == 'Nam' 
                                  ? Colors.blue.withValues(alpha: 0.2)
                                  : Colors.pink.withValues(alpha: 0.2),
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: student.gender == 'Nam' 
                                      ? Colors.blue 
                                      : Colors.pink,
                                ),
                              ),
                            ),
                            title: Text(
                              student.fullName,
                              style: const TextStyle(fontSize: 13),
                            ),
                            subtitle: Text(
                              'MSHS: ${student.studentCode} • ${student.gender}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    )
                  else
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          'Chưa có học sinh nào trong lớp',
                          style: TextStyle(
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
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
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi khi tải thông tin lớp: $e')),
        );
      }
    }
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}