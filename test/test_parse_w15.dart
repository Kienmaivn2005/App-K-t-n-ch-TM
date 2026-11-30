// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_database.dart';

void main() {
  test('Test schedule for week 14 and week 15', () {
    final w14Items = TTNDatabase.getStudentScheduleItems('23103035', 14);
    print('Week 14 items count: ${w14Items.length}');
    expect(w14Items.length, 9);

    final w14Schedule = TTNDatabase.getStudentSchoolWeekSchedule('23103035', 14);
    expect(w14Schedule.isEmptyWeek, false);
    expect(w14Schedule.totalLessonsCount, 9);

    final w15Items = TTNDatabase.getStudentScheduleItems('23103035', 15);
    print('Week 15 items count: ${w15Items.length}');
    expect(w15Items.length, 3);

    final w15Schedule = TTNDatabase.getStudentSchoolWeekSchedule('23103035', 15);
    print('Week 15 schedule isEmpty: ${w15Schedule.isEmptyWeek}');
    print('Week 15 totalLessons: ${w15Schedule.totalLessonsCount}');
    expect(w15Schedule.isEmptyWeek, false);
    expect(w15Schedule.totalLessonsCount, 3);

    for (final it in w15Items) {
      print('  Week 15: ${it.courseName} (${it.periodString}) Day: ${it.dayOfWeek} Session: ${it.session} Room: ${it.room}');
    }
  });
}
