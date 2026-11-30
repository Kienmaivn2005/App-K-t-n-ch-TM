import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_database.dart';
import 'package:uniplan_ai/providers/planner_provider.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('TTNDatabase Admin & Student Authentication Tests', () {
    test('Verify default admin credentials', () {
      expect(TTNDatabase.verifyAdmin('admin', 'admin123'), isTrue);
      expect(TTNDatabase.verifyAdmin('admin@ttn.edu.vn', 'admin123'), isTrue);
      expect(TTNDatabase.verifyAdmin('admin', 'wrong_pass'), isFalse);
      expect(TTNDatabase.verifyAdmin('unknown_admin', 'admin123'), isFalse);
    });

    test('Register new admin with valid secret key', () {
      final success = TTNDatabase.registerAdmin(
        username: 'admin_test_khoa',
        password: 'password123',
        fullName: 'TS. Trưởng Khoa CNTT',
        role: 'Trưởng Khoa CNTT',
        email: 'khoacntt@ttn.edu.vn',
        secretKey: 'TTNADMIN',
      );
      expect(success, isTrue);
      expect(TTNDatabase.verifyAdmin('admin_test_khoa', 'password123'), isTrue);

      final profile = TTNDatabase.getAdmin('admin_test_khoa');
      expect(profile, isNotNull);
      expect(profile!['fullName'], equals('TS. Trưởng Khoa CNTT'));
    });

    test('Reject admin registration with invalid secret key', () {
      final success = TTNDatabase.registerAdmin(
        username: 'fake_admin',
        password: 'password123',
        fullName: 'Hacker',
        role: 'Unknown',
        email: 'hacker@ttn.edu.vn',
        secretKey: 'WRONG_SECRET_KEY',
      );
      expect(success, isFalse);
      expect(TTNDatabase.verifyAdmin('fake_admin', 'password123'), isFalse);
    });

    test('Register new student and verify password', () {
      TTNDatabase.addCustomStudent(
        studentId: '23999999',
        fullName: 'Lê Hoàng Đăng Ký',
        major: 'Công nghệ thông tin',
        cohort: 'K23',
        password: 'mysecurepwd',
      );

      expect(TTNDatabase.verifyPassword('23999999', 'mysecurepwd'), isTrue);
      expect(TTNDatabase.verifyPassword('23999999', 'wrongpwd'), isFalse);
      final student = TTNDatabase.getStudent('23999999');
      expect(student, isNotNull);
      expect(student!['fullName'], equals('Lê Hoàng Đăng Ký'));
    });
  });

  group('PlannerProvider Authentication State Tests', () {
    test('Default state requires authentication', () {
      final planner = PlannerProvider();
      expect(planner.isAuthenticated, isFalse);
      expect(planner.isAdmin, isFalse);
      expect(planner.adminProfile, isNull);
    });

    test('Student login updates state correctly', () {
      final planner = PlannerProvider();
      planner.login(
        studentId: '23103035',
        password: 'pwd',
        fullName: 'Mai Đàm Thế Kiên',
      );
      expect(planner.isAuthenticated, isTrue);
      expect(planner.isAdmin, isFalse);
      expect(planner.adminProfile, isNull);
      expect(planner.profile.studentId, equals('23103035'));
    });

    test('Admin login updates state correctly', () {
      final planner = PlannerProvider();
      planner.loginAdmin(
        username: 'admin',
        fullName: 'TS. Trần Quản Trị',
        role: 'Trưởng phòng Đào tạo',
        email: 'admin@ttn.edu.vn',
      );
      expect(planner.isAuthenticated, isTrue);
      expect(planner.isAdmin, isTrue);
      expect(planner.adminProfile, isNotNull);
      expect(planner.adminProfile!['username'], equals('admin'));
      expect(planner.adminProfile!['fullName'], equals('TS. Trần Quản Trị'));
    });

    test('Logout clears authentication state', () {
      final planner = PlannerProvider();
      planner.loginAdmin(
        username: 'admin',
        fullName: 'TS. Trần Quản Trị',
      );
      expect(planner.isAuthenticated, isTrue);
      planner.logout();
      expect(planner.isAuthenticated, isFalse);
      expect(planner.isAdmin, isFalse);
      expect(planner.adminProfile, isNull);
    });
  });
}

