import 'package:flutter/material.dart';

import 'core/app_constants.dart';
import 'core/app_theme.dart';
import 'models/app_user.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/user/user_shell.dart';
import 'services/auth_service.dart';
import 'widgets/quiz_exit.dart';

class QuizPboApp extends StatefulWidget {
  const QuizPboApp({super.key, this.onExit});

  /// Dipanggil saat tombol back ditekan di halaman utama Quiz
  /// (kembali ke Menu Aplikasi).
  final VoidCallback? onExit;

  @override
  State<QuizPboApp> createState() => _QuizPboAppState();
}

class _QuizPboAppState extends State<QuizPboApp> {
  final AuthService _authService = AuthService();
  AppUser? _currentUser;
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
        startAsTestUser: true,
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

  Future<void> _switchRole(UserRole role) async {
    final AppUser user = await _authService.switchRoleForTesting(role);
    if (!mounted) return;
    setState(() => _currentUser = user);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (BuildContext context, Widget? child) {
        final VoidCallback? onExit = widget.onExit;
        if (onExit == null) return child ?? const SizedBox.shrink();
        return QuizExitScope(
          onExit: onExit,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: PopScope(
        // Back sistem di halaman utama Quiz kembali ke Menu Aplikasi.
        canPop: widget.onExit == null,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (!didPop) widget.onExit?.call();
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildHome(),
        ),
      ),
    );
  }

  Widget _buildHome() {
    if (_loadingSession) {
      return const Scaffold(
        key: ValueKey<String>('loading'),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final AppUser? user = _currentUser;
    if (_startupError != null || user == null) {
      return Scaffold(
        key: const ValueKey<String>('error'),
        appBar: AppBar(leading: const QuizBackButton()),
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

    if (user is AdminUser) {
      return AdminShell(
        key: const ValueKey<String>('admin'),
        user: user,
        onSwitchRole: _switchRole,
      );
    }

    return UserShell(
      key: const ValueKey<String>('user'),
      user: user as RegularUser,
      onSwitchRole: _switchRole,
    );
  }
}
