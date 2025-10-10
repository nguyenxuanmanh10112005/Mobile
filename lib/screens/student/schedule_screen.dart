import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final List<String> _weekDays = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7'];
  final List<String> _periods = ['Tiết 1', 'Tiết 2', 'Tiết 3', 'Tiết 4', 'Tiết 5'];

  // Mock schedule data
  final Map<String, Map<String, String>> _schedule = {
    'Thứ 2': {
      'Tiết 1': 'Toán',
      'Tiết 2': 'Văn',
      'Tiết 3': 'Anh',
      'Tiết 4': 'Lý',
      'Tiết 5': 'Hóa',
    },
    'Thứ 3': {
      'Tiết 1': 'Sinh',
      'Tiết 2': 'Sử',
      'Tiết 3': 'Địa',
      'Tiết 4': 'Toán',
      'Tiết 5': 'Văn',
    },
    'Thứ 4': {
      'Tiết 1': 'Anh',
      'Tiết 2': 'Lý',
      'Tiết 3': 'Hóa',
      'Tiết 4': 'Sinh',
      'Tiết 5': 'GDCD',
    },
    'Thứ 5': {
      'Tiết 1': 'Toán',
      'Tiết 2': 'Văn',
      'Tiết 3': 'Anh',
      'Tiết 4': 'Thể dục',
      'Tiết 5': 'Tin học',
    },
    'Thứ 6': {
      'Tiết 1': 'Lý',
      'Tiết 2': 'Hóa',
      'Tiết 3': 'Sinh',
      'Tiết 4': 'Sử',
      'Tiết 5': 'Địa',
    },
    'Thứ 7': {
      'Tiết 1': 'Toán',
      'Tiết 2': 'Văn',
      'Tiết 3': 'Anh',
      'Tiết 4': 'Hoạt động tập thể',
      'Tiết 5': '',
    },
  };

  final Map<String, String> _timeSlots = {
    'Tiết 1': '7:00 - 7:45',
    'Tiết 2': '7:50 - 8:35',
    'Tiết 3': '8:40 - 9:25',
    'Tiết 4': '9:45 - 10:30',
    'Tiết 5': '10:35 - 11:20',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thời khóa biểu'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tính năng xuất PDF đang phát triển')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildClassInfo(),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: _buildScheduleTable(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primarySurface, AppColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lớp 10A1 - Năm học 2024-2025',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'GVCN: Nguyễn Thị Lan',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTable() {
    return DataTable(
      columnSpacing: 20,
      headingRowColor: MaterialStateProperty.all(AppColors.primarySurface),
      columns: [
        const DataColumn(
          label: Text(
            'Tiết/Thứ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        ..._weekDays.map((day) => DataColumn(
          label: Text(
            day,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        )),
      ],
      rows: _periods.map((period) {
        return DataRow(
          cells: [
            DataCell(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    period,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    _timeSlots[period] ?? '',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            ..._weekDays.map((day) {
              final subject = _schedule[day]?[period] ?? '';
              return DataCell(
                Container(
                  width: 80,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  decoration: BoxDecoration(
                    color: subject.isNotEmpty ? _getSubjectColor(subject) : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    subject,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: subject.isNotEmpty ? Colors.white : Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }),
          ],
        );
      }).toList(),
    );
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
      case 'Sử':
        return AppColors.subjectHistory;
      case 'Địa':
        return AppColors.subjectGeography;
      case 'GDCD':
        return AppColors.subjectCivics;
      case 'Thể dục':
        return AppColors.subjectPE;
      case 'Tin học':
        return AppColors.subjectIT;
      case 'Hoạt động tập thể':
        return AppColors.secondary;
      default:
        return AppColors.subjectDefault;
    }
  }
}