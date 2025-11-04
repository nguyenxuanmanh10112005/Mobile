import 'package:flutter/material.dart';
import '../../models/student.dart';
import 'add_edit_student_screen.dart';
import '../../utils/app_colors.dart';

class StudentDetailScreen extends StatelessWidget {
  final Student student;

  const StudentDetailScreen({super.key, required this.student});

  void _navigateToEdit(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditStudentScreen(student: student),
      ),
    );
    if (!context.mounted) return;
    if (result == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Học sinh'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _navigateToEdit(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getGradeColor(student.className),
                          _getGradeColor(student.className).withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                          color: _getGradeColor(student.className).withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        student.fullName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    student.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getGradeColor(student.className).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _getGradeColor(student.className)),
                    ),
                    child: Text(
                      'Lớp ${student.className}',
                      style: TextStyle(
                        color: _getGradeColor(student.className),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildInfoSection(
              'Thông tin cá nhân',
              [
                _buildInfoRow('Mã số học sinh:', student.studentCode),
                _buildInfoRow('Họ và tên:', student.fullName),
                _buildInfoRow('Ngày sinh:', _formatDate(student.dateOfBirth)),
                _buildInfoRow('Tuổi:', '${student.age} tuổi'),
                _buildInfoRow('Giới tính:', student.gender),
                _buildInfoRow('Địa chỉ:', student.address),
                _buildInfoRow('Điện thoại:', student.phone),
                _buildInfoRow('Email:', student.email),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoSection(
              'Thông tin phụ huynh',
              [
                _buildInfoRow('Tên phụ huynh:', student.parentName),
                _buildInfoRow('SĐT phụ huynh:', student.parentPhone),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoSection(
              'Thông tin học tập',
              [
                _buildInfoRow('Lớp:', student.className),
                _buildInfoRow('Năm học:', student.academicYear.toString()),
                _buildInfoRow('Trạng thái:', student.isActive ? 'Đang học' : 'Nghỉ học'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Card(
      elevation: 4,
      shadowColor: AppColors.shadow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [AppColors.surface, AppColors.surfaceVariant],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Color _getGradeColor(String className) {
    if (className.startsWith('10')) return AppColors.grade10;
    if (className.startsWith('11')) return AppColors.grade11;
    if (className.startsWith('12')) return AppColors.grade12;
    return AppColors.primary;
  }
}