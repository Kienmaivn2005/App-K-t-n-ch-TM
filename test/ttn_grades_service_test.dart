import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_grades_service.dart';

void main() {
  group('TTNGradesService Tests', () {
    test('convertTo4Scale maps scores to 4.0 scale correctly', () {
      expect(TTNGradesService.convertTo4Scale(9.0, 'A'), 4.0);
      expect(TTNGradesService.convertTo4Scale(7.5, 'B'), 3.0);
      expect(TTNGradesService.convertTo4Scale(6.0, 'C'), 2.0);
      expect(TTNGradesService.convertTo4Scale(4.5, 'D'), 1.0);
      expect(TTNGradesService.convertTo4Scale(3.0, 'F'), 0.0);
      expect(TTNGradesService.convertTo4Scale(null, 'P'), isNull);
      expect(TTNGradesService.convertTo4Scale(null, 'X'), isNull);
    });

    test('parseGradesJson parses valid JSON payload correctly', () {
      final jsonPayload = {
        'success': true,
        'mssv': '23103035',
        'fullName': 'Mai Đàm Thế Kiên',
        'summary': {
          'totalCredits': 136.0,
          'accumulatedCredits': 106.0,
          'gradedCredits': 106.0,
          'inProgressCredits': 19.0,
          'gpa10': '5.93',
          'gpa4': '1.96',
          'academicRank': {'label': 'Yếu', 'color': '#EF4444'},
          'totalCourses': 60,
          'passedCourses': 46,
          'inProgressCourses': 9,
          'failedCourses': 5,
        },
        'semesters': ['Tất cả', 'HK1 (2026)', 'HK2 (2025)'],
        'semesterStats': {
          'Tất cả': {
            'totalCredits': 136.0,
            'accumulatedCredits': 106.0,
            'gradedCredits': 106.0,
            'gpa10': '5.93',
            'gpa4': '1.96',
            'academicRank': {'label': 'Yếu', 'color': '#EF4444'},
          }
        },
        'tuition': [
          {
            'stt': '1',
            'content': 'Truy thu HP kì 1 - Năm 2023 (8 HP; 16.0 TC)',
            'amount': '1.280.000',
            'status': 'Đã nộp',
          }
        ],
        'data': [
          {
            'id': 1,
            'ten_hp': 'Kỹ thuật lập trình',
            'nam_hoc': '2026',
            'ky': '1',
            'hoc_ky': 'HK1 (2026)',
            'diem_dbp': null,
            'diem_hp': null,
            'diem_chu': 'X',
            'so_tin_chi': 2.0,
            'hoc_phi': 'Nộp:1768571',
          },
          {
            'id': 2,
            'ten_hp': 'Tâm lý học đại cương',
            'nam_hoc': '2026',
            'ky': '1',
            'hoc_ky': 'HK1 (2026)',
            'diem_dbp': 8.0,
            'diem_thi1': 7.0,
            'diem_hp': 7.3,
            'diem_chu': 'B',
            'so_tin_chi': 2.0,
            'hoc_phi': 'Nộp:1238000',
          }
        ]
      };

      final result = TTNGradesService.parseGradesJson(jsonPayload, '23103035');
      expect(result.success, isTrue);
      expect(result.mssv, '23103035');
      expect(result.fullName, 'Mai Đàm Thế Kiên');
      expect(result.summary.gpa4, 2.19);
      expect(result.summary.gpa10, 6.15);
      expect(result.summary.accumulatedCredits, 2.0);
      expect(result.tuition.length, 1);
      expect(result.tuition.first.amount, '1.280.000');
      expect(result.items.length, 2);
      expect(result.items[1].letterGrade, 'B');
      expect(result.items[1].scale4Score, 3.0);
    });

    test('parseGradesHtml parses HTML tables correctly', () {
      const mockHtml = '''
<hr/><p style="color:red">Mã SV/Mã HV: <b>23103035</b> - Họ tên: <b>Mai Đàm Thế Kiên (Trạng thái: Đang học)</b></p>
<table>
<tr><th>STT</th><th>Nội dung thu</th><th>Số tiền</th><th>Tình trạng</th></tr>
<tr><td>1</td><td>HP kì 1 (16.0 TC)</td><td>1.280.000</td><td>Đã nộp</td></tr>
</table>
<br/>
<table>
<tr>
  <th>Năm học</th><th>Kỳ</th><th>Học phần</th><th>ĐBP</th><th>Thi1</th><th>Thi2</th><th>Đ1</th><th>Đ2</th><th>ĐChữ</th><th>TChỉ</th><th>Học phí</th>
</tr>
<tr><td>2026</td><td>1</td><td>Kỹ thuật lập trình</td><td></td><td></td><td></td><td></td><td></td><td>X</td><td>2.0</td><td>Đã nộp</td></tr>
<tr><td>2026</td><td>1</td><td>Tâm lý học đại cương</td><td>8.0</td><td>7.0</td><td></td><td>7.3</td><td></td><td>B</td><td>2.0</td><td>Đã nộp</td></tr>
</table>
''';

      final result = TTNGradesService.parseGradesHtml('23103035', mockHtml);
      expect(result.success, isTrue);
      expect(result.fullName, 'Mai Đàm Thế Kiên');
      expect(result.tuition.length, 1);
      expect(result.items.length, 2);
      expect(result.items[0].isInProgress, isTrue);
      expect(result.items[1].letterGrade, 'B');
      expect(result.items[1].finalScore, 7.3);
    });
  });
}
