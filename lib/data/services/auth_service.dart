import '../models/app_user.dart';
import 'api_client.dart';

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Future<AppUser?> restoreSession() async {
    if (!_api.hasToken) return null;

    try {
      final json = await _api.get('/api/auth/me');
      if (json is! Map<String, dynamic>) {
        await _api.setToken(null);
        return null;
      }
      return AppUser.fromJson(json);
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await _api.setToken(null);
        return null;
      }
      throw AuthException(error.message);
    }
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final json = await _guard(
      () => _api.post(
        '/api/auth/login',
        body: {'email': email, 'password': password},
      ),
    );
    return _readAuthResponse(json);
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final json = await _guard(
      () => _api.post(
        '/api/auth/register',
        body: {'name': name, 'email': email, 'password': password},
      ),
    );
    return _readAuthResponse(json);
  }

  Future<AppUser> updateProfile({
    required String name,
    required String bio,
  }) async {
    final json = await _guard(
      () => _api.patch('/api/auth/me', body: {'name': name, 'bio': bio}),
    );
    if (json is! Map<String, dynamic>) {
      throw AuthException('Something went wrong loading your account.');
    }
    return AppUser.fromJson(json);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _guard(
      () => _api.post(
        '/api/auth/change-password',
        body: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      ),
    );
  }

  Future<void> signOut() async {
    await _api.setToken(null);
  }

  Future<dynamic> _guard(Future<dynamic> Function() action) async {
    try {
      return await action();
    } on ApiException catch (error) {
      throw AuthException(error.message);
    }
  }

  Future<AppUser> _readAuthResponse(dynamic json) async {
    if (json is! Map<String, dynamic>) {
      throw AuthException('Something went wrong loading your account.');
    }
    final token = json['token'];
    final user = json['user'];
    if (token is! String || user is! Map<String, dynamic>) {
      throw AuthException('Something went wrong loading your account.');
    }
    await _api.setToken(token);
    return AppUser.fromJson(user);
  }
}
