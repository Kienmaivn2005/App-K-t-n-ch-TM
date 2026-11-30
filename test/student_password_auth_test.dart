import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_database.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('TTNDatabase Password Authentication Strict Tests', () {
    test('Verify password for Mai Đàm Thế Kiên 23103035', () {
      // Mật khẩu app thực tế của Kiên
      expect(TTNDatabase.verifyPassword('23103035', 'Kien21112005@'), isTrue);
      expect(TTNDatabase.verifyPassword('23103035', 'kien21112005@'), isTrue);
      expect(TTNDatabase.verifyPassword('23103035', 'Kiên21112005@'), isTrue);

      // Mật khẩu ngày sinh
      expect(TTNDatabase.verifyPassword('23103035', '21112005'), isTrue);
      expect(TTNDatabase.verifyPassword('23103035', '21/11/2005'), isTrue);

      // Mật khẩu sai bị từ chối
      expect(TTNDatabase.verifyPassword('23103035', 'wrongpass'), isFalse);
      expect(TTNDatabase.verifyPassword('23103035', '123456'), isFalse);
    });

    test('Verify password for other student IDs', () {
      // Nguyễn Huy Hoàng 23103023
      expect(TTNDatabase.verifyPassword('23103023', 'Hoang22082005@'), isTrue);
      expect(TTNDatabase.verifyPassword('23103023', '22082005'), isTrue);
      expect(TTNDatabase.verifyPassword('23103023', '123456'), isFalse);
      expect(TTNDatabase.verifyPassword('23103023', 'randompwd'), isFalse);

      // Y Kuin Kbuôr 23103029
      expect(TTNDatabase.verifyPassword('23103029', '15042005'), isTrue);
      expect(TTNDatabase.verifyPassword('23103029', 'randompwd'), isFalse);

      // Nguyễn Hoàng Nam 23772018
      expect(TTNDatabase.verifyPassword('23772018', 'Nam28052005@'), isTrue);
      expect(TTNDatabase.verifyPassword('23772018', '28052005'), isTrue);
      expect(TTNDatabase.verifyPassword('23772018', 'wrongpwd'), isFalse);
    });

    test('Non-existent student ID is rejected', () {
      expect(TTNDatabase.verifyPassword('00000000', '123456'), isFalse);
    });

    test('Custom registered student password works strictly', () {
      TTNDatabase.addCustomStudent(
        studentId: '23999998',
        fullName: 'Nguyễn Văn Test',
        major: 'Công nghệ thông tin',
        cohort: 'K23',
        password: 'secure_password_99',
      );
      expect(TTNDatabase.verifyPassword('23999998', 'secure_password_99'), isTrue);
      expect(TTNDatabase.verifyPassword('23999998', 'wrong_password'), isFalse);
    });
  });
}
