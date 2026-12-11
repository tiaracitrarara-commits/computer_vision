import 'package:flutter/material.dart';

/// Menyediakan aksi "kembali ke menu utama" untuk seluruh halaman Quiz.
class QuizExitScope extends InheritedWidget {
  const QuizExitScope({super.key, required this.onExit, required super.child});

  final VoidCallback onExit;

  static VoidCallback? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<QuizExitScope>()?.onExit;

  @override
  bool updateShouldNotify(QuizExitScope oldWidget) => onExit != oldWidget.onExit;
}

/// Tombol back untuk AppBar halaman utama Quiz (kembali ke Menu Aplikasi).
class QuizBackButton extends StatelessWidget {
  const QuizBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final VoidCallback? onExit = QuizExitScope.maybeOf(context);
    if (onExit == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Kembali ke menu utama',
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: onExit,
    );
  }
}
