import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_typography.dart';
import 'admin_providers.dart';
import 'dashboard_screen.dart';
import 'quiz_levels_screen.dart';
import 'users_screen.dart';
import 'widgets/admin_widgets.dart';
import 'words_screen.dart';

/// Pembungkus panel admin: cek role lalu tampilkan navigasi 4 tab.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdminAsync = ref.watch(isAdminProvider);

    return isAdminAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _denied(context, 'Gagal memeriksa akses.\n$e'),
      data: (isAdmin) {
        if (!isAdmin) {
          return _denied(
            context,
            'Kamu tidak punya akses ke panel admin.',
          );
        }
        return const _AdminHome();
      },
    );
  }

  Widget _denied(BuildContext context, String message) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panel Admin')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AdminEmptyState(icon: Icons.lock_rounded, message: message),
          TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('Kembali ke Beranda'),
          ),
        ],
      ),
    );
  }
}

class _AdminHome extends StatefulWidget {
  const _AdminHome();

  @override
  State<_AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<_AdminHome> {
  int _index = 0;

  static const _titles = ['Dashboard', 'Pengguna', 'Kosakata', 'Kuis'];
  static const _pages = [
    AdminDashboardScreen(),
    AdminUsersScreen(),
    AdminWordsScreen(),
    AdminQuizLevelsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary),
          onPressed: () => context.go('/home'),
        ),
        title: Text(
          'Admin · ${_titles[_index]}',
          style: AppTypography.titleLg.copyWith(color: AppColors.primary),
        ),
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: context.colors.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_alt_rounded),
            label: 'Pengguna',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Kosakata',
          ),
          NavigationDestination(
            icon: Icon(Icons.quiz_outlined),
            selectedIcon: Icon(Icons.quiz_rounded),
            label: 'Kuis',
          ),
        ],
      ),
    );
  }
}
