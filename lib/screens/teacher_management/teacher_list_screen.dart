import 'package:flutter/material.dart';
import '../../models/teacher.dart';
import '../../services/teacher_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/gradient_card.dart';
import 'teacher_detail_screen.dart';
import 'add_edit_teacher_screen.dart';

class TeacherListScreen extends StatefulWidget {
  const TeacherListScreen({super.key});

  @override
  State<TeacherListScreen> createState() => _TeacherListScreenState();
}

class _TeacherListScreenState extends State<TeacherListScreen> {
  final TeacherService _teacherService = TeacherService();
  final TextEditingController _searchController = TextEditingController();
  List<Teacher> _filteredTeachers = [];

  @override
  void initState() {
    super.initState();
    _loadTeachers();
    _searchController.addListener(_filterTeachers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTeachers() async {
    try {
      final teachers = await _teacherService.getAllTeachers();
      setState(() {
        _filteredTeachers = teachers;
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _filterTeachers() async {
    try {
      final filtered = await _teacherService.searchTeachers(_searchController.text);
      setState(() {
        _filteredTeachers = filtered;
      });
    } catch (e) {
      // Handle error
    }
  }

  void _navigateToAddTeacher() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditTeacherScreen(),
      ),
    );
    if (result == true) {
      _loadTeachers();
    }
  }

  void _navigateToTeacherDetail(Teacher teacher) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeacherDetailScreen(teacher: teacher),
      ),
    );
    if (result == true) {
      _loadTeachers();
    }
  }

  void _deleteTeacher(Teacher teacher) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc chắn muốn xóa giáo viên ${teacher.fullName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () async {
                await _teacherService.deleteTeacher(teacher.id);
                await _loadTeachers();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã xóa giáo viên thành công')),
                );
              },
              child: Text('Xóa', style: TextStyle(color: AppColors.error)),
            ),
          ],
        );
      },
    );
  }

  Color _getSubjectColor(List<String> subjects) {
    if (subjects.isEmpty) return AppColors.subjectDefault;
    
    switch (subjects.first) {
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
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Tìm kiếm giáo viên',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatistics(),
              ],
            ),
          ),
          Expanded(
            child: _filteredTeachers.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_outline, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'Không có giáo viên nào',
                          style: TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredTeachers.length,
                    itemBuilder: (context, index) {
                      final teacher = _filteredTeachers[index];
                      return GradientCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        colors: [
                          AppColors.surface,
                          _getSubjectColor(teacher.subjects).withValues(alpha: 0.05),
                        ],
                        onTap: () => _navigateToTeacherDetail(teacher),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _getSubjectColor(teacher.subjects),
                                  _getSubjectColor(teacher.subjects).withValues(alpha: 0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              teacher.gender == 'Nam' ? Icons.man : Icons.woman,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          title: Text(
                            teacher.fullName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('MGV: ${teacher.teacherCode}'),
                              Text('Môn: ${teacher.subjects.join(', ')}'),
                              Text('SĐT: ${teacher.phone}'),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            onSelected: (value) {
                              if (value == 'edit') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddEditTeacherScreen(teacher: teacher),
                                  ),
                                ).then((result) {
                                  if (result == true) _loadTeachers();
                                });
                              } else if (value == 'delete') {
                                _deleteTeacher(teacher);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, color: AppColors.info),
                                    const SizedBox(width: 8),
                                    const Text('Sửa'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: AppColors.error),
                                    const SizedBox(width: 8),
                                    const Text('Xóa'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTeacher,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatistics() {
    return FutureBuilder<Map<String, int>>(
      future: _teacherService.getTeacherStatistics(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final stats = snapshot.data ?? {};
        
        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Tổng số',
                stats['Tổng số']?.toString() ?? '0',
                Icons.people,
                AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Nam',
                stats['Nam']?.toString() ?? '0',
                Icons.male,
                AppColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Nữ',
                stats['Nữ']?.toString() ?? '0',
                Icons.female,
                AppColors.secondary,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}