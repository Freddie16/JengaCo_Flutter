import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _loading = true;
  String? _error;

  User? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> restoreSession() async {
    _loading = true;
    notifyListeners();
    try {
      final token = await ApiService.getToken();
      if (token != null) {
        final data = await ApiService.getMe();
        _user = User.fromJson(data['user']);
      }
    } catch (_) {
      await ApiService.removeToken();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _error = null;
    try {
      final data = await ApiService.login(email, password);
      await ApiService.setToken(data['token']);
      _user = User.fromJson(data['user']);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String role = 'Homeowner',
  }) async {
    _error = null;
    try {
      final data = await ApiService.register(
          name: name, email: email, password: password, phone: phone, role: role);
      await ApiService.setToken(data['token']);
      _user = User.fromJson(data['user']);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    await ApiService.removeToken();
    _user = null;
    notifyListeners();
  }
}
