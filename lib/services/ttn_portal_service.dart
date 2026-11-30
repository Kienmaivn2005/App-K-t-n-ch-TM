import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../domain/models/school_week_schedule.dart';
import 'academic_date_engine.dart';
import 'storage_service.dart';
import 'ttn_database.dart';

/// Kết quả tra cứu thời khóa biểu trực tuyến từ Cổng TTN
class TTNPortalFetchResult {
  final bool success;
  final String msv;
  final String fullName;
  final String? errorMessage;
  final int totalLessons;
  final List<Map<String, dynamic>> slots;
  final Map<int, SchoolWeekSchedule> weekSchedules;

  const TTNPortalFetchResult({
    required this.success,
    required this.msv,
    required this.fullName,
    this.errorMessage,
    this.totalLessons = 0,
    this.slots = const [],
    this.weekSchedules = const {},
  });

  factory TTNPortalFetchResult.failed(String msv, String error) {
    return TTNPortalFetchResult(
      success: false,
      msv: msv,
      fullName: '',
      errorMessage: error,
    );
  }
}

/// ============================================================================
/// TTN PORTAL SERVICE
/// Tự động lấy dữ liệu thời khóa biểu chính xác từ web:
/// https://www.ttn.edu.vn/index.php/component/tnu/?view=sinhvien
/// (Endpoint: https://www.ttn.edu.vn/libraries/tnu/tkbieusinhvien.php)
/// ============================================================================
class TTNPortalService {
  static const String portalUrl = 'https://www.ttn.edu.vn/libraries/tnu/tkbieusinhvien.php';

  /// Cache dữ liệu thời khóa biểu đã tải về theo mã sinh viên
  static final Map<String, TTNPortalFetchResult> _cachedResults = {};

  /// Kiểm tra xem MSSV đã có trong cache chưa
  static bool hasCached(String msv) => _cachedResults.containsKey(msv.trim());

  /// Lấy kết quả từ cache nếu có
  static TTNPortalFetchResult? getCached(String msv) => _cachedResults[msv.trim()];

  /// Tra cứu thời khóa biểu của một sinh viên bất kỳ từ web trường TTN
  static Future<TTNPortalFetchResult> fetchStudentTimetable(String msv) async {
    final cleanMsv = msv.trim();
    if (cleanMsv.isEmpty) {
      return TTNPortalFetchResult.failed(cleanMsv, 'Mã số sinh viên không được để trống');
    }

    String? htmlResponse;
    String? lastError;

    // 1. Thử gọi qua Proxy nội bộ nếu đang chạy trên Flutter Web (tránh lỗi CORS trình duyệt)
    if (kIsWeb) {
      final originsToTry = <String>{
        Uri.base.origin,
        'http://127.0.0.1:8080',
        'http://127.0.0.1',
        'http://localhost:8080',
        'http://localhost',
        'http://192.168.1.4:8080',
        'http://192.168.1.4',
        'http://192.168.1.66:8080',
        'http://192.168.1.66',
        'http://192.168.1.60:8080',
        'http://192.168.1.60',
      }.toList();

      for (final orig in originsToTry) {
        if (htmlResponse != null && htmlResponse.isNotEmpty) break;
        try {
          final proxyUri = Uri.parse('$orig/api/ttn?msv=$cleanMsv');
          final res = await http.get(proxyUri).timeout(const Duration(seconds: 8));
          if (res.statusCode == 200 && res.body.isNotEmpty && !res.body.startsWith('Error:')) {
            htmlResponse = utf8.decode(res.bodyBytes, allowMalformed: true);
            break;
          }
        } catch (e) {
          lastError = e.toString();
        }

        if (htmlResponse == null || htmlResponse.isEmpty) {
          try {
            final schedUri = Uri.parse('$orig/api/student/schedule/$cleanMsv');
            final res = await http.get(schedUri).timeout(const Duration(seconds: 8));
            if (res.statusCode == 200 && res.body.isNotEmpty && !res.body.startsWith('Error:')) {
              htmlResponse = utf8.decode(res.bodyBytes, allowMalformed: true);
              break;
            }
          } catch (_) {}
        }
      }
    }

    // 2. Thử gọi trực tiếp đến cổng đào tạo TTN (Hoạt động tốt trên Native Android, iOS, Windows, macOS)
    if (htmlResponse == null || htmlResponse.isEmpty) {
      try {
        final uri = Uri.parse(portalUrl);
        final response = await http.post(
          uri,
          headers: {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
            'Referer': 'https://www.ttn.edu.vn/index.php/component/tnu/?view=sinhvien',
            'X-Requested-With': 'XMLHttpRequest',
          },
          body: {
            'msv': cleanMsv,
            'dk': '10',
          },
        ).timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          htmlResponse = utf8.decode(response.bodyBytes, allowMalformed: true);
        } else {
          lastError = 'Cổng trường trả về mã lỗi HTTP: ${response.statusCode}';
        }
      } catch (e) {
        lastError = 'Không thể kết nối đến web trường ttn.edu.vn ($e)';
      }
    }

