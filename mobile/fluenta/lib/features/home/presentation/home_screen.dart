import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/user_progress_model.dart';
import '../../../core/providers/user_progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(userProgressProvider);
    final user = ref.watch(currentUserProvider);

    // Display name: use email prefix or fallback
    final displayName =
        user?.userMetadata?['full_name'] as String? ??
        user?.email?.split('@').first ??
        'there';

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: context.colors.surface.withValues(alpha: 0.8),
                  border: Border(
                    bottom: BorderSide(color: context.colors.border, width: 2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Fluenta',
                        style: AppTypography.titleLg.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ── Welcome ──────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat datang kembali, $displayName!',
                      style: AppTypography.display,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      "Kamu luar biasa hari ini. Siap untuk tantangan berikutnya?",
                      style: AppTypography.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ── Stats Cards ──────────────────────────────────────────────────
              progressAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenH),
                  child: _StatsShimmer(),
                ),
                error: (e, s) => const SizedBox.shrink(),
                data: (progress) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenH,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: [
                          SizedBox(
                            width: (constraints.maxWidth - AppSpacing.md) / 2,
                            child: _buildStatCard(
                              context: context,
                              icon: Icons.local_fire_department,
                              iconColor: AppColors.accent,
                              value: '${progress.streakDays}',
                              label: 'Hari Beruntun',
                            ),
                          ),
                          SizedBox(
                            width: (constraints.maxWidth - AppSpacing.md) / 2,
                            child: _buildStatCard(
                              context: context,
                              icon: Icons.star,
                              iconColor: AppColors.primary,
                              value: 'Lv. ${progress.level}',
                              label: progress.levelLabel,
                            ),
                          ),
                          SizedBox(
                            width: constraints.maxWidth,
                            child: _buildDailyGoalCard(context, progress),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ── Current Lesson Card ──────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: AppRadius.brCard,
                    border: Border.all(color: context.colors.border),
                    boxShadow: AppShadows.elevated,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.card),
                        ),
                        child: Container(
                          height: 180,
                          color: context.colors.borderStrong.withValues(
                            alpha: 0.2,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 60,
                              color: context.colors.textSecondary.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: AppRadius.brPill,
                                  ),
                                  child: Text(
                                    'PELAJARAN SAAT INI',
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  '• Unit 4: Idiom Bisnis',
                                  style: AppTypography.label,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Seni Negosiasi',
                              style: AppTypography.headline,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Kuasai frasa umum dalam rapat penting dan diskusi kontrak.',
                              style: AppTypography.body.copyWith(
                                color: context.colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            PrimaryButton(
                              text: 'Lanjutkan Belajar',
                              onPressed: () => context.push('/quiz'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),

              // ── Quick Access ─────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Akses Cepat', style: AppTypography.headline),
                    TextButton(
                      onPressed: () => context.push('/vocabulary'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Lihat Semua',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH,
                ),
                child: Column(
                  children: [
                    _buildQuickAccessItem(
                      context,
                      icon: Icons.smart_toy,
                      title: 'Chat AI',
                      description:
                          'Latih percakapan dengan tutor AI kami yang suportif.',
                      onTap: () => context.push('/chat'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildQuickAccessItem(
                      context,
                      icon: Icons.quiz,
                      title: 'Kuis Harian',
                      description:
                          'Uji pengetahuanmu dan kumpulkan poin bonus hari ini.',
                      onTap: () => context.push('/quiz'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildQuickAccessItem(
                      context,
                      icon: Icons.menu_book,
                      title: 'Kata-kataku',
                      description:
                          'Ulangi kata-kata yang sudah kamu pelajari minggu ini.',
                      onTap: () => context.push('/vocabulary'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: context.colors.border),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: AppRadius.brPill,
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTypography.headline),
          const SizedBox(height: AppSpacing.xxs),
          Text(label, style: AppTypography.label),
        ],
      ),
    );
  }

  Widget _buildDailyGoalCard(BuildContext context, UserProgressModel progress) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.brCard,
        border: const Border(
          bottom: BorderSide(color: AppColors.primaryDarker, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tujuan Harian',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.textInverse,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${progress.currentDailyXp} / ${progress.dailyGoalXp} XP',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.textInverse,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primaryDarkest.withValues(alpha: 0.3),
              borderRadius: AppRadius.brPill,
            ),
            child: Stack(
              children: [
                FractionallySizedBox(
                  widthFactor: progress.dailyGoalProgress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(right: AppSpacing.xxs),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.textInverse.withValues(alpha: 0.6),
                          borderRadius: AppRadius.brPill,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            progress.dailyGoalMessage,
            style: AppTypography.label.copyWith(
              color: AppColors.textInverse.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brCard,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: AppRadius.brCard,
          border: Border.all(color: Colors.transparent, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: AppRadius.brMd,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: AppColors.primary, size: 30),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.titleLg),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(description, style: AppTypography.bodySm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shimmer placeholder while loading ────────────────────────────────────────
class _StatsShimmer extends StatelessWidget {
  const _StatsShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _shimmerBox(context, height: 110)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _shimmerBox(context, height: 110)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _shimmerBox(context, height: 100),
      ],
    );
  }

  Widget _shimmerBox(BuildContext context, {required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.colors.border,
        borderRadius: AppRadius.brCard,
      ),
    );
  }
}
