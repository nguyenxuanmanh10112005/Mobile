import 'package:flutter/material.dart';
import '../../models/student.dart';
import '../../services/student_service.dart';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student;

  const AddEditStudentScreen({super.key, this.student});

  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final StudentService _studentService = StudentService();
  
  late TextEditingController _studentCodeController;
  late TextEditingController _fullNameController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _parentNameController;
  late TextEditingController _parentPhoneController;
  late TextEditingController _classNameController;
  late TextEditingController _academicYearController;

  DateTime? _selectedDate;
  String _selectedGender = 'Nam';
  final List<String> _genders = ['Nam', 'Nữ'];
  final List<String> _classes = ['10A1', '10A2', '10A3', '11A1', '11A2', '11A3', '12A1', '12A2', '12A3'];

  bool get isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    _studentCodeController = TextEditingController(text: widget.student?.studentCode ?? '');
    _fullNameController = TextEditingController(text: widget.student?.fullName ?? '');
    _addressController = TextEditingController(text: widget.student?.address ?? '');
    _phoneController = TextEditingController(text: widget.student?.phone ?? '');
    _emailController = TextEditingController(text: widget.student?.email ?? '');
    _parentNameController = TextEditingController(text: widget.student?.parentName ?? '');
    _parentPhoneController = TextEditingController(text: widget.student?.parentPhone ?? '');
    _classNameController = TextEditingController(text: widget.student?.className ?? '');
    _academicYearController = TextEditingController(text: widget.student?.academicYear.toString() ?? DateTime.now().year.toString());

    if (widget.student != null) {
      _selectedDate = widget.student!.dateOfBirth;
      _selectedGender = widget.student!.gender;
    }
  }

  @override
  void dispose() {
    _studentCodeController.dispose();
    _fullNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _parentNameController.dispose();
    _parentPhoneController.dispose();
    _classNameController.dispose();
    _academicYearController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2006),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveStudent() async {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      // Kiểm tra mã học sinh đã tồn tại (chỉ khi thêm mới)
      if (!isEditing) {
        final existingStudent = await _studentService.getStudentByCode(_studentCodeController.text);
        if (existingStudent != null) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mã số học sinh đã tồn tại. Vui lòng sử dụng mã khác.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      final student = Student(
        id: widget.student?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        studentCode: _studentCodeController.text,
        fullName: _fullNameController.text,
        dateOfBirth: _selectedDate!,
        gender: _selectedGender,
        address: _addressController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        parentName: _parentNameController.text,
        parentPhone: _parentPhoneController.text,
        classId: _getClassId(_classNameController.text),
        className: _classNameController.text,
        academicYear: int.parse(_academicYearController.text),
      );

      try {
        if (isEditing) {
          await _studentService.updateStudent(student);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cập nhật học sinh thành công')),
          );
        } else {
          await _studentService.addStudent(student);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Thêm học sinh thành công')),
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
    } else if (_selectedDate == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ngày sinh')),
      );
    }
  }

  String _getClassId(String className) {
    // Simple mapping for demo
    final classMap = {
      '10A1': '1', '10A2': '2', '10A3': '3',
      '11A1': '4', '11A2': '5', '11A3': '6',
      '12A1': '7', '12A2': '8', '12A3': '9',
    };
    return classMap[className] ?? '1';
  }

  Future<void> _generateStudentCode() async {
    // Tạo mã học sinh tự động: HS + năm + số thứ tự
    final year = DateTime.now().year;
    final allStudents = await _studentService.getAllStudents();
    final nextNumber = allStudents.length + 1;
    final newCode = 'HS${year}${nextNumber.toString().padLeft(3, '0')}';
    
    // Kiểm tra mã đã tồn tại chưa
    final existing = await _studentService.getStudentByCode(newCode);
    if (existing == null) {
      setState(() {
        _studentCodeController.text = newCode;
      });
    } else {
      // Nếu đã tồn tại, thử với số tiếp theo
      for (int i = nextNumber + 1; i <= nextNumber + 100; i++) {
        final testCode = 'HS${year}${i.toString().padLeft(3, '0')}';
        final testExisting = await _studentService.getStudentByCode(testCode);
        if (testExisting == null) {
          setState(() {
            _studentCodeController.text = testCode;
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
        title: Text(isEditing ? 'Sửa Học sinh' : 'Thêm Học sinh'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveStudent,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildSection('Thông tin cơ bản', [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _studentCodeController,
                        decoration: const InputDecoration(
                          labelText: 'Mã số học sinh *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.badge),
                        ),
                        enabled: !isEditing,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Vui lòng nhập mã số học sinh';
                          }
                          return null;
                        },
                      ),
                    ),
                    if (!isEditing) ...[
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _generateStudentCode,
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
              _buildSection('Thông tin phụ huynh', [
                TextFormField(
                  controller: _parentNameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên phụ huynh *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.family_restroom),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập tên phụ huynh';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _parentPhoneController,
                  decoration: const InputDecoration(
                    labelText: 'SĐT phụ huynh *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_android),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập SĐT phụ huynh';
                    }
                    if (!RegExp(r'^[0-9]{10,11}$').hasMatch(value)) {
                      return 'Số điện thoại không hợp lệ';
                    }
                    return null;
                  },
                ),
              ]),
              const SizedBox(height: 24),
              _buildSection('Thông tin học tập', [
                DropdownButtonFormField<String>(
                  initialValue: _classes.contains(_classNameController.text) ? _classNameController.text : null,
                  decoration: const InputDecoration(
                    labelText: 'Lớp học *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.class_),
                  ),
                  items: _classes.map((className) {
                    return DropdownMenuItem(
                      value: className,
                      child: Text(className),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _classNameController.text = value!;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng chọn lớp học';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _academicYearController,
                  decoration: const InputDecoration(
                    labelText: 'Năm học *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.date_range),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Vui lòng nhập năm học';
                    }
                    final year = int.tryParse(value);
                    if (year == null || year < 2020 || year > 2030) {
                      return 'Năm học không hợp lệ';
                    }
                    return null;
                  },
                ),
              ]),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveStudent,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    isEditing ? 'Cập nhật' : 'Thêm học sinh',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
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
}