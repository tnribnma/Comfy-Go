import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService(this._prefs);

  final SharedPreferences _prefs;

  static const String _usersKey = 'comfygo.auth.users';
  static const String _sessionKey = 'comfygo.auth.session';
  static const String _hashSalt = 'comfygo.local.v1';

  Map<String, dynamic> _readUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      return {};
    }
    return {};
  }

  Future<void> _writeUsers(Map<String, dynamic> users) async {
    await _prefs.setString(_usersKey, jsonEncode(users));
  }

  String _hash(String email, String password) {
    final digest = sha256.convert(
      utf8.encode('$_hashSalt|${email.trim().toLowerCase()}|$password'),
    );
    return digest.toString();
  }

  Future<AppUser?> restoreSession() async {
    final email = _prefs.getString(_sessionKey);
    if (email == null) return null;

    final record = _readUsers()[email];
    if (record is! Map<String, dynamic>) return null;

    final user = record['user'];
    if (user is! Map<String, dynamic>) return null;
    return AppUser.fromJson(user);
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers();
    final record = users[normalized];

    if (record is! Map<String, dynamic>) {
      throw AuthException(
        'We couldn\'t find an account for that email. Try creating one instead.',
      );
    }

    if (record['passwordHash'] != _hash(normalized, password)) {
      throw AuthException('That password doesn\'t match. Please try again.');
    }

    await _prefs.setString(_sessionKey, normalized);

    final user = record['user'];
    if (user is! Map<String, dynamic>) {
      throw AuthException('Something went wrong loading your account.');
    }
    return AppUser.fromJson(user);
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers();

    if (users.containsKey(normalized)) {
      throw AuthException(
        'An account with this email already exists. Try signing in.',
      );
    }

    final user = AppUser(
      name: name.trim(),
      email: normalized,
      createdAt: DateTime.now(),
    );

    users[normalized] = {
      'user': user.toJson(),
      'passwordHash': _hash(normalized, password),
    };

    await _writeUsers(users);
    await _prefs.setString(_sessionKey, normalized);
    return user;
  }

  Future<AppUser> updateProfile({
    required String email,
    required String name,
    required String bio,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers();
    final record = users[normalized];

    if (record is! Map<String, dynamic>) {
      throw AuthException(
        'We couldn\'t find your account. Please sign in again.',
      );
    }

    final existing = record['user'];
    final user = existing is Map<String, dynamic>
        ? AppUser.fromJson(existing)
        : AppUser(name: name, email: normalized, createdAt: DateTime.now());

    final updated = user.copyWith(name: name.trim(), bio: bio.trim());
    users[normalized] = {...record, 'user': updated.toJson()};
    await _writeUsers(users);
    return updated;
  }

  Future<void> changePassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers();
    final record = users[normalized];

    if (record is! Map<String, dynamic>) {
      throw AuthException(
        'We couldn\'t find your account. Please sign in again.',
      );
    }

    if (record['passwordHash'] != _hash(normalized, currentPassword)) {
      throw AuthException('Your current password is incorrect.');
    }

    users[normalized] = {
      ...record,
      'passwordHash': _hash(normalized, newPassword),
    };
    await _writeUsers(users);
  }

  Future<void> signOut() async {
    await _prefs.remove(_sessionKey);
  }
}
