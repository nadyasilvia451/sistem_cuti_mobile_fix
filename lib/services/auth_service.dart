import 'package:sistem_cuti_mobile/models/user.dart';
import 'package:sistem_cuti_mobile/services/api_service.dart';
import 'package:sistem_cuti_mobile/services/storage_service.dart';

class AuthService {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    }, requiresAuth: false);

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);

    await _storage.saveToken(token);
    await _storage.saveUser(user);

    return data;
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    final response = await _api.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    }, requiresAuth: false);

    final data = response['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = User.fromJson(data['user'] as Map<String, dynamic>);

    await _storage.saveToken(token);
    await _storage.saveUser(user);

    return data;
  }

  Future<void> logout() async {
    try {
      await _api.post('/auth/logout', {});
    } catch (_) {
      // Continue clearing local storage even if API call fails
    }
    await _storage.clearAll();
  }

  Future<User> getProfile() async {
    final response = await _api.get('/auth/profile');
    final user = User.fromJson(response['data'] as Map<String, dynamic>);
    await _storage.saveUser(user);
    return user;
  }

  Future<bool> isLoggedIn() async {
    return await _storage.hasToken();
  }

  Future<User?> getStoredUser() async {
    return await _storage.getUser();
  }
}
