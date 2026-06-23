import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.apiUrl}$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      throw Exception(data['error'] ?? 'Request failed');
    }
    return data;
  }

  Future<dynamic> _get(String path, [Map<String, String>? params]) async {
    final uri = Uri.parse('${ApiConfig.apiUrl}$path').replace(queryParameters: params);
    final response = await http.get(uri);
    if (response.statusCode >= 400) {
      final data = jsonDecode(response.body);
      throw Exception(data is Map ? data['error'] ?? 'Request failed' : 'Request failed');
    }
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> login(String username, String password) =>
      _post('/login/', {'username': username, 'password': password});

  Future<Map<String, dynamic>> signup({
    required String username,
    required String password,
    required String role,
  }) =>
      _post('/signup/', {
        'username': username,
        'password1': password,
        'password2': password,
        'role': role,
      });

  Future<Map<String, dynamic>> predictDropout(Map<String, dynamic> data) =>
      _post('/predict/dropout/', data);

  Future<Map<String, dynamic>> predictExam(Map<String, dynamic> data) =>
      _post('/predict/exam/', data);

  Future<Map<String, dynamic>> predictShort(double studyHours) =>
      _post('/predict/short/', {'study_hours': studyHours});

  Future<Map<String, dynamic>> getAttendancePredictions() =>
      _get('/attendance/predictions/') as Future<Map<String, dynamic>>;

  Future<Map<String, dynamic>> getCourseAttendance() =>
      _get('/attendance/courses/') as Future<Map<String, dynamic>>;

  Future<Map<String, dynamic>> getStudentAttendance(String studentId, {int days = 7}) =>
      _get('/attendance/student/', {'student_id': studentId, 'days': days.toString()})
          as Future<Map<String, dynamic>>;

  Future<Map<String, dynamic>> getStudentCharts(String studentId) =>
      _get('/charts/student/', {'student_id': studentId}) as Future<Map<String, dynamic>>;

  Future<Map<String, dynamic>> getDemographics() =>
      _get('/demographics/') as Future<Map<String, dynamic>>;

  Future<List<dynamic>> getFeedbacks() async {
    final data = await _get('/feedback/') as Map<String, dynamic>;
    return data['feedbacks'] as List<dynamic>;
  }

  Future<void> submitFeedback(String email, String feedback) async {
    await _post('/feedback/', {'email': email, 'feedback': feedback});
  }
}
