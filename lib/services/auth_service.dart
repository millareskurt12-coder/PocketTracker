import 'package:sqflite/sqflite.dart';

import 'package:pocket_tracker/database/database_helper.dart';
import 'package:pocket_tracker/models/user.dart';
import 'package:pocket_tracker/services/password_hasher.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final DatabaseHelper _database = DatabaseHelper.instance;
  final PasswordHasher _passwordHasher = PasswordHasher();

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (await _database.findUserByEmail(normalizedEmail) != null) {
      throw EmailAlreadyRegisteredException();
    }

    final passwordHash = await _passwordHasher.hash(password);
    try {
      await _database.insertUser(
        fullName: fullName.trim(),
        email: normalizedEmail,
        passwordHash: passwordHash,
      );
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw EmailAlreadyRegisteredException();
      }
      rethrow;
    }
  }

  Future<AppUser?> login({
    required String email,
    required String password,
  }) async {
    final row = await _database.findUserByEmail(email.trim().toLowerCase());
    if (row == null) return null;

    final passwordHash = row['passwordHash'] as String;
    if (!await _passwordHasher.verify(password, passwordHash)) return null;

    final user = AppUser.fromMap(row);
    await _database.saveSession(user.id);
    return user;
  }

  Future<AppUser?> getCurrentUser() async {
    final userId = await _database.getSessionUserId();
    if (userId == null) return null;

    final row = await _database.findUserById(userId);
    if (row == null) {
      await _database.clearSession();
      return null;
    }
    return AppUser.fromMap(row);
  }

  Future<void> logout() => _database.clearSession();
}

class EmailAlreadyRegisteredException implements Exception {}
