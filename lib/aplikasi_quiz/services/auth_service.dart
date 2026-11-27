import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../core/password_hasher.dart';
import '../core/result.dart';
import '../models/app_user.dart';
import 'database_service.dart';

class AuthService {
  AuthService({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<AppUser?> restoreSession({bool startAsTestUser = false}) async {
    if (startAsTestUser) {
      if (!kDebugMode) {
        throw StateError('Akun tes hanya tersedia dalam mode debug.');
      }
      final RegularUser user = await _databaseService.getOrCreateTestUser();
      final int? userId = user.id;
      if (userId == null) {
        throw StateError('Akun tes tidak memiliki ID yang valid.');
      }
      await _databaseService.saveSessionUser(userId);
      _currentUser = user;
      return user;
    }

    _currentUser = await _databaseService.getSessionUser();
    return _currentUser;
  }

  Future<AppUser> switchRoleForTesting(UserRole role) async {
    if (!kDebugMode) {
      throw StateError(
        'Pergantian role tanpa login hanya tersedia dalam mode debug.',
      );
    }

    final AppUser? user = role == UserRole.admin
        ? await _databaseService.findUserByUsername('admin')
        : await _databaseService.getOrCreateTestUser();
    if (user == null || user.role != role) {
      throw StateError('Akun tes untuk role yang dipilih tidak tersedia.');
    }
    final int? userId = user.id;
    if (userId == null) {
      throw StateError('Akun tes tidak memiliki ID yang valid.');
    }

    await _databaseService.saveSessionUser(userId);
    _currentUser = user;
    return user;
  }

  Future<Result<AppUser>> login({
    required String username,
    required String password,
    UserRole? requiredRole,
  }) async {
    final AppUser? user = await _databaseService.findUserByUsername(username);
    if (user == null || !PasswordHasher.verify(password, user.passwordHash)) {
      return const Result<AppUser>.failure(
        'Username atau password tidak sesuai.',
      );
    }
    if (requiredRole != null && user.role != requiredRole) {
      return Result<AppUser>.failure(
        'Silakan masuk dengan akun ${requiredRole == UserRole.admin ? 'Administrator' : 'Pengguna'}.',
      );
    }
    final int? userId = user.id;
    if (userId == null) {
      return const Result<AppUser>.failure('Data akun tidak valid.');
    }
    await _databaseService.saveSessionUser(userId);
    _currentUser = user;
    return Result<AppUser>.success(user);
  }

  Future<Result<AppUser>> register({
    required String name,
    required String username,
    required String password,
  }) async {
    try {
      if (name.trim().length < 3) {
        return const Result<AppUser>.failure('Nama minimal 3 karakter.');
      }
      if (username.trim().length < 4) {
        return const Result<AppUser>.failure('Username minimal 4 karakter.');
      }
      if (password.length < 6) {
        return const Result<AppUser>.failure('Password minimal 6 karakter.');
      }

      final RegularUser user = RegularUser(
        name: name,
        username: username,
        passwordHash: PasswordHasher.hash(password),
      );
      final int id = await _databaseService.insertUser(user);
      user.id = id;
      await _databaseService.saveSessionUser(id);
      _currentUser = user;
      return Result<AppUser>.success(user);
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        return const Result<AppUser>.failure('Username sudah digunakan.');
      }
      return const Result<AppUser>.failure(
        'Registrasi gagal. Silakan coba lagi.',
      );
    } on ArgumentError catch (error) {
      return Result<AppUser>.failure(error.message.toString());
    }
  }

  Future<void> logout() async {
    await _databaseService.clearSession();
    _currentUser = null;
  }
}
