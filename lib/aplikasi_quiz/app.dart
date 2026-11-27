import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'models/app_user.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/user/user_shell.dart';
import 'services/auth_service.dart';

class QuizPboApp extends StatefulWidget {
  const QuizPboApp({super.key});

  @override
  State<QuizPboApp> createState() => _QuizPboAppState();
}

class _QuizPboAppState extends State<QuizPboApp> {
  final AuthService _authService = AuthService();
  AppUser? _currentUser;
  UserRole? _loginTargetRole;
  Object? _startupError;
  bool _loadingSession = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final AppUser? user = await _authService.restoreSession(
        startAsTestUser: kDebugMode,
      );
      if (!mounted) return;
      setState(() {
        _currentUser = user;
        _loadingSession = false;
        _startupError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadingSession = false;
        _startupError = error;
      });
    }
  }

  void _onAuthenticated(AppUser user) {
    setState(() {
      _currentUser = user;
      _loginTargetRole = null;
    });
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _loginTargetRole = null;
    });
  }

  Future<void> _switchRole(UserRole role) async {
    if (kDebugMode) {
      final AppUser user = await _authService.switchRoleForTesting(role);
      if (!mounted) return;
      setState(() {
        _currentUser = user;
        _loginTargetRole = null;
      });
      return;
    }

    setState(() {
      _currentUser = null;
      _loginTargetRole = role;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildHome(),
      ),
    );
  }

  Widget _buildHome() {
    if (_loadingSession) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_startupError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('Sesi tidak dapat dimuat: $_startupError'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    setState(() => _loadingSession = true);
                    _restoreSession();
                  },
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final AppUser? user = _currentUser;
    if (user == null) {
      return LoginScreen(
        key: const ValueKey<String>('login'),
        authService: _authService,
        onAuthenticated: _onAuthenticated,
        targetRole: _loginTargetRole,
      );
    }

    if (user is AdminUser) {
      return AdminShell(
        key: const ValueKey<String>('admin'),
        user: user,
        onLogout: _logout,
        onSwitchRole: _switchRole,
      );
    }

    return UserShell(
      key: const ValueKey<String>('user'),
      user: user as RegularUser,
      onLogout: _logout,
      onSwitchRole: _switchRole,
    );
  }
}
