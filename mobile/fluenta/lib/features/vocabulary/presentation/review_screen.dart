import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/srs.dart';
import '../../../core/providers/vocabulary_provider.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';

/// Sesi review kata terjadwal (SRS). Kartu ditampilkan satu per satu; user
/// menilai ingatannya, lalu jadwal review berikutnya dihitung & disimpan.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  List<Map<String, dynamic>>? _cards;
  int _index = 0;
  bool _revealed = false;
  int _reviewed = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cards = await ref.read(dueVocabularyProvider.future);
    if (!mounted) return;
    setState(() => _cards = cards);
  }

  Future<void> _grade(ReviewGrade grade) async {
    final cards = _cards!;
    final card = cards[_index];
    final srs = computeSrs(
      grade: grade,
      repetitions: (card['repetitions'] as num?)?.toInt() ?? 0,
      intervalDays: (card['interval_days'] as num?)?.toInt() ?? 0,
      ease: (card['ease'] as num?)?.toDouble() ?? 2.5,
      now: DateTime.now(),
    );

    // Simpan di background agar transisi kartu tetap mulus.
    // Jika gagal, tampilkan snackbar — state lokal tetap maju karena
    // konsistensi akhir dijamin oleh retry review berikutnya.
    SupabaseService.updateVocabularyReview(card['id'], {
      'repetitions': srs.repetitions,
      'interval_days': srs.intervalDays,
      'ease': srs.ease,
      'mastery': srs.mastery,
      'next_review_at': srs.nextReviewAt.toUtc().toIso8601String(),
    }).catchError((e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan review. Cek koneksi internet.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    });

    setState(() {
      _reviewed++;
      _revealed = false;
      _index++;
    });
  }

  void _finish() {
    ref.invalidate(dueVocabularyProvider);
    ref.invalidate(dueVocabularyCountProvider);
    ref.invalidate(vocabularyProvider);
    if (context.canPop()) { context.pop(); } else { context.go('/home'); }
  }

  @override
  Widget build(BuildContext context) {
    final cards = _cards;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.primary),
          onPressed: () {
            if (context.canPop()) { context.pop(); } else { context.go('/home'); }
          },
        ),
        title: Text('Review', style: AppTypography.titleLg),
        centerTitle: true,
      ),
      body: SafeArea(
        child: cards == null
            ? const Center(child: CircularProgressIndicator())
            : cards.isEmpty
                ? _buildEmpty(context)
                : _index >= cards.length
                    ? _buildSummary(context)
                    : _buildCard(context, cards[_index], cards.length),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.success, size: 64),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Tidak ada kata untuk direview saat ini. 🎉',
              textAlign: TextAlign.center,
              style: AppTypography.titleMd,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Simpan kata baru di tab Kosakata, lalu kembali lagi nanti.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySm.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_rounded,
                color: AppColors.secondary, size: 72),
            const SizedBox(height: AppSpacing.md),
            Text('Sesi selesai!', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Kamu mereview $_reviewed kata. Mantap! 🔥',
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(text: 'Selesai', onPressed: _finish),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    Map<String, dynamic> card,
    int total,
  ) {
    final word = (card['word'] ?? '').toString();
    final pronunciation = (card['pronunciation'] ?? '').toString();
    final definition = (card['definition'] ?? '').toString();
    final translation = (card['translation'] ?? '').toString();

    return Column(
      children: [
        // Progress sesi.
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ClipRRect(
            borderRadius: AppRadius.brPill,
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : _index / total,
              minHeight: 8,
              backgroundColor: context.colors.border,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
        Text(
          '${_index + 1} / $total',
          style: AppTypography.bodySm.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        Expanded(
          child: Center(
            child: GestureDetector(
              onTap: _revealed ? null : () => setState(() => _revealed = true),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(AppSpacing.lg),
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: context.colors.border, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      word,
                      textAlign: TextAlign.center,
                      style: AppTypography.display.copyWith(fontSize: 34),
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up_rounded,
                          color: AppColors.primary),
                      tooltip: 'Dengar pelafalan',
                      onPressed: () => TtsService.instance.speak(word),
                    ),
                    if (pronunciation.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        pronunciation,
                        style: AppTypography.body.copyWith(
                          fontStyle: FontStyle.italic,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    if (!_revealed)
                      Text(
                        'Ketuk untuk lihat arti',
                        style: AppTypography.bodySm.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      )
                    else ...[
                      Divider(color: context.colors.border),
                      const SizedBox(height: AppSpacing.sm),
                      if (translation.isNotEmpty)
                        Text(
                          translation,
                          textAlign: TextAlign.center,
                          style: AppTypography.titleMd.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      if (definition.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          definition,
                          textAlign: TextAlign.center,
                          style: AppTypography.body.copyWith(
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        // Aksi grading (muncul setelah arti dibuka).
        if (_revealed)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: _gradeButton(
                    'Belum Hafal',
                    AppColors.danger,
                    () => _grade(ReviewGrade.again),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _gradeButton(
                    'Hafal',
                    AppColors.primary,
                    () => _grade(ReviewGrade.good),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _gradeButton(
                    'Mudah',
                    AppColors.success,
                    () => _grade(ReviewGrade.easy),
                  ),
                ),
              ],
            ),
          )
        else
          const SizedBox(height: 88),
      ],
    );
  }

  Widget _gradeButton(String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: AppRadius.brMd,
          border: Border.all(color: color, width: 2),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.bodySm.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
