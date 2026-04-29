import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'database_service.dart';

class AuthService {
  final DatabaseService _db = DatabaseService();
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';

  String _hashPassword(String password) {
    final bytes = utf8.encode(password + 'padel_salt_2024');
    return sha256.convert(bytes).toString();
  }

  String _generateToken(int userId, String email) {
    final data = '$userId:$email:${DateTime.now().millisecondsSinceEpoch}';
    final bytes = utf8.encode(data);
    return sha256.convert(bytes).toString();
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    // Check if email already exists
    final existing = await _db.getUserByEmail(normalizedEmail);
    if (existing != null) {
      return AuthResult.failure('Cet email est déjà utilisé');
    }

    final passwordHash = _hashPassword(password);
    final user = User(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: passwordHash,
    );

    final id = await _db.insertUser(user);
    final token = _generateToken(id, normalizedEmail);
    await _db.updateUserToken(id, token);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_userIdKey, id);

    final createdUser = await _db.getUserById(id);
    return AuthResult.success(createdUser!.copyWith(token: token));
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final passwordHash = _hashPassword(password);

    final user = await _db.getUserByEmail(normalizedEmail);

    if (user == null) {
      return AuthResult.failure('Email ou mot de passe incorrect');
    }

    if (user.passwordHash != passwordHash) {
      return AuthResult.failure('Email ou mot de passe incorrect');
    }

    final token = _generateToken(user.id!, normalizedEmail);
    await _db.updateUserToken(user.id!, token);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_userIdKey, user.id!);

    return AuthResult.success(user.copyWith(token: token));
  }

  Future<User?> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) return null;

    final user = await _db.getUserByToken(token);
    return user;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_userIdKey);
    if (userId != null) {
      await _db.clearUserToken(userId);
    }
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
  }
}

class AuthResult {
  final bool success;
  final User? user;
  final String? errorMessage;

  AuthResult._({required this.success, this.user, this.errorMessage});

  factory AuthResult.success(User user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.failure(String message) =>
      AuthResult._(success: false, errorMessage: message);
}
