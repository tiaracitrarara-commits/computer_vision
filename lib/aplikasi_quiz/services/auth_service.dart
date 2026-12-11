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
}
