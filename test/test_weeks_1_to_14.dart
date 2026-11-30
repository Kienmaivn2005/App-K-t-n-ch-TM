// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_database.dart';

void main() {
  test('Check student 23103035 weeks 1 to 14', () {
    for (int w = 1; w <= 16; w++) {
      final schedule = TTNDatabase.getStudentSchoolWeekSchedule('23103035', w);
      print('Week $w: totalLessons = ${schedule.totalLessonsCount}, isEmpty = ${schedule.isEmptyWeek}');
      for (final session in schedule.grid.entries) {
        for (final day in session.value.entries) {
          for (final lesson in day.value) {
            print('   W$w ${session.key} T${day.key}: ${lesson.courseName} (${lesson.periodString}) Room: ${lesson.room}');
          }
        }
      }
    }
  });
}
