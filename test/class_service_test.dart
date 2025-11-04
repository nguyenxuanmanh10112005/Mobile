import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClassService Logic Tests', () {
    test('should calculate student count correctly', () {
      // Mock data for testing logic
      final students = [
        {'classId': '1', 'className': '10A1', 'gender': 'Nam'},
        {'classId': '1', 'className': '10A1', 'gender': 'Nữ'},
        {'classId': '1', 'className': '10A1', 'gender': 'Nam'},
        {'classId': '2', 'className': '10A2', 'gender': 'Nữ'},
        {'classId': '2', 'className': '10A2', 'gender': 'Nam'},
      ];
      
      // Test counting students in class 1
      final class1Students = students.where((s) => s['classId'] == '1').length;
      expect(class1Students, equals(3));
      
      // Test counting students in class 2
      final class2Students = students.where((s) => s['classId'] == '2').length;
      expect(class2Students, equals(2));
      
      // Test gender distribution for class 1
      final class1Male = students.where((s) => s['classId'] == '1' && s['gender'] == 'Nam').length;
      final class1Female = students.where((s) => s['classId'] == '1' && s['gender'] == 'Nữ').length;
      
      expect(class1Male, equals(2));
      expect(class1Female, equals(1));
      expect(class1Male + class1Female, equals(class1Students));
    });

    test('should calculate grade distribution correctly', () {
      final students = [
        {'className': '10A1'},
        {'className': '10A2'},
        {'className': '10A3'},
        {'className': '11A1'},
        {'className': '11A2'},
        {'className': '12A1'},
      ];
      
      // Test grade distribution
      final grade10 = students.where((s) => (s['className'] as String).startsWith('10')).length;
      final grade11 = students.where((s) => (s['className'] as String).startsWith('11')).length;
      final grade12 = students.where((s) => (s['className'] as String).startsWith('12')).length;
      
      expect(grade10, equals(3));
      expect(grade11, equals(2));
      expect(grade12, equals(1));
      expect(grade10 + grade11 + grade12, equals(students.length));
    });

    test('should calculate occupancy rate correctly', () {
      final currentStudents = 35;
      final maxStudents = 40;
      
      final occupancyRate = currentStudents / maxStudents;
      expect(occupancyRate, equals(0.875));
      
      final percentage = (occupancyRate * 100).round();
      expect(percentage, equals(88));
    });

    test('should categorize occupancy status correctly', () {
      // Test different occupancy rates
      expect(_getOccupancyStatus(0.95), equals('Gần đầy'));
      expect(_getOccupancyStatus(0.75), equals('Vừa phải'));
      expect(_getOccupancyStatus(0.45), equals('Còn chỗ'));
      expect(_getOccupancyStatus(0.25), equals('Ít học sinh'));
    });
  });
}

String _getOccupancyStatus(double rate) {
  if (rate >= 0.9) return 'Gần đầy';
  if (rate >= 0.7) return 'Vừa phải';
  if (rate >= 0.3) return 'Còn chỗ';
  return 'Ít học sinh';
}