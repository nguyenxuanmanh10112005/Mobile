import 'package:flutter/material.dart';
import '../../models/teacher.dart';
import '../../services/teacher_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/gradient_button.dart';

class AddEditTeacherScreen extends StatefulWidget {
  final Teacher? teacher;

  const AddEditTeacherScreen({super.key, this.teacher});

  @override
  State<AddEditTeacherScreen> createState() => _AddEditTeacherScreenState();
}

class _AddEditTeacherScreenState extends State<AddEditTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  final TeacherService _teacherService = TeacherService();
  
  late TextEditingController _teacherCodeController;
  late TextEditingController _fullNameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _qualificationController;

  DateTime? _selectedDate;
  String _selectedGender = 'Nam';
  List<String> _selectedSubjects = [];
  List<String> _selectedClasses = [];

  final List<String> _genders = ['Nam', 'Nữ'];
  final List<String> _subjects = ['Toán', 'Văn', 'Anh', 'Lý', 'Hóa', 'Sinh', 'Sử', 'Địa', 'GDCD', 'Thể dục', 'Tin học'];
  final List<String> _classes = ['10A1', '10A2', '10A3', '11A1', '11A2', '11A3', '12A1', '12A2', '12A3'];

  bool get isEditing => widget.teacher != null;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _teacherCodeController = TextEditingController(text: widget.teacher?.teacherCode ?? '');
    _fullNameController = TextEditingController(text: widget.teacher?.fullName ?? '');
    _addressController = TextEditingController(text: widget.teacher?.address ?? '');
    _phoneController = TextEditingController(text: widget.teacher?.phone ?? '');
    _emailController = TextEditingController(text: widget.teacher?.email ?? '');
    _qualificationController = TextEditingController(text: widget.teacher?.qualification ?? '');

    if (widget.teacher != null) {
      _selectedDate = widget.teacher!.dateOfBirth;
      _selectedGender = widget.teacher!.gender;
      _selectedSubjects = List.from(widget.teacher!.subjects);
      _selectedClasses = List.from(widget.teacher!.classIds);
    }
  }

  @override
  void dispose() {
    _teacherCodeController.dispose();
    _fullNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _qualificationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(1980),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveTeacher() async {
    if (_formKey.currentState!.validate() && _selectedDate != null && _selectedSubjects.isNotEmpty) {
      // Kiểm tra mã giáo viên đã tồn tại (chỉ khi thêm mới)
      if (!isEditing) {
        final existingTeacher = await _teacherService.getTeacherByCode(_teacherCodeController.text);
        if (existingTeacher != null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mã giáo viên đã tồn tại. Vui lòng sử dụng mã khác.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      final teacher = Teacher(
        id: widget.teacher?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        teacherCode: _teacherCodeController.text,
        fullName: _fullNameController.text,
        dateOfBirth: _selectedDate!,
        gender: _selectedGender,
        address: _addressController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        qualification: _qualificationController.text,
        subjects: _selectedSubjects,
        classIds: _selectedClasses.map((className) => _getClassId(className)).toList(),
        isActive: true,
      );

      try {
        if (isEditing) {
          await _teacherService.updateTeacher(teacher);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cập nhật giáo viên thành công')),
          );
        } else {
          await _teacherService.addTeacher(teacher);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thêm giáo viên thành công')),
          );
        }

        if (!mounted) return;
        Navigator.pop(context, true);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      if (_selectedDate == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn ngày sinh')),
        );
      }
      if (_selectedSubjects.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn ít nhất một môn giảng dạy')),
        );
      }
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

  Future<void> _generateTeacherCode() async {
    // Tạo mã giáo viên tự động: GV + năm + số thứ tự
    final year = DateTime.now().year;
    final allTeachers = await _teacherService.getAllTeachers();
    final nextNumber = allTeachers.length + 1;
    final newCode = 'GV${year}${nextNumber.toString().padLeft(3, '0')}';
    
    // Kiểm tra mã đã tồn tại chưa
    final existing = await _teacherService.getTeacherByCode(newCode);
    if (existing == null) {
      setState(() {
        _teacherCodeController.text = newCode;
      });
    } else {
      // Nếu đã tồn tại, thử với số tiếp theo
      for (int i = nextNumber + 1; i <= nextNumber + 100; i++) {
        final testCode = 'GV${year}${i.toString().padLeft(3, '0')}';
        final testExisting = await _teacherService.getTeacherByCode(testCode);
        if (testExisting == null) {
          setState(() {
            _teacherCodeController.text = testCode;
          });
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Sửa Giáo viên' : 'Thêm Giáo viên'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveTeacher,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSection('Thông tin cơ bản', [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _teacherCodeController,
                        decoration: const InputDecoration(
                          labelText: 'Mã giáo viên *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.badge),
                        ),
                        enabled: !isEditing,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập mã giáo viên';
                          }
                          return null;
                        },
                      ),
                    ),
                    if (!isEditing) ...[
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _generateTeacherCode,
                        icon: const Icon(Icons.auto_awesome, size: 16),
                        label: const Text('Tự động'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(
                    labelText: 'Họ và tên *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập họ và tên';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Ngày sinh *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _selectedDate != null
                          ? '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}'
                          : 'Chọn ngày sinh',
                      style: TextStyle(
                        color: _selectedDate != null ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedGender,
                  decoration: const InputDecoration(
                    labelText: 'Giới tính',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.wc),
                  ),
                  items: _genders.map((gender) {
                    return DropdownMenuItem(
                      value: gender,
                      child: Text(gender),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGender = value!;
                    });
                  },
                ),
              ]),
              const SizedBox(height: 24),
              _buildSection('Thông tin liên hệ', [
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Địa chỉ *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.home),
                  ),
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập địa chỉ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Số điện thoại *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập số điện thoại';
                    }
                    if (!RegExp(r'^[0-9]{10,11}$').hasMatch(value)) {
                      return 'Số điện thoại không hợp lệ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập email';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Email không hợp lệ';
                    }
                    return null;
                  },
                ),
              ]),
              const SizedBox(height: 24),
              _buildSection('Thông tin nghề nghiệp', [
                TextFormField(
                  controller: _qualificationController,
                  decoration: const InputDecoration(
                    labelText: 'Trình độ học vấn *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.school),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập trình độ học vấn';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildSubjectSelection(),
                const SizedBox(height: 16),
                _buildClassSelection(),
              ]),
              const SizedBox(height: 32),
              GradientButton(
                text: isEditing ? 'Cập nhật' : 'Thêm giáo viên',
                width: double.infinity,
                onPressed: _saveTeacher,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildSubjectSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Môn giảng dạy *',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _subjects.map((subject) {
            final isSelected = _selectedSubjects.contains(subject);
            return FilterChip(
              label: Text(subject),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedSubjects.add(subject);
                  } else {
                    _selectedSubjects.remove(subject);
                  }
                });
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.3),
              checkmarkColor: AppColors.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildClassSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lớp phụ trách',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _classes.map((className) {
            final isSelected = _selectedClasses.contains(className);
            return FilterChip(
              label: Text(className),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedClasses.add(className);
                  } else {
                    _selectedClasses.remove(className);
                  }
                });
              },
              selectedColor: AppColors.secondary.withValues(alpha: 0.3),
              checkmarkColor: AppColors.secondary,
            );
          }).toList(),
        ),
      ],
    );
  }
}