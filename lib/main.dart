import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const HighSchoolManagementApp());
}

class HighSchoolManagementApp extends StatelessWidget {
  const HighSchoolManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hệ thống Quản lý Học sinh THPT',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
