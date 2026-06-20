import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/quiz_progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_typography.dart';
import '../data/quiz_level_model.dart';
import 'quiz_content_provider.dart';
import 'quiz_screen.dart';

class LevelSelectionScreen extends ConsumerWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contentAsync = ref.watch(quizContentProvider);
    final progressAsync = ref.watch(quizLevelProgressProvider);

    return contentAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (baseLevels) => progressAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (starsMap) {
        // Merge saved stars into levels and unlock next level
        final levels = _mergeLevels(baseLevels, starsMap);
        final totalStars = starsMap.values.fold(0, (sum, s) => sum + s);
        final maxStars = levels.length * 3;
        final completedCount = starsMap.values.where((s) => s > 0).length;
        final overallProgress = levels.isEmpty
            ? 0.0
            : completedCount / levels.length;

        return Scaffold(
          backgroundColor: context.colors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.primary,
              ),
              onPressed: () {
                if (context.canPop()) { context.pop(); } else { context.go('/home'); }
              },
            ),
            title: Text(
              'Pelajaran Bahasa Inggris',
              style: AppTypography.titleLg,
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                // ── Progress header ──────────────────────────────────────────
                Container(
                  margin: const EdgeInsets.all(AppSpacing.lg),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Progres Kamu', style: AppTypography.titleMd),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Level ${completedCount + 1}',
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: overallProgress,
                          backgroundColor: context.colors.borderStrong,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$totalStars / $maxStars ⭐',
                            style: AppTypography.bodySm,
                          ),
                          Text(
                            '${(overallProgress * 100).toInt()}% Selesai',
                            style: AppTypography.bodySm,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Levels grid ──────────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                            childAspectRatio: 1.2,
                          ),
                      itemCount: levels.length,
                      itemBuilder: (context, index) {
                        return _buildLevelCard(
                          context,
                          levels[index],
                          index + 1,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      ),
    );
  }

  // Merge base levels with saved stars from Supabase
  List<QuizLevel> _mergeLevels(List<QuizLevel> base, Map<int, int> starsMap) {
    return base.map((level) {
      final savedStars = starsMap[level.id] ?? 0;
      // Level 1 always unlocked; others unlock if previous level completed
      final prevCompleted = level.id == 1 || (starsMap[level.id - 1] ?? 0) > 0;
      return level.copyWith(stars: savedStars, isLocked: !prevCompleted);
    }).toList();
  }

  Widget _buildLevelCard(
    BuildContext context,
    QuizLevel level,
    int levelNumber,
  ) {
    final isUnlocked = !level.isLocked;
    final hasStars = level.stars > 0;

    return GestureDetector(
      onTap: isUnlocked
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QuizScreen(level: level),
                ),
              );
            }
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: isUnlocked
              ? context.colors.surface
              : Colors.grey.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked
                ? AppColors.primary.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? AppColors.primary
                      : Colors.grey.withValues(alpha: 0.5),
                  borderRadius: AppRadius.brMd,
                ),
                child: Center(
                  child: Text(
                    '$levelNumber',
                    style: AppTypography.titleMd.copyWith(
                      color: AppColors.textInverse,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                level.title,
                style: AppTypography.body.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isUnlocked ? context.colors.textPrimary : Colors.grey,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Expanded(
                child: Text(
                  level.description,
                  style: AppTypography.label.copyWith(
                    color: isUnlocked
                        ? context.colors.textSecondary
                        : Colors.grey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  if (hasStars) ...[
                    ...List.generate(3, (i) {
                      return Icon(
                        i < level.stars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppColors.secondary,
                        size: 18,
                      );
                    }),
                  ] else if (isUnlocked) ...[
                    const Icon(
                      Icons.play_circle_outline,
                      color: AppColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      'Mulai',
                      style: AppTypography.label.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ] else ...[
                    const Icon(Icons.lock, color: Colors.grey, size: 16),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      'Terkunci',
                      style: AppTypography.label.copyWith(
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