    // 3. Nếu lấy được HTML từ web trường, tiến hành phân giải DOM
    if (htmlResponse != null && htmlResponse.isNotEmpty) {
      try {
        final parsed = parsePortalHtml(cleanMsv, htmlResponse);
        if (parsed.success) {
          _cachedResults[cleanMsv] = parsed;
          // Lưu HTML vào bộ nhớ cục bộ để dùng offline vĩnh viễn
          StorageService.saveTTNHtml(cleanMsv, htmlResponse);
          // Đồng bộ tự động vào cơ sở dữ liệu TTNDatabase
          TTNDatabase.registerOrUpdateStudentFromWeb(
            msv: cleanMsv,
            fullName: parsed.fullName,
            slots: parsed.slots,
            weekSchedules: parsed.weekSchedules,
          );
          return parsed;
        } else {
          lastError = parsed.errorMessage ?? 'Không tìm thấy dữ liệu sinh viên trên web';
        }
      } catch (e) {
        lastError = 'Lỗi phân giải HTML thời khóa biểu: $e';
      }
    }

    // 3.5. Nếu mạng không phản hồi, thử nạp lại từ bộ nhớ đệm vĩnh viễn (LocalStorage/SharedPreferences)
    try {
      final cachedHtml = await StorageService.loadTTNHtml(cleanMsv);
      if (cachedHtml != null && cachedHtml.isNotEmpty) {
        final parsed = parsePortalHtml(cleanMsv, cachedHtml);
        if (parsed.success) {
          _cachedResults[cleanMsv] = parsed;
          TTNDatabase.registerOrUpdateStudentFromWeb(
            msv: cleanMsv,
            fullName: parsed.fullName,
            slots: parsed.slots,
            weekSchedules: parsed.weekSchedules,
          );
          return parsed;
        }
      }
    } catch (_) {}

