// ignore_for_file: avoid_print
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniplan_ai/services/ttn_portal_service.dart';

void main() {
  test('Test parsing live TTN HTML', () {
    final file = File(r'C:\Users\PC\.gemini\antigravity\brain\896937ad-2ec1-4b82-a220-73684cf36574\scratch\live_ttn_23103035.html');
    expect(file.existsSync(), true);
    final html = file.readAsStringSync();
    
    final result = TTNPortalService.parsePortalHtml('23103035', html);
    print('Parse success: ${result.success}');
    print('Student name: ${result.fullName}');
    print('Total lessons parsed: ${result.totalLessons}');
    print('Total weeks parsed: ${result.weekSchedules.length}');
    for (final entry in result.weekSchedules.entries) {
      print('  Week ${entry.key}: ${entry.value.weekTitle} (Lessons: ${entry.value.totalLessonsCount}, isEmpty: ${entry.value.isEmptyWeek})');
    }
  });
}
