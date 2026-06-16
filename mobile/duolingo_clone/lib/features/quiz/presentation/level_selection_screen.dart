import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/providers/quiz_progress_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../data/quiz_data.dart';
import '../data/quiz_level_model.dart';
import 'quiz_screen.dart';

class LevelSelectionScreen extends ConsumerWidget {
  final String title;
  final String progressLabel;
  final Color accentColor;
  final List<QuizLevel> levels;

  LevelSelectionScreen.english({super.key})
      : title = 'Pelajaran Bahasa Inggris',
        progressLabel = 'Progres Inggris Kamu',
        accentColor = AppTheme.primaryBlue,
        levels = QuizData.getEnglishLevels();

  LevelSelectionScreen.math({super.key})
      : title = 'Pelajaran Matematika',
        progressLabel = 'Progres Matematika Kamu',
        accentColor = AppTheme.tertiaryOrange,
        levels = QuizData.getMathLevels();

  LevelSelectionScreen({super.key})
      : title = 'Pelajaran Bahasa Inggris',
        progressLabel = 'Progres Inggris Kamu',
        accentColor = AppTheme.primaryBlue,
        levels = QuizData.getEnglishLevels();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseLevels = levels;
    final progressAsync = ref.watch(quizLevelProgressProvider);

    return progressAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, s) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
      data: (starsMap) {
        final levelIds = baseLevels.map((level) => level.id).toSet();
        final subjectStarsMap = {
          for (final entry in starsMap.entries)
            if (levelIds.contains(entry.key)) entry.key: entry.value,
        };
        // Merge saved stars into levels and unlock next level
        final levels = _mergeLevels(baseLevels, subjectStarsMap);
        final totalStars =
            subjectStarsMap.values.fold(0, (sum, s) => sum + s);
        final maxStars = levels.length * 3;
        final completedCount = subjectStarsMap.length;
        final overallProgress =
            levels.isEmpty ? 0.0 : completedCount / levels.length;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FF),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: accentColor,
              ),
              onPressed: () {
                if (Navigator.of(context).canPop()) context.pop();
              },
            ),
            title: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: AppTheme.textMain,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                // ── Progress header ──────────────────────────────────────────
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.1),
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
                          Text(
                            progressLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textMain,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Level ${completedCount + 1}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: overallProgress,
                          backgroundColor: AppTheme.borderGray,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            accentColor,
                          ),
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$totalStars / $maxStars ⭐',
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              color: AppTheme.textLight,
                            ),
                          ),
                          Text(
                            '${(overallProgress * 100).toInt()}% Selesai',
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              color: AppTheme.textLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Levels grid ──────────────────────────────────────────────
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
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
    );
  }

  // Merge base levels with saved stars from Supabase
  List<QuizLevel> _mergeLevels(List<QuizLevel> base, Map<int, int> starsMap) {
    return base.asMap().entries.map((entry) {
      final index = entry.key;
      final level = entry.value;
      final savedStars = starsMap[level.id] ?? 0;
      final previousLevelId = index == 0 ? null : base[index - 1].id;
      final prevCompleted =
          index == 0 || starsMap.containsKey(previousLevelId);
      return level.copyWith(
        stars: savedStars,
        isLocked: !prevCompleted,
      );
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
              ? Colors.white
              : Colors.grey.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnlocked
                ? accentColor.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isUnlocked
                      ? accentColor
                      : Colors.grey.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '$levelNumber',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                level.title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isUnlocked ? AppTheme.textMain : Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  level.description,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: isUnlocked ? AppTheme.textLight : Colors.grey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (hasStars) ...[
                    ...List.generate(3, (i) {
                      return Icon(
                        i < level.stars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: AppTheme.secondaryYellow,
                        size: 18,
                      );
                    }),
                  ] else if (isUnlocked) ...[
                    Icon(
                      Icons.play_circle_outline,
                      color: accentColor,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Mulai',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ] else ...[
                    const Icon(Icons.lock, color: Colors.grey, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Terkunci',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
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
