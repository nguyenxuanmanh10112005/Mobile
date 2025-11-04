import 'package:flutter/material.dart';
import '../../models/teacher.dart';
import '../../utils/app_colors.dart';
import '../../widgets/gradient_card.dart';
import 'add_edit_teacher_screen.dart';

class TeacherDetailScreen extends StatelessWidget {
  final Teacher teacher;

  const TeacherDetailScreen({super.key, required this.teacher});

  void _navigateToEdit(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTeacherScreen(teacher: teacher),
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
        title: const Text('Chi tiết Giáo viên'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _navigateToEdit(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 24),
            _buildInfoSection(
              'Thông tin cá nhân',
              [
                _buildInfoRow('Mã giáo viên:', teacher.teacherCode),
                _buildInfoRow('Họ và tên:', teacher.fullName),
                _buildInfoRow('Ngày sinh:', _formatDate(teacher.dateOfBirth)),
                _buildInfoRow('Tuổi:', '${_calculateAge(teacher.dateOfBirth)} tuổi'),
                _buildInfoRow('Giới tính:', teacher.gender),
                _buildInfoRow('Địa chỉ:', teacher.address),
                _buildInfoRow('Điện thoại:', teacher.phone),
                _buildInfoRow('Email:', teacher.email),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoSection(
              'Thông tin nghề nghiệp',
              [
                _buildInfoRow('Trình độ:', teacher.qualification),
                _buildInfoRow('Môn giảng dạy:', teacher.subjects.join(', ')),
                _buildInfoRow('Số lớp phụ trách:', teacher.classIds.length.toString()),
                _buildInfoRow('Trạng thái:', teacher.isActive ? 'Đang công tác' : 'Nghỉ việc'),
              ],
            ),
            const SizedBox(height: 16),
            _buildSubjectsSection(),
            const SizedBox(height: 16),
            _buildClassesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _getSubjectColor(),
                  _getSubjectColor().withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: _getSubjectColor().withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                teacher.gender == 'Nam' ? Icons.man : Icons.woman,
                size: 50,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            teacher.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getSubjectColor().withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _getSubjectColor()),
            ),
            child: Text(
              'Giáo viên ${teacher.subjects.join(', ')}',
              style: TextStyle(
                color: _getSubjectColor(),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return GradientCard(
      colors: [AppColors.surface, AppColors.surfaceVariant],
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
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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

  Widget _buildSubjectsSection() {
    return GradientCard(
      colors: [AppColors.surface, AppColors.surfaceVariant],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Môn giảng dạy',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: teacher.subjects.map((subject) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getSubjectColorByName(subject),
                      _getSubjectColorByName(subject).withValues(alpha: 0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  subject,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildClassesSection() {
    return GradientCard(
      colors: [AppColors.surface, AppColors.surfaceVariant],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lớp phụ trách',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          if (teacher.classIds.isEmpty)
            Text(
              'Chưa được phân công lớp',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: teacher.classIds.map((classId) {
                final className = _getClassNameById(classId);
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Text(
                    className,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  int _calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    return age;
  }

  Color _getSubjectColor() {
    if (teacher.subjects.isEmpty) return AppColors.subjectDefault;
    return _getSubjectColorByName(teacher.subjects.first);
  }

  Color _getSubjectColorByName(String subject) {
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
      case 'Sử':
        return AppColors.subjectHistory;
      case 'Địa':
        return AppColors.subjectGeography;
      default:
        return AppColors.subjectDefault;
    }
  }

  String _getClassNameById(String classId) {
    // Simple mapping for demo
    final classMap = {
      '1': '10A1', '2': '10A2', '3': '10A3',
      '4': '11A1', '5': '11A2', '6': '11A3',
      '7': '12A1', '8': '12A2', '9': '12A3',
    };
    return classMap[classId] ?? 'Lớp $classId';
  }
}