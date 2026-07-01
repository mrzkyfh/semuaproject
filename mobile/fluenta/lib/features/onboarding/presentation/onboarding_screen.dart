import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/user_progress_provider.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/option_card.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../quiz/data/quiz_level_model.dart';
import '../../quiz/presentation/quiz_content_provider.dart';

/// Pilihan intensitas belajar harian.
class _Goal {
  final String label;
  final String desc;
  final int dailyXp;
  const _Goal(this.label, this.desc, this.dailyXp);
}

const _goals = [
  _Goal('Santai', '5 menit / hari', 50),
  _Goal('Reguler', '10 menit / hari', 100),
  _Goal('Serius', '20 menit / hari', 200),
  _Goal('Intens', '30 menit / hari', 300),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0; // 0 = pilih goal, 1 = placement test, 2 = hasil
  int _goalIndex = 1;

  List<QuizQuestion> _placement = [];
  int _placementIndex = 0;
  int _correct = 0;
  int? _selected;
  bool _loadingQuestions = false;
  bool _saving = false;
  int _resultLevel = 1;

  Future<void> _startPlacement() async {
    setState(() => _loadingQuestions = true);
    try {
      final levels = await ref.read(quizContentProvider.future);

      // Ambil hingga 5 soal pilihan ganda dari beberapa level sebagai placement.
      final pool = <QuizQuestion>[];
      for (final level in levels) {
        for (final q in level.questions) {
          if (!q.isArrange) pool.add(q);
        }
      }
      if (!mounted) return;
      setState(() {
        _placement = pool.take(5).toList();
        _loadingQuestions = false;
        if (_placement.isEmpty) {
          _finish(level: 1);
        } else {
          _step = 1;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingQuestions = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat soal: $e')),
      );
    }
  }

  void _answer(int index) {
    if (_selected != null) return;
    final q = _placement[_placementIndex];
    final correct = index == q.correctAnswerIndex;
    setState(() {
      _selected = index;
      if (correct) _correct++;
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      if (_placementIndex < _placement.length - 1) {
        setState(() {
          _placementIndex++;
          _selected = null;
        });
      } else {
        // Level awal: 1 + jumlah benar (dibatasi jumlah level tersedia).
        final level = 1 + _correct;
        setState(() {
          _resultLevel = level;
          _step = 2;
        });
      }
    });
  }

  Future<void> _finish({int? level}) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      // Sesi hilang — arahkan ke login.
      if (mounted) context.go('/login');
      return;
    }
    setState(() => _saving = true);
    final startingLevel = level ?? _resultLevel;
    try {
      await SupabaseService.updateUserProgress(user.id, {
        'level': startingLevel,
        'daily_goal_xp': _goals[_goalIndex].dailyXp,
      });
      await SupabaseService.setOnboardingDone(user.id);
      ref.invalidate(userProgressProvider);
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: switch (_step) {
            0 => _buildGoalStep(),
            1 => _buildPlacementStep(),
            _ => _buildResultStep(),
          },
        ),
      ),
    );
  }

  // ── Step 0: pilih intensitas ────────────────────────────────────────────────
  Widget _buildGoalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Text('Selamat datang di Fluenta! 👋', style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Seberapa sering kamu ingin belajar?',
          style: AppTypography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Expanded(
          child: ListView.separated(
            itemCount: _goals.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) {
              final g = _goals[i];
              final selected = i == _goalIndex;
              return GestureDetector(
                onTap: () => setState(() => _goalIndex = i),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : context.colors.surface,
                    borderRadius: AppRadius.brCard,
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : context.colors.border,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.label,
                              style: AppTypography.titleMd.copyWith(
                                color: selected
                                    ? AppColors.primary
                                    : context.colors.textPrimary,
                              ),
                            ),
                            Text(
                              '${g.desc} · target ${g.dailyXp} XP',
                              style: AppTypography.bodySm.copyWith(
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.primary),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        PrimaryButton(
          text: 'Lanjut',
          isLoading: _loadingQuestions,
          onPressed: _loadingQuestions ? null : _startPlacement,
        ),
      ],
    );
  }

  // ── Step 1: placement test ──────────────────────────────────────────────────
  Widget _buildPlacementStep() {
    final q = _placement[_placementIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: AppRadius.brPill,
          child: LinearProgressIndicator(
            value: (_placementIndex + 1) / _placement.length,
            minHeight: 8,
            backgroundColor: context.colors.border,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Tes penempatan · ${_placementIndex + 1}/${_placement.length}',
          style: AppTypography.label.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(q.question, style: AppTypography.headline),
        const SizedBox(height: AppSpacing.xl),
        Expanded(
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
            ),
            itemCount: q.options.length,
            itemBuilder: (context, index) => OptionCard(
              text: q.options[index],
              isSelected: _selected == index,
              onTap: () => _answer(index),
            ),
          ),
        ),
      ],
    );
  }

  // ── Step 2: hasil ───────────────────────────────────────────────────────────
  Widget _buildResultStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        const Icon(Icons.workspace_premium_rounded,
            color: AppColors.secondary, size: 80),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Kamu mulai dari Level $_resultLevel',
          textAlign: TextAlign.center,
          style: AppTypography.headline,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Berdasarkan tes penempatan, kami siapkan materi yang pas untukmu. '
          'Target harian: ${_goals[_goalIndex].dailyXp} XP.',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const Spacer(),
        PrimaryButton(
          text: 'Mulai Belajar',
          isLoading: _saving,
          onPressed: _saving ? null : () => _finish(),
        ),
      ],
    );
  }
}
