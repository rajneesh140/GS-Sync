import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/models.dart';

class ApiService {
  // UPDATED URL
  static const String baseUrl = 'https://gridsphere.in/attendance/proxy_api/';

  late Dio _dio;
  late PersistCookieJar _cookieJar;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ));
  }

  Future<void> init() async {
    Directory appDocDir = await getApplicationDocumentsDirectory();
    String appDocPath = appDocDir.path;

    // Persist cookies to storage so login stays active across app restarts
    _cookieJar = PersistCookieJar(storage: FileStorage("$appDocPath/.cookies/"));
    _dio.interceptors.add(CookieManager(_cookieJar));
  }

  // --- Auth ---

  Future<Map<String, dynamic>> login(String empId, String password) async {
    try {
      final response = await _dio.post('login.php', data: {
        'emp_id': empId,
        'password': password,
      });

      if (response.data['success'] == true) {
        return response.data;
      } else {
        throw Exception(response.data['message']);
      }
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('logout.php');
      await _cookieJar.deleteAll(); // Clear local cookies
    } catch (e) {
      print("Logout error: $e");
    }
  }

  Future<void> resetPassword(String empId, String oldPass, String newPass) async {
    final response = await _dio.post('reset_password.php', data: {
      'emp_id': empId,
      'old_password': oldPass,
      'new_password': newPass,
    });
    if (response.data['success'] != true) {
      throw Exception(response.data['message']);
    }
  }

  // --- Intern Endpoints ---

  Future<InternDetails> getInternDetails(String empId) async {
    final response = await _dio.post('get_intern_details.php', data: {'emp_id': empId});
    return InternDetails.fromJson(response.data);
  }

  Future<Map<String, dynamic>> getLoginStatus(String empId) async {
    final response = await _dio.post('get_login_status.php', data: {'emp_id': empId});
    return response.data;
  }

  Future<Map<String, dynamic>> getWeeklyHours(String empId) async {
    final response = await _dio.post('get_weekly_hours.php', data: {'emp_id': empId});
    return response.data;
  }

  // --- Admin/Subadmin Endpoints ---

  Future<List<DateAttendance>> getDateBasedAttendance(String date) async {
    final response = await _dio.post('admin_attendace_datebased.php', data: {'date': date});
    if (response.data is List) {
      List<dynamic> list = response.data;
      return list.map((e) => DateAttendance.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<AttendanceRecord>> fetchWeeklyAttendance() async {
    final response = await _dio.get('fetch_attendance.php');
    if (response.data['success'] == true) {
      List<dynamic> list = response.data['data'];
      return list.map((e) => AttendanceRecord.fromJson(e)).toList();
    }
    return [];
  }

  Future<List<AttendanceRecord>> downloadAttendance(String from, String to) async {
    // PHP expects: 00:00:00 appended
    final response = await _dio.post('download_attendance.php', data: {
      'from': '$from 00:00:00',
      'to': '$to 23:59:59'
    });

    // If error
    if (response.data is Map && response.data['error'] != null) {
      throw Exception(response.data['error']);
    }

    // If success list
    if (response.data is List) {
      return (response.data as List).map((e) => AttendanceRecord.fromJson(e)).toList();
    }

    return [];
  }
}