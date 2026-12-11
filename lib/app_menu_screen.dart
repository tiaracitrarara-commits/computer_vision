import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'aplikasi_quiz/app.dart';
import 'aplikasi_quiz/services/database_service.dart';
import 'home_screen.dart';
import 'aplikasi_yolo/yolo.dart';
import 'login_screen.dart';

class AppMenuScreen extends StatelessWidget {
  const AppMenuScreen({super.key});

  void _openApp(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _openQuizApp(BuildContext context) async {
    try {
      await DatabaseService.instance.database;
      if (!context.mounted) return;
      _openApp(
        context,
        QuizPboApp(onExit: () => Navigator.of(context).pop()),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka aplikasi Quiz: $error')),
      );
    }
  }

  Future<void> _logout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Anda akan keluar dari akun.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pushReplacement(
              dialogContext,
              MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
            ),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    // StreamBuilder di main.dart otomatis menampilkan halaman login.
    await AuthService().signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Aplikasi'),
        automaticallyImplyLeading: false,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Keluar dari akun',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Pilih aplikasi',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih fitur yang ingin Anda buka.',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  _AppMenuItem(
                    number: '1',
                    title: 'Aplikasi YOLO',
                    subtitle: 'Deteksi objek menggunakan gambar atau kamera.',
                    icon: Icons.center_focus_strong,
                    onTap: () => _openApp(context, const YoloScreen()),
                  ),
                  const SizedBox(height: 16),
                  _AppMenuItem(
                    number: '2',
                    title: 'Aplikasi Elektro',
                    subtitle:
                        'Dashboard, riwayat, dan data pemantauan listrik.',
                    icon: Icons.electric_meter,
                    onTap: () => _openApp(context, const HomeScreen()),
                  ),
                  const SizedBox(height: 16),
                  _AppMenuItem(
                    number: '3',
                    title: 'Aplikasi Quiz PBO',
                    subtitle:
                        'Kuis pemrograman dengan role admin dan pengguna.',
                    icon: Icons.quiz_outlined,
                    onTap: () => _openQuizApp(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppMenuItem extends StatelessWidget {
  const _AppMenuItem({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.primaryContainer,
                child: Icon(icon, color: colors.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$number. $title',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward_ios, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