    // 4. Nếu mất mạng hoặc web trường lỗi, tra cứu trong cơ sở dữ liệu nội bộ sẵn có
    final existingStudent = TTNDatabase.getStudent(cleanMsv);
    if (existingStudent != null) {
      final name = existingStudent['fullName'] as String? ?? 'Sinh viên $cleanMsv';
      final slots = (existingStudent['slots'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
      final Map<int, SchoolWeekSchedule> fallbackSchedules = {};
      for (int w = 1; w <= 20; w++) {
        fallbackSchedules[w] = TTNDatabase.getStudentSchoolWeekSchedule(cleanMsv, w);
      }
      final result = TTNPortalFetchResult(
        success: true,
        msv: cleanMsv,
        fullName: name,
        slots: slots,
        totalLessons: slots.length,
        weekSchedules: fallbackSchedules,
      );
      _cachedResults[cleanMsv] = result;
      return result;
    }

    return TTNPortalFetchResult.failed(
      cleanMsv,
      lastError ?? 'Không tìm thấy sinh viên có mã "$cleanMsv" trên web ttn.edu.vn',
    );
  }

  /// Phân giải HTML trả về từ `https://www.ttn.edu.vn/libraries/tnu/tkbieusinhvien.php`
  /// Áp dụng thuật toán bóc tách chuẩn 100% khớp studentSyncService.js
  static TTNPortalFetchResult parsePortalHtml(String msv, String html) {
    if (html.trim().isEmpty) {
      return TTNPortalFetchResult.failed(msv, 'Dữ liệu web trả về rỗng');
    }

    // 1. Trích xuất họ tên sinh viên
    final nameRegex = RegExp(r'Họ\s*tên:\s*<b>(.*?)</b>', caseSensitive: false);
    final nameMatch = nameRegex.firstMatch(html);
    String rawName = nameMatch?.group(1)?.trim() ?? '';
    String fullName = rawName.replaceAll(RegExp(r'\(trạng thái.*?\)', caseSensitive: false), '').trim();

    if (fullName.isEmpty && !html.contains('<table>')) {
      return TTNPortalFetchResult.failed(msv, 'Mã sinh viên $msv không tồn tại trên web trường');
    }

    if (fullName.isEmpty) {
      fullName = 'Sinh viên $msv';
    }

    // 2. Tách từng khối tuần dựa trên pattern "Từ ngày DD/MM/YYYY đến ngày DD/MM/YYYY"
    final weekSplitRegex = RegExp(
      r'(?:<p[^>]*>)?\s*(Từ\s*ngày\s*(\d{1,2}/\d{1,2}/\d{4})\s*đến\s*ngày\s*(\d{1,2}/\d{1,2}/\d{4}))\s*(?:</p>)?',
      caseSensitive: false,
    );

    final weekMatches = weekSplitRegex.allMatches(html).toList();
    final Map<int, SchoolWeekSchedule> weekSchedules = {};
    final List<Map<String, dynamic>> rawCollectedSlots = [];

    final colors = [
      const Color(0xFFF3E8FF), // Tím
      const Color(0xFFFFEDD5), // Cam
      const Color(0xFFE0F2FE), // Xanh lam
      const Color(0xFFE0F7FA), // Cyan
      const Color(0xFFFFE4E6), // Hồng
      const Color(0xFFDCFCE7), // Xanh lá
      const Color(0xFFEDE9FE), // Indigo
      const Color(0xFFFEF3C7), // Vàng hổ phách
    ];

    for (int wIdx = 0; wIdx < weekMatches.length; wIdx++) {
      final wm = weekMatches[wIdx];
      final startStr = wm.group(2)!;
      final endStr = wm.group(3)!;

      final startDate = _parseDate(startStr);
      final endDate = _parseDate(endStr);
      final weekNumber = AcademicDateEngine.defaultInstance.getCurrentWeek(startDate);

      // Cắt đoạn HTML tương ứng với bảng của tuần này
      final blockStart = wm.end;
      final blockEnd = (wIdx + 1 < weekMatches.length) ? weekMatches[wIdx + 1].start : html.length;
      final blockHtml = html.substring(blockStart, blockEnd);

      final tableMatch = RegExp(r'<table[^>]*>([\s\S]*?)</table>', caseSensitive: false).firstMatch(blockHtml);
      final tableContent = tableMatch != null ? tableMatch.group(1)! : '';

      final Map<String, Map<int, List<ScheduleLessonItem>>> grid = {
        'Sáng': {for (int d = 2; d <= 8; d++) d: []},
        'Chiều': {for (int d = 2; d <= 8; d++) d: []},
        'Tối': {for (int d = 2; d <= 8; d++) d: []},
      };

      if (tableContent.isNotEmpty) {
        // Lấy headers từ dòng đầu tiên (Thứ 2 09/11, Thứ 3 10/11, ..., CN 15/11)
        final thMatches = RegExp(r'<th[^>]*>([\s\S]*?)</th>', caseSensitive: false).allMatches(tableContent).toList();
        final List<String> headers = [];
        if (thMatches.length > 1) {
          for (int h = 1; h < thMatches.length; h++) {
            final rawTh = thMatches[h]
                .group(1)!
                .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
                .replaceAll(RegExp(r'<[^>]+>'), '')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
            headers.add(rawTh);
          }
        }

        // Lấy các dòng dữ liệu <tr>
        final trMatches = RegExp(r'<tr[^>]*>([\s\S]*?)</tr>', caseSensitive: false).allMatches(tableContent).toList();
        for (int r = 1; r < trMatches.length; r++) {
          final rowHtml = trMatches[r].group(1)!;
          final tdMatches = RegExp(r'<td[^>]*>([\s\S]*?)</td>', caseSensitive: false).allMatches(rowHtml).toList();
          if (tdMatches.isEmpty) continue;

          final buoiRaw = tdMatches[0].group(1)!.replaceAll(RegExp(r'<[^>]+>'), '').trim();
          String session = 'Sáng';
          if (buoiRaw.contains('Chiều')) {
            session = 'Chiều';
          } else if (buoiRaw.contains('Tối')) {
            session = 'Tối';
          }

          for (int colIdx = 1; colIdx < tdMatches.length && colIdx <= 7; colIdx++) {
            final cellHtml = tdMatches[colIdx].group(1)!.trim();
            if (!cellHtml.contains('HP:')) continue;

            // Xác định ngày trong tuần
            final dayHeader = (colIdx - 1 < headers.length) ? headers[colIdx - 1] : 'Thứ ${colIdx + 1}';
            int dayOfWeek = colIdx + 1; // 1 -> T2 (2), ..., 7 -> CN (8)
            if (dayHeader.toUpperCase().contains('CN') || dayHeader.toLowerCase().contains('chủ nhật')) {
              dayOfWeek = 8;
            } else {
              final dm = RegExp(r'Thứ\s*(\d+)', caseSensitive: false).firstMatch(dayHeader);
              if (dm != null) dayOfWeek = int.tryParse(dm.group(1)!) ?? (colIdx + 1);
            }

            // Tách các dòng theo <br> giống studentSyncService.js
            final lines = cellHtml.split(RegExp(r'<br\s*/?>', caseSensitive: false));
            String curHp = '';
            String curTiet = '';
            String curPhong = '';
            String curGv = '';
            String? curPm;

            void pushCurrentLesson() {
              if (curHp.isEmpty) return;
              final lessonPeriod = curTiet.isNotEmpty
                  ? curTiet
                  : (session == 'Sáng' ? '1-4' : (session == 'Chiều' ? '7-10' : '11-12'));
              final color = colors[curHp.hashCode.abs() % colors.length];

              final lessonItem = ScheduleLessonItem(
                courseName: curHp,
                room: curPhong.isNotEmpty ? curPhong : 'Chưa xếp',
                lecturer: curGv.isNotEmpty ? curGv : 'Giảng viên',
                periodString: lessonPeriod,
                badgeColor: color,
                rawTitle: curHp,
                onlineMeeting: curPm,
              );

              grid[session]![dayOfWeek]!.add(lessonItem);

              rawCollectedSlots.add({
                'weekNumber': weekNumber,
                'dayIndex': dayOfWeek,
                'courseName': curHp,
                'rawTitle': curHp,
                'period': lessonPeriod,
                'room': curPhong.isNotEmpty ? curPhong : 'Chưa xếp',
                'lecturer': curGv.isNotEmpty ? curGv : 'Giảng viên',
                'session': session,
                'color': color.toARGB32(),
                'onlineMeeting': curPm,
              });

              curHp = '';
              curTiet = '';
              curPhong = '';
              curGv = '';
              curPm = null;
            }

            for (final rawLine in lines) {
              final line = rawLine.replaceAll(RegExp(r'<[^>]+>'), '').trim();
              if (line.isEmpty) continue;

              if (line.startsWith('HP:')) {
                pushCurrentLesson();
                final hpMatch = RegExp(r'HP:\s*(.*?)\s*\(([\d\s-]+)\)').firstMatch(line);
                if (hpMatch != null) {
                  curHp = hpMatch.group(1)!.trim();
                  curTiet = hpMatch.group(2)!.trim();
                } else {
                  curHp = line.replaceFirst(RegExp(r'^HP:\s*'), '').trim();
                }
              } else if (line.startsWith('GV:')) {
                curGv = line.replaceFirst(RegExp(r'^GV:\s*'), '').trim();
              } else if (line.startsWith('Phòng:')) {
                curPhong = line.replaceFirst(RegExp(r'^Phòng:\s*'), '').trim();
              } else if (line.startsWith('PM:')) {
                curPm = line.replaceFirst(RegExp(r'^PM:\s*'), '').trim();
              }
            }
            pushCurrentLesson();
          }
        }
      }

      final weekSchedule = SchoolWeekSchedule(
        weekNumber: weekNumber,
        startDate: startDate,
        endDate: endDate,
        grid: grid,
      );
      weekSchedules[weekNumber] = weekSchedule;
    }

    // 3. Gom nhóm các slot theo môn học để tạo danh sách activeWeeks chuẩn
    final Map<String, Map<String, dynamic>> consolidatedSlots = {};
    for (final raw in rawCollectedSlots) {
      final key = '${raw['courseName']}_${raw['dayIndex']}_${raw['period']}_${raw['room']}';
      final weekNum = raw['weekNumber'] as int;
      if (!consolidatedSlots.containsKey(key)) {
        consolidatedSlots[key] = {
          'dayIndex': raw['dayIndex'],
          'courseName': raw['courseName'],
          'rawTitle': raw['rawTitle'],
          'period': raw['period'],
          'room': raw['room'],
          'lecturer': raw['lecturer'],
          'session': raw['session'],
          'color': raw['color'],
          'activeWeeks': <int>[weekNum],
        };
      } else {
        final existingWeeks = consolidatedSlots[key]!['activeWeeks'] as List<int>;
        if (!existingWeeks.contains(weekNum)) {
          existingWeeks.add(weekNum);
          existingWeeks.sort();
        }
      }
    }

    final slotsList = consolidatedSlots.values.toList();

    return TTNPortalFetchResult(
      success: true,
      msv: msv,
      fullName: fullName,
      totalLessons: rawCollectedSlots.length,
      slots: slotsList,
      weekSchedules: weekSchedules,
    );
  }

  static DateTime _parseDate(String ddMMyyyy) {
    try {
      final parts = ddMMyyyy.split('/');
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      return DateTime(year, month, day);
    } catch (_) {
      return DateTime.now();
    }
  }
}
