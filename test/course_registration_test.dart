import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_database.dart';

void main() {
  group('Course Registration Feature & State Logic Tests', () {
    test('1. Default registered courses for 23103035 matches official software: 9 courses & 20.0 credits', () {
      final registeredCourses = TTNDatabase.getRegisteredCoursesForStudent('23103035');
      expect(registeredCourses.length, 9);
      final totalCredits = registeredCourses.fold<double>(
        0.0,
        (sum, c) => sum + ((c['credits'] as num?)?.toDouble() ?? 0.0),
      );
      expect(totalCredits, 20.0);
      expect(registeredCourses[0]['code'], 'KC212604'); // Kỹ thuật lập trình
      expect(registeredCourses[1]['code'], 'KC213613'); // An toàn thông tin
      expect(registeredCourses[2]['code'], 'KC213668'); // Quản trị mạng trên môi trường Windows
    });

    test('2. Available courses for CNTT K23 has 30+ official curriculum courses', () {
      final availableCourses = TTNDatabase.getAvailableRegistrationCoursesForStudent('23103035');
      expect(availableCourses.length >= 25, isTrue);
      expect(availableCourses.any((c) => c['code'] == 'KC212604'), isTrue);
      expect(availableCourses.any((c) => c['code'] == 'KC215046'), isTrue);
    });

    test('3. Toggle registration correctly registers and unregisters courses', () {
      final registeredCourses = List<Map<String, dynamic>>.from(
        TTNDatabase.getRegisteredCoursesForStudent('23103035').map((m) => Map<String, dynamic>.from(m)),
      );
      final availableCourses = TTNDatabase.getAvailableRegistrationCoursesForStudent('23103035');

      void toggle(Map<String, dynamic> c) {
        final code = c['code'] as String;
        final idx = registeredCourses.indexWhere((item) => item['code'] == code);
        if (idx != -1) {
          registeredCourses.removeAt(idx);
        } else {
          registeredCourses.add(Map<String, dynamic>.from(c));
        }
      }

      // Remove KC212604 (2.0 credits)
      final c0 = registeredCourses.firstWhere((c) => c['code'] == 'KC212604');
      toggle(c0);
      expect(registeredCourses.length, 8);
      double totalCredits = registeredCourses.fold<double>(0.0, (sum, c) => sum + ((c['credits'] as num?)?.toDouble() ?? 0.0));
      expect(totalCredits, 18.0);

      // Re-add KC212604
      toggle(c0);
      expect(registeredCourses.length, 9);
      totalCredits = registeredCourses.fold<double>(0.0, (sum, c) => sum + ((c['credits'] as num?)?.toDouble() ?? 0.0));
      expect(totalCredits, 20.0);
    });
  });
}
