import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plan.dart';
import '../models/student_profile.dart';

class StorageService {
  static const String _keyPlans = 'uniplan_saved_plans';
  static const String _keyActivePlanId = 'uniplan_active_plan_id';
  static const String _keyProfile = 'uniplan_student_profile';
  static const String _keyCustomExams = 'uniplan_custom_exams';

  // Bộ nhớ đệm fallback trong trường hợp SharedPreferences không khả dụng
  static final Map<String, String> _memoryStore = {};

  static Future<void> saveCustomExamsJson(String jsonString) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyCustomExams, jsonString);
      _memoryStore[_keyCustomExams] = jsonString;
    } catch (_) {
      _memoryStore[_keyCustomExams] = jsonString;
    }
  }

  static Future<String?> loadCustomExamsJson() async {
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(_keyCustomExams);
      } catch (_) {
        str = _memoryStore[_keyCustomExams];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[_keyCustomExams];
      }
      return str;
    } catch (_) {
      return _memoryStore[_keyCustomExams];
    }
  }

  static Future<void> savePlans(List<RegistrationPlan> plans) async {
    try {
      final jsonList = plans.map((p) => p.toJson()).toList();
      final str = jsonEncode(jsonList);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPlans, str);
      _memoryStore[_keyPlans] = str;
    } catch (_) {
      final jsonList = plans.map((p) => p.toJson()).toList();
      _memoryStore[_keyPlans] = jsonEncode(jsonList);
    }
  }

  static Future<List<RegistrationPlan>?> loadPlans() async {
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(_keyPlans);
      } catch (_) {
        str = _memoryStore[_keyPlans];
      }

      if (str == null || str.isEmpty) {
        str = _memoryStore[_keyPlans];
      }

      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((e) => RegistrationPlan.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveActivePlanId(String planId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyActivePlanId, planId);
    } catch (_) {}
    _memoryStore[_keyActivePlanId] = planId;
  }

  static Future<String?> loadActivePlanId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString(_keyActivePlanId);
      if (id != null) return id;
    } catch (_) {}
    return _memoryStore[_keyActivePlanId];
  }

  static Future<void> saveProfile(StudentProfile profile) async {
    try {
      final str = jsonEncode(profile.toJson());
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyProfile, str);
      _memoryStore[_keyProfile] = str;
    } catch (_) {
      _memoryStore[_keyProfile] = jsonEncode(profile.toJson());
    }
  }

  static Future<StudentProfile?> loadProfile() async {
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(_keyProfile);
      } catch (_) {
        str = _memoryStore[_keyProfile];
      }

      if (str == null || str.isEmpty) {
        str = _memoryStore[_keyProfile];
      }

      if (str != null && str.isNotEmpty) {
        final map = jsonDecode(str) as Map<String, dynamic>;
        return StudentProfile.fromJson(map);
      }
    } catch (_) {}
    return null;
  }

  static const String _prefixTTNHtml = 'ttn_timetable_html_';
  static const String _prefixTTNGradesHtml = 'ttn_grades_html_';

  static Future<void> saveTTNHtml(String msv, String html) async {
    final key = '$_prefixTTNHtml${msv.trim()}';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, html);
      _memoryStore[key] = html;
    } catch (_) {
      _memoryStore[key] = html;
    }
  }

  static Future<String?> loadTTNHtml(String msv) async {
    final key = '$_prefixTTNHtml${msv.trim()}';
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(key);
      } catch (_) {
        str = _memoryStore[key];
      }
      return str ?? _memoryStore[key];
    } catch (_) {
      return _memoryStore[key];
    }
  }

  static Future<void> saveTTNGradesHtml(String msv, String html) async {
    final key = '$_prefixTTNGradesHtml${msv.trim()}';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, html);
      _memoryStore[key] = html;
    } catch (_) {
      _memoryStore[key] = html;
    }
  }

  static Future<String?> loadTTNGradesHtml(String msv) async {
    final key = '$_prefixTTNGradesHtml${msv.trim()}';
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(key);
      } catch (_) {
        str = _memoryStore[key];
      }
      return str ?? _memoryStore[key];
    } catch (_) {
      return _memoryStore[key];
    }
  }

  static const String _keyRegisteredCourses = 'uniplan_registered_courses';
  static const String _keyAvailableCourses = 'uniplan_available_courses';

  static Future<void> saveAvailableCoursesForStudent(String msv, List<Map<String, dynamic>> courses) async {
    final key = '${_keyAvailableCourses}_${msv.trim()}';
    try {
      final str = jsonEncode(courses);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, str);
      _memoryStore[key] = str;
    } catch (_) {
      _memoryStore[key] = jsonEncode(courses);
    }
  }

  static Future<List<Map<String, dynamic>>?> loadAvailableCoursesForStudent(String msv) async {
    final key = '${_keyAvailableCourses}_${msv.trim()}';
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(key);
      } catch (_) {
        str = _memoryStore[key];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[key];
      }
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveRegisteredCoursesForStudent(String msv, List<Map<String, dynamic>> courses) async {
    final key = '${_keyRegisteredCourses}_${msv.trim()}';
    try {
      final str = jsonEncode(courses);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, str);
      _memoryStore[key] = str;
    } catch (_) {
      _memoryStore[key] = jsonEncode(courses);
    }
  }

  static Future<List<Map<String, dynamic>>?> loadRegisteredCoursesForStudent(String msv) async {
    final key = '${_keyRegisteredCourses}_${msv.trim()}';
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(key);
      } catch (_) {
        str = _memoryStore[key];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[key];
      }
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveAvailableCourses(List<Map<String, dynamic>> courses) async {
    try {
      final str = jsonEncode(courses);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAvailableCourses, str);
      _memoryStore[_keyAvailableCourses] = str;
    } catch (_) {
      _memoryStore[_keyAvailableCourses] = jsonEncode(courses);
    }
  }

  static Future<List<Map<String, dynamic>>?> loadAvailableCourses() async {
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(_keyAvailableCourses);
      } catch (_) {
        str = _memoryStore[_keyAvailableCourses];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[_keyAvailableCourses];
      }
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveRegisteredCourses(List<Map<String, dynamic>> courses) async {
    try {
      final str = jsonEncode(courses);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyRegisteredCourses, str);
      _memoryStore[_keyRegisteredCourses] = str;
    } catch (_) {
      _memoryStore[_keyRegisteredCourses] = jsonEncode(courses);
    }
  }

  static Future<List<Map<String, dynamic>>?> loadRegisteredCourses() async {
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(_keyRegisteredCourses);
      } catch (_) {
        str = _memoryStore[_keyRegisteredCourses];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[_keyRegisteredCourses];
      }
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return null;
  }

  // ===========================================================================
  // LƯU TRỮ VĨNH VIỄN CÁC SỰ KIỆN TỰ THÊM, SỬA ĐỔI & XÓA THỜI KHÓA BIỂU (CRUD)
  // ===========================================================================
  static const String _keyCustomEvents = 'uniplan_custom_events';
  static const String _keyDeletedSlots = 'uniplan_deleted_slots';
  static const String _keyModifiedSlots = 'uniplan_modified_slots';

  static Future<void> saveCustomTimetableEvents(String msv, List<Map<String, dynamic>> events) async {
    final key = '${_keyCustomEvents}_${msv.trim()}';
    try {
      final str = jsonEncode(events);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, str);
      _memoryStore[key] = str;
    } catch (_) {
      _memoryStore[key] = jsonEncode(events);
    }
  }

  static Future<List<Map<String, dynamic>>?> loadCustomTimetableEvents(String msv) async {
    final key = '${_keyCustomEvents}_${msv.trim()}';
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(key);
      } catch (_) {
        str = _memoryStore[key];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[key];
      }
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveDeletedSlotKeys(String msv, Set<String> keys) async {
    final key = '${_keyDeletedSlots}_${msv.trim()}';
    try {
      final str = jsonEncode(keys.toList());
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, str);
      _memoryStore[key] = str;
    } catch (_) {
      _memoryStore[key] = jsonEncode(keys.toList());
    }
  }

  static Future<Set<String>?> loadDeletedSlotKeys(String msv) async {
    final key = '${_keyDeletedSlots}_${msv.trim()}';
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(key);
      } catch (_) {
        str = _memoryStore[key];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[key];
      }
      if (str != null && str.isNotEmpty) {
        final List<dynamic> list = jsonDecode(str);
        return list.map((e) => e.toString()).toSet();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveModifiedSlots(String msv, Map<String, Map<String, dynamic>> slots) async {
    final key = '${_keyModifiedSlots}_${msv.trim()}';
    try {
      final str = jsonEncode(slots);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, str);
      _memoryStore[key] = str;
    } catch (_) {
      _memoryStore[key] = jsonEncode(slots);
    }
  }

  static Future<Map<String, Map<String, dynamic>>?> loadModifiedSlots(String msv) async {
    final key = '${_keyModifiedSlots}_${msv.trim()}';
    try {
      String? str;
      try {
        final prefs = await SharedPreferences.getInstance();
        str = prefs.getString(key);
      } catch (_) {
        str = _memoryStore[key];
      }
      if (str == null || str.isEmpty) {
        str = _memoryStore[key];
      }
      if (str != null && str.isNotEmpty) {
        final Map<String, dynamic> map = jsonDecode(str);
        final result = <String, Map<String, dynamic>>{};
        for (final entry in map.entries) {
          if (entry.value is Map) {
            result[entry.key] = Map<String, dynamic>.from(entry.value as Map);
          }
        }
        return result;
      }
    } catch (_) {}
    return null;
  }
}

