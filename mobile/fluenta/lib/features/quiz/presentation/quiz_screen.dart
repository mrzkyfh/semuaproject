import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:go_router/go_router.dart';

import 'package:fluenta/core/theme/app_colors.dart';
import 'package:fluenta/core/theme/app_radius.dart';
import 'package:fluenta/core/theme/app_spacing.dart';
import 'package:fluenta/core/theme/app_palette.dart';
import 'package:fluenta/core/theme/app_typography.dart';
import 'package:fluenta/core/providers/user_progress_provider.dart';
import 'package:fluenta/core/providers/quiz_progress_provider.dart';
import 'package:fluenta/core/services/supabase_service.dart';
import 'package:fluenta/shared/widgets/primary_button.dart';
import 'package:fluenta/shared/widgets/option_card.dart';
import '../data/quiz_level_model.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final QuizLevel level;

  const QuizScreen({super.key, required this.level});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxLives = 5;

  int _currentQuestionIndex = 0;
  int? _selectedIndex;
  bool _isAnswerChecked = false;
  bool _isAnswerCorrect = false;
  int _correctAnswers = 0;
  int _lives = _maxLives;
  bool _isGameOver = false;

  /// Indeks soal → teks jawaban user saat menjawab salah (untuk pembahasan).
  final Map<int, String> _wrongAnswers = {};

  // State soal tipe "arrange" (susun kalimat) untuk soal saat ini.
  List<String> _arrangeBank = []; // kata teracak
  List<int> _arrangeChosen = []; // indeks bank sesuai urutan dipilih user

  late AnimationController _heartShakeController;
  late Animation<double> _heartShakeAnimation;

  QuizQuestion get _currentQuestion =>
      widget.level.questions[_currentQuestionIndex];
  double get _progress =>
      (_currentQuestionIndex + 1) / widget.level.questions.length;

  @override
  void initState() {
    super.initState();
    _heartShakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _heartShakeAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _heartShakeController, curve: Curves.elasticIn),
    );
    _prepareArrange();
  }

  @override
  void dispose() {
    _heartShakeController.dispose();
    super.dispose();
  }

  /// Apakah soal saat ini sudah punya jawaban siap diperiksa.
  bool get _hasAnswer => _currentQuestion.isArrange
      ? (_arrangeBank.isNotEmpty &&
            _arrangeChosen.length == _arrangeBank.length)
      : _selectedIndex != null;

  /// Teks jawaban yang dipilih user (untuk pembahasan).
  String get _currentAnswerText => _currentQuestion.isArrange
      ? _arrangeChosen.map((i) => _arrangeBank[i]).join(' ')
      : (_selectedIndex != null
            ? _currentQuestion.options[_selectedIndex!]
            : '');

  bool _evaluateCorrect() {
    if (_currentQuestion.isArrange) {
      return _currentAnswerText.trim() ==
          _currentQuestion.correctSentence.trim();
    }
    return _selectedIndex == _currentQuestion.correctAnswerIndex;
  }

  void _onCheckAnswer() {
    if (!_hasAnswer || _isGameOver) return;

    if (!_isAnswerChecked) {
      final isCorrect = _evaluateCorrect();
      setState(() {
        _isAnswerChecked = true;
        _isAnswerCorrect = isCorrect;
        if (isCorrect) {
          _correctAnswers++;
        } else {
          _lives--;
          _wrongAnswers[_currentQuestionIndex] = _currentAnswerText;
          _heartShakeController.forward(from: 0);
        }
      });

      // If lives run out, show game over after a short delay
      if (_lives <= 0) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) _showGameOver();
        });
      }
    } else {
      // Advance to next question or finish
      if (_currentQuestionIndex < widget.level.questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _isAnswerChecked = false;
          _selectedIndex = null;
          _isAnswerCorrect = false;
        });
        _prepareArrange();
      } else {
        _finishQuiz();
      }
    }
  }

  /// Menyiapkan bank kata teracak untuk soal "arrange" saat ini.
  void _prepareArrange() {
    final q = widget.level.questions[_currentQuestionIndex];
    if (q.isArrange) {
      _arrangeBank = List<String>.from(q.options)..shuffle();
    } else {
      _arrangeBank = [];
    }
    _arrangeChosen = [];
  }

  // ── Calculate stars ──────────────────────────────────────────────────────────
  int _calculateStars() {
    final percentage = (_correctAnswers / widget.level.questions.length) * 100;
    if (percentage >= 90) return 3;
    if (percentage >= 70) return 2;
    if (percentage >= 50) return 1;
    return 0;
  }

  // ── Save progress to Supabase ────────────────────────────────────────────────
  Future<void> _saveProgress(int stars) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final xp = xpForStars(stars);

    try {
      await SupabaseService.saveQuizLevelProgress(
        userId: user.id,
        levelId: widget.level.id,
        stars: stars,
      );

      if (xp > 0) {
        await ref.read(userProgressControllerProvider.notifier).addXp(xp);
      }

      await SupabaseService.saveQuizResult({
        'user_id': user.id,
        'level_id': widget.level.id,
        'score': ((_correctAnswers / widget.level.questions.length) * 100)
            .toInt(),
        'total_questions': widget.level.questions.length,
        'correct_answers': _correctAnswers,
        'stars': stars,
        'xp_earned': xp,
      });

      ref.invalidate(quizLevelProgressProvider);
    } catch (e) {
      // Progress gagal disimpan — tampilkan snackbar jika widget masih aktif.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan progres. Coba ulangi nanti.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // ── Finish quiz ──────────────────────────────────────────────────────────────
  void _finishQuiz() {
    final stars = _calculateStars();
    // Tampilkan hasil dulu, simpan progress di background.
    // _showQuizResults bisa langsung karena tidak bergantung pada hasil save.
    _showQuizResults(stars);
    _saveProgress(stars);
  }

  void _restartQuiz() {
    setState(() {
      _currentQuestionIndex = 0;
      _selectedIndex = null;
      _isAnswerChecked = false;
      _isAnswerCorrect = false;
      _correctAnswers = 0;
      _lives = _maxLives;
      _isGameOver = false;
      _wrongAnswers.clear();
    });
    _prepareArrange();
  }

  // ── Game Over dialog ─────────────────────────────────────────────────────────
  void _showGameOver() {
    if (!mounted) return;
    setState(() => _isGameOver = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            const Icon(Icons.heart_broken, color: AppColors.danger, size: 56),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Nyawa Habis!',
              textAlign: TextAlign.center,
              style: AppTypography.headline,
            ),
          ],
        ),
        content: Text(
          'Kamu kehabisan nyawa. Coba lagi dari awal!',
          textAlign: TextAlign.center,
          style: AppTypography.body.copyWith(
            fontSize: 15,
            color: context.colors.textSecondary,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            children: [
              PrimaryButton(
                text: 'Coba Lagi',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _restartQuiz();
                },
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  if (context.canPop()) { context.pop(); } else { context.go('/home'); }
                },
                child: Text('Keluar', style: AppTypography.bodySm),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Results dialog ───────────────────────────────────────────────────────────
  void _showQuizResults(int stars) {
    if (!mounted) return;
    final percentage = (_correctAnswers / widget.level.questions.length) * 100;
    final xp = xpForStars(stars);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            // Stars
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                return AnimatedSwitcher(
                  duration: Duration(milliseconds: 300 + i * 150),
                  child: Icon(
                    i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                    key: ValueKey('$i-$stars'),
                    color: AppColors.secondary,
                    size: 48,
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              stars == 3
                  ? '🎉 Sempurna!'
                  : stars == 2
                  ? '👏 Bagus Sekali!'
                  : stars == 1
                  ? '💪 Usaha Bagus!'
                  : '😅 Coba Lagi!',
              style: AppTypography.headline.copyWith(fontSize: 22),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Score
            Text(
              '$_correctAnswers / ${widget.level.questions.length}',
              style: AppTypography.display.copyWith(
                fontSize: 36,
                color: AppColors.primary,
              ),
            ),
            Text(
              '${percentage.toInt()}% Benar',
              style: AppTypography.body.copyWith(
                fontSize: 15,
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // XP earned
            if (xp > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.brPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt, color: AppColors.primary, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      '+$xp XP',
                      style: AppTypography.titleMd.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            // Lives remaining
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_maxLives, (i) {
                return Icon(
                  i < _lives ? Icons.favorite : Icons.favorite_border,
                  color: AppColors.danger,
                  size: 22,
                );
              }),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          Column(
            children: [
              PrimaryButton(
                text: 'Lanjutkan',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  if (context.canPop()) { context.pop(); } else { context.go('/home'); }
                },
              ),
              if (_wrongAnswers.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                TextButton.icon(
                  onPressed: () => _showReview(ctx),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(
                    'Lihat Pembahasan (${_wrongAnswers.length})',
                    style: AppTypography.bodySm,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _restartQuiz();
                },
                child: Text('Main Lagi', style: AppTypography.bodySm),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Pembahasan soal yang dijawab salah ──────────────────────────────────────
  void _showReview(BuildContext resultCtx) {
    final wrongIndices = _wrongAnswers.keys.toList()..sort();

    showModalBottomSheet<void>(
      context: resultCtx,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (ctx, scrollController) => Column(
          children: [
            const SizedBox(height: AppSpacing.md),
            Text('Pembahasan', style: AppTypography.titleLg),
            Text(
              'Pelajari ${wrongIndices.length} soal yang masih keliru',
              style: AppTypography.bodySm.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: wrongIndices.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, i) {
                  final qIndex = wrongIndices[i];
                  final q = widget.level.questions[qIndex];
                  final chosen = _wrongAnswers[qIndex]!;
                  return _buildReviewCard(q, chosen, i + 1);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(QuizQuestion q, String chosenText, int number) {
    final correctText =
        q.isArrange ? q.correctSentence : q.options[q.correctAnswerIndex];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number. ${q.question}',
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Jawaban kamu (salah).
          _reviewAnswerRow(
            icon: Icons.close_rounded,
            color: AppColors.danger,
            label: 'Jawabanmu',
            text: chosenText.isEmpty ? '-' : chosenText,
          ),
          const SizedBox(height: AppSpacing.xs),
          // Jawaban benar.
          _reviewAnswerRow(
            icon: Icons.check_rounded,
            color: AppColors.success,
            label: 'Jawaban benar',
            text: correctText,
          ),
          if (q.explanation != null && q.explanation!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: AppRadius.brMd,
              ),
              child: Text(
                '💡 ${q.explanation}',
                style: AppTypography.bodySm,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reviewAnswerRow({
    required IconData icon,
    required Color color,
    required String label,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTypography.bodySm.copyWith(
                color: context.colors.textPrimary,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: AppTypography.bodySm.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                TextSpan(
                  text: text,
                  style: AppTypography.bodySm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Difficulty helpers ───────────────────────────────────────────────────────
  Color _getDifficultyColor() {
    switch (_currentQuestion.difficulty) {
      case 'easy':
        return AppColors.success;
      case 'medium':
        return AppColors.warning;
      case 'hard':
        return AppColors.danger;
      default:
        return AppColors.primary;
    }
  }

  String _getDifficultyLabel() {
    switch (_currentQuestion.difficulty) {
      case 'easy':
        return 'MUDAH';
      case 'medium':
        return 'MENENGAH';
      case 'hard':
        return 'SULIT';
      default:
        return 'MUDAH';
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: context.colors.textSecondary,
                      size: 28,
                    ),
                    onPressed: () {
                      if (context.canPop()) { context.pop(); } else { context.go('/home'); }
                    },
                  ),
                  Expanded(
                    child: LinearPercentIndicator(
                      lineHeight: 16.0,
                      percent: _progress,
                      barRadius: const Radius.circular(8),
                      backgroundColor: context.colors.borderStrong,
                      progressColor: AppColors.primary,
                      animation: true,
                      animateFromLastPercent: true,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  // ── Lives ──────────────────────────────────────────────────
                  AnimatedBuilder(
                    animation: _heartShakeAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(_heartShakeAnimation.value, 0),
                        child: child,
                      );
                    },
                    child: Row(
                      children: [
                        const Icon(
                          Icons.favorite,
                          color: AppColors.danger,
                          size: 26,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          '$_lives',
                          style: AppTypography.titleMd.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Question content ─────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            // Soft tint conveys difficulty by hue; dark text
                            // keeps the label AA-legible on every color
                            // (solid fills like yellow fail contrast).
                            color: _getDifficultyColor().withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: AppRadius.brMd,
                          ),
                          child: Text(
                            _getDifficultyLabel(),
                            style: AppTypography.label.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: context.colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Soal ${_currentQuestionIndex + 1} dari ${widget.level.questions.length}',
                          style: AppTypography.label,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      _currentQuestion.question,
                      style: AppTypography.headline,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Expanded(
                      child: _currentQuestion.isArrange
                          ? _buildArrangeArea()
                          : GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 1.2,
                                    crossAxisSpacing: AppSpacing.md,
                                    mainAxisSpacing: AppSpacing.md,
                                  ),
                              itemCount: _currentQuestion.options.length,
                              itemBuilder: (context, index) {
                                return OptionCard(
                                  text: _currentQuestion.options[index],
                                  isSelected: _selectedIndex == index,
                                  onTap: _isAnswerChecked
                                      ? () {}
                                      : () => setState(
                                            () => _selectedIndex = index,
                                          ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom action bar ────────────────────────────────────────────
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  // ── Area soal "Susun Kalimat" ───────────────────────────────────────────────
  Widget _buildArrangeArea() {
    final chosenSet = _arrangeChosen.toSet();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Area jawaban (kalimat yang sedang disusun).
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 88),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.surfaceMuted,
              borderRadius: AppRadius.brCard,
              border: Border.all(color: context.colors.border, width: 2),
            ),
            child: _arrangeChosen.isEmpty
                ? Text(
                    'Ketuk kata di bawah untuk menyusun kalimat.',
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  )
                : Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (var pos = 0; pos < _arrangeChosen.length; pos++)
                        _wordChip(
                          _arrangeBank[_arrangeChosen[pos]],
                          selected: true,
                          onTap: _isAnswerChecked
                              ? null
                              : () => setState(
                                    () => _arrangeChosen.removeAt(pos),
                                  ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Bank kata yang belum dipakai.
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < _arrangeBank.length; i++)
                if (!chosenSet.contains(i))
                  _wordChip(
                    _arrangeBank[i],
                    selected: false,
                    onTap: _isAnswerChecked
                        ? null
                        : () => setState(() => _arrangeChosen.add(i)),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wordChip(String text, {required bool selected, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : context.colors.surface,
          borderRadius: AppRadius.brMd,
          border: Border.all(
            color: selected ? AppColors.primary : context.colors.borderStrong,
            width: 2,
          ),
        ),
        child: Text(
          text,
          style: AppTypography.body.copyWith(
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primary : context.colors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    Color bgColor = context.colors.surface;
    String buttonText = 'PERIKSA';
    Color buttonColor = context.colors.borderStrong;
    Color shadowColor = context.colors.borderStrong;
    Color textColor = context.colors.textSecondary;

    if (_hasAnswer && !_isAnswerChecked) {
      buttonColor = AppColors.primary;
      shadowColor = AppColors.primaryDark;
      textColor = AppColors.textInverse;
    } else if (_isAnswerChecked) {
      buttonText = _currentQuestionIndex < widget.level.questions.length - 1
          ? 'LANJUT'
          : 'SELESAI';
      if (_isAnswerCorrect) {
        bgColor = AppColors.successSurface;
        buttonColor = AppColors.success;
        shadowColor = AppColors.successDark;
        textColor = AppColors.textInverse;
      } else {
        bgColor = AppColors.dangerSurface;
        buttonColor = AppColors.danger;
        shadowColor = AppColors.dangerDark;
        textColor = AppColors.textInverse;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: context.colors.borderStrong, width: 2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isAnswerChecked) ...[
            Row(
              children: [
                Icon(
                  _isAnswerCorrect ? Icons.check_circle : Icons.cancel,
                  color: _isAnswerCorrect
                      ? AppColors.success
                      : AppColors.danger,
                  size: 32,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  _isAnswerCorrect ? 'Hebat!' : 'Salah!',
                  style: AppTypography.titleLg.copyWith(
                    color: _isAnswerCorrect
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                ),
              ],
            ),
            if (!_isAnswerCorrect) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Jawaban benar: ${_currentQuestion.isArrange ? _currentQuestion.correctSentence : _currentQuestion.options[_currentQuestion.correctAnswerIndex]}',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.danger,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Show remaining lives
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Text(
                    'Sisa nyawa: ',
                    style: AppTypography.bodySm.copyWith(
                      fontSize: 13,
                      color: AppColors.danger,
                    ),
                  ),
                  ...List.generate(_maxLives, (i) {
                    return Icon(
                      i < _lives ? Icons.favorite : Icons.favorite_border,
                      color: AppColors.danger,
                      size: 18,
                    );
                  }),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
          ],
          PrimaryButton(
            text: buttonText,
            color: buttonColor,
            shadowColor: shadowColor,
            textColor: textColor,
            onPressed: _lives > 0 ? _onCheckAnswer : () {},
          ),
        ],
      ),
    );
  }
}
