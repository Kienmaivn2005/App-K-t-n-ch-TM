import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_database.dart';

void main() {
  group('Timetable Week & Day Sync Tests', () {
    test('MSSV 23103035 in Week 14: Week Schedule and Day Schedule have 9 classes matching TTN Web', () {
      final rowsW14 = TTNDatabase.getStudentTimetableRows('23103035', null, null, 14);
      expect(rowsW14.length, equals(9));

      final scheduleW14 = TTNDatabase.getStudentSchoolWeekSchedule('23103035', 14);
      expect(scheduleW14.isEmptyWeek, isFalse);
      expect(scheduleW14.totalLessonsCount, equals(9));
    });

    test('MSSV 23103035 in Week 22 (Tuần nghỉ học kỳ): Week Schedule is empty (0 classes)', () {
      final scheduleW22 = TTNDatabase.getStudentSchoolWeekSchedule('23103035', 22);
      expect(scheduleW22.isEmptyWeek, isTrue);
      expect(scheduleW22.totalLessonsCount, equals(0));
    });

    test('MSSV 23103035 in Week 12: Week Schedule and Day Schedule have 9 classes', () {
      final scheduleW12 = TTNDatabase.getStudentSchoolWeekSchedule('23103035', 12);
      expect(scheduleW12.isEmptyWeek, isFalse);
      expect(scheduleW12.totalLessonsCount, equals(9));

      // Thứ 2: Sáng có LS Đảng
      final t2Morning = scheduleW12.getLessons('Sáng', 2);
      expect(t2Morning.length, equals(1));
      expect(t2Morning.first.courseName.contains('LS Đảng'), isTrue);
    });
  });
}
