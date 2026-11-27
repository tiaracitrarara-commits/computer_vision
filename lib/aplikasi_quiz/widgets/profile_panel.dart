import 'package:flutter/material.dart';

import '../models/app_user.dart';

class ProfilePanel extends StatelessWidget {
  const ProfilePanel({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onSwitchRole,
  });

  final AppUser user;
  final Future<void> Function() onLogout;
  final Future<void> Function(UserRole) onSwitchRole;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF6C5CE7), Color(0xFF00B894)],
              ),
              borderRadius: BorderRadius.circular(32),
            ),
            alignment: Alignment.center,
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          user.name,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text('@${user.username}', textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Center(
          child: Chip(
            avatar: Icon(
              user.canManageQuestions
                  ? Icons.admin_panel_settings_rounded
                  : Icons.person_rounded,
              size: 18,
            ),
            label: Text(user.roleLabel),
          ),
        ),
        const SizedBox(height: 28),
        Card(
          child: Column(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: const Text('Nama lengkap'),
                subtitle: Text(user.name),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.alternate_email_rounded),
                title: const Text('Username'),
                subtitle: Text(user.username),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: const Text('Terdaftar'),
                subtitle: Text(_formatDate(user.createdAt)),
              ),
              if (user is RegularUser) ...<Widget>[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.stars_rounded),
                  title: const Text('Total poin'),
                  subtitle: Text('${(user as RegularUser).totalPoints} poin'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () async {
            try {
              await onSwitchRole(
                user.role == UserRole.admin
                    ? UserRole.pengguna
                    : UserRole.admin,
              );
            } catch (error) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal berganti role: $error')),
              );
            }
          },
          icon: Icon(
            user.role == UserRole.admin
                ? Icons.person_outline_rounded
                : Icons.admin_panel_settings_outlined,
          ),
          label: Text(
            user.role == UserRole.admin
                ? 'Masuk sebagai Pengguna'
                : 'Masuk sebagai Admin',
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () async {
            try {
              await onLogout();
            } catch (error) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal keluar dari akun: $error')),
              );
            }
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Keluar dari Akun'),
        ),
      ],
    );
  }

  String _formatDate(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  }
}
