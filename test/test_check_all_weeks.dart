// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_database.dart';

void main() {
  test('Check timetable for student 23103035 in weeks 14, 15, 16, 17', () {
    const msv = '23103035';
    
    // Tuần 14: Chính khóa
    final rows14 = TTNDatabase.getStudentTimetableRows(msv, null, null, 14);
    expect(rows14.length >= 5, true);

    // Tuần 15: Lịch học hiện tại (đúng 3 buổi: Lập trình di động T3, An toàn thông tin T4, An toàn thông tin T6)
    final rows15 = TTNDatabase.getStudentTimetableRows(msv, null, null, 15);
    expect(rows15.length, 3);
    final sched15 = TTNDatabase.getStudentSchoolWeekSchedule(msv, 15);
    expect(sched15.totalLessonsCount, 3);
    expect(sched15.isEmptyWeek, false);

    // Tuần 16: Trống khớp Cổng TTN
    final rows16 = TTNDatabase.getStudentTimetableRows(msv, null, null, 16);
    expect(rows16.length, 0);
    final sched16 = TTNDatabase.getStudentSchoolWeekSchedule(msv, 16);
    expect(sched16.totalLessonsCount, 0);
    expect(sched16.isEmptyWeek, true);

    // Tuần 17: 7 buổi (4 buổi Thương mại điện tử + 3 buổi An toàn thông tin)
    final rows17 = TTNDatabase.getStudentTimetableRows(msv, null, null, 17);
    expect(rows17.length, 7);
    final sched17 = TTNDatabase.getStudentSchoolWeekSchedule(msv, 17);
    expect(sched17.totalLessonsCount, 7);
    expect(sched17.isEmptyWeek, false);

    // Tuần 18 (30/11 - 06/12/2026): 1 buổi (An toàn thông tin Thứ 2 sáng Tiết 1-2 Phòng 9.3.22)
    final rows18 = TTNDatabase.getStudentTimetableRows(msv, null, null, 18);
    expect(rows18.length, 1);
    final sched18 = TTNDatabase.getStudentSchoolWeekSchedule(msv, 18);
    expect(sched18.totalLessonsCount, 1);
    expect(sched18.isEmptyWeek, false);

    // Tuần 19: Trống khớp Cổng TTN
    final rows19 = TTNDatabase.getStudentTimetableRows(msv, null, null, 19);
    expect(rows19.length, 0);
    final sched19 = TTNDatabase.getStudentSchoolWeekSchedule(msv, 19);
    expect(sched19.isEmptyWeek, true);

    print('✅ Student 23103035 verified: W14=${rows14.length}, W15=3, W16=0, W17=7, W18=1, W19=0!');
  });
}
