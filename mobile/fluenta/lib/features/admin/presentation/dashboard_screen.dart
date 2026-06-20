import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import 'admin_providers.dart';
import 'widgets/admin_widgets.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(adminStatsProvider),
      child: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ListView(
          children: [
            const SizedBox(height: 120),
            AdminEmptyState(
              icon: Icons.error_outline_rounded,
              message: 'Gagal memuat statistik.\n$e',
            ),
          ],
        ),
        data: (stats) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Ringkasan', style: AppTypography.titleLg),
            const SizedBox(height: AppSpacing.md),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.25,
              children: [
                StatCard(
                  icon: Icons.people_alt_rounded,
                  value: '${stats.userCount}',
                  label: 'Total User',
                  color: AppColors.primary,
                ),
                StatCard(
                  icon: Icons.shield_rounded,
                  value: '${stats.adminCount}',
                  label: 'Admin',
                  color: AppColors.accent,
                ),
                StatCard(
                  icon: Icons.menu_book_rounded,
                  value: '${stats.wordCount}',
                  label: 'Kosakata',
                  color: AppColors.success,
                ),
                StatCard(
                  icon: Icons.layers_rounded,
                  value: '${stats.levelCount}',
                  label: 'Level Kuis',
                  color: AppColors.primary,
                ),
                StatCard(
                  icon: Icons.quiz_rounded,
                  value: '${stats.questionCount}',
                  label: 'Soal Kuis',
                  color: AppColors.secondary,
                ),
                StatCard(
                  icon: Icons.emoji_events_rounded,
                  value: '${stats.completedLevels}',
                  label: 'Level Selesai',
                  color: AppColors.accent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
