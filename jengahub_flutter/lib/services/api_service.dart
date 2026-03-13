import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static const _tokenKey = 'jenga_token';

  // ── Token helpers ────────────────────────────────────────────────────────────
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ── Base request ─────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = await getToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final uri = Uri.parse('${AppConstants.baseUrl}$path');
    http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await http.post(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'PATCH':
        response = await http.patch(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;
      default:
        throw ApiException('Unknown method: $method');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      throw ApiException(data['message'] ?? 'Request failed',
          statusCode: response.statusCode);
    }
    return data;
  }

  // ── Auth ─────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(String email, String password) =>
      _request('POST', '/auth/login', body: {'email': email, 'password': password});

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String role = 'Homeowner',
  }) =>
      _request('POST', '/auth/register',
          body: {'name': name, 'email': email, 'password': password, 'phone': phone, 'role': role});

  static Future<Map<String, dynamic>> getMe() => _request('GET', '/auth/me');

  // ── Projects ──────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getProjects() => _request('GET', '/projects');

  static Future<Map<String, dynamic>> getProject(String id) =>
      _request('GET', '/projects/$id');

  static Future<Map<String, dynamic>> createProject({
    required String name,
    required String location,
    required double budget,
  }) =>
      _request('POST', '/projects',
          body: {'name': name, 'location': location, 'budget': budget});

  static Future<Map<String, dynamic>> updateProject(
          String id, Map<String, dynamic> data) =>
      _request('PATCH', '/projects/$id', body: data);

  static Future<Map<String, dynamic>> deleteProject(String id) =>
      _request('DELETE', '/projects/$id');

  // ── Materials ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getMaterials(String projectId) =>
      _request('GET', '/projects/$projectId/materials');

  static Future<Map<String, dynamic>> createMaterial(
          String projectId, Map<String, dynamic> data) =>
      _request('POST', '/projects/$projectId/materials', body: data);

  static Future<Map<String, dynamic>> updateMaterial(
          String projectId, String materialId, Map<String, dynamic> data) =>
      _request('PATCH', '/projects/$projectId/materials/$materialId', body: data);

  static Future<Map<String, dynamic>> deleteMaterial(
          String projectId, String materialId) =>
      _request('DELETE', '/projects/$projectId/materials/$materialId');

  // ── Milestones ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getMilestones(String projectId) =>
      _request('GET', '/projects/$projectId/milestones');

  static Future<Map<String, dynamic>> createMilestone(
          String projectId, Map<String, dynamic> data) =>
      _request('POST', '/projects/$projectId/milestones', body: data);

  static Future<Map<String, dynamic>> updateMilestone(
          String projectId, String milestoneId, Map<String, dynamic> data) =>
      _request('PATCH', '/projects/$projectId/milestones/$milestoneId', body: data);

  static Future<Map<String, dynamic>> deleteMilestone(
          String projectId, String milestoneId) =>
      _request('DELETE', '/projects/$projectId/milestones/$milestoneId');

  // ── Fundis ────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getFundis({String? search, String? category}) {
    final params = <String, String>{};
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (category != null && category.isNotEmpty) params['category'] = category;
    final qs = params.isNotEmpty
        ? '?' + params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')
        : '';
    return _request('GET', '/fundis$qs');
  }

  static Future<Map<String, dynamic>> createFundi(Map<String, dynamic> data) =>
      _request('POST', '/fundis', body: data);

  // ── Permits ───────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getPermits(String projectId) =>
      _request('GET', '/projects/$projectId/permits');

  static Future<Map<String, dynamic>> updatePermit(
          String projectId, String permitId, Map<String, dynamic> data) =>
      _request('PATCH', '/projects/$projectId/permits/$permitId', body: data);

  // ── Activity ──────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getActivity(String projectId,
          {int limit = 10}) =>
      _request('GET', '/projects/$projectId/activity?limit=$limit');
}
