import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/user_progress_provider.dart';
import '../../../core/providers/vocabulary_provider.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_feedback.dart';
import '../../../shared/widgets/primary_button.dart';

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  String selectedCategory = 'Semua';
  String _query = '';

  /// Kata yang sudah disimpan user ke "Kata-kataku" (di-load dari Supabase).
  final Set<String> _savedWords = {};

  @override
  void initState() {
    super.initState();
    _loadSavedWords();
  }

  // ── Persistensi "Kata-kataku" ───────────────────────────────────────────────
  Future<void> _loadSavedWords() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    try {
      final rows = await SupabaseService.getUserVocabulary(user.id);
      if (!mounted) return;
      setState(() {
        _savedWords
          ..clear()
          ..addAll(rows.map((r) => (r['word'] ?? '').toString()));
      });
    } catch (_) {
      // Diamkan: layar tetap bisa dipakai walau gagal memuat koleksi.
    }
  }

  Future<void> _toggleSavedWord(Map<String, dynamic> wordData) async {
    final user = ref.read(currentUserProvider);
    final word = (wordData['word'] ?? '').toString();
    if (word.isEmpty) return;

    if (user == null) {
      AppFeedback.error(context, 'Masuk dulu untuk menyimpan kata.');
      return;
    }

    final wasSaved = _savedWords.contains(word);
    // Optimistic update.
    setState(() {
      if (wasSaved) {
        _savedWords.remove(word);
      } else {
        _savedWords.add(word);
      }
    });

    try {
      if (wasSaved) {
        await SupabaseService.removeFromVocabulary(user.id, word);
      } else {
        await SupabaseService.addToVocabulary({
          'user_id': user.id,
          'word': word,
          'translation': (wordData['translation'] ?? '').toString(),
          'pronunciation': (wordData['pronunciation'] ?? '').toString(),
          'definition': (wordData['definition'] ?? '').toString(),
          'level': (wordData['level'] ?? 'beginner').toString(),
          'mastery': 0.0,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      // Pastikan daftar "Kata-kataku" lain ikut ter-refresh.
      ref.invalidate(vocabularyProvider);
      if (!mounted) return;
      AppFeedback.success(
        context,
        wasSaved
            ? '"$word" dihapus dari Kata-kataku'
            : '"$word" ditambahkan ke Kata-kataku',
      );
    } catch (e) {
      // Rollback bila gagal.
      if (!mounted) return;
      setState(() {
        if (wasSaved) {
          _savedWords.add(word);
        } else {
          _savedWords.remove(word);
        }
      });
      AppFeedback.error(context, 'Gagal menyimpan: $e');
    }
  }

  // ── Helper warna level (untuk data DB maupun bawaan) ────────────────────────
  Color _levelColor(String level) {
    final l = level.toLowerCase();
    if (l.contains('menengah')) return AppColors.warning;
    if (l.contains('mahir')) return AppColors.secondary;
    if (l.contains('hari ini')) return AppColors.primary;
    if (l.contains('fasih')) return AppColors.success;
    return AppColors.primary;
  }

  List<String> _categoriesFrom(List<Map<String, dynamic>> words) {
    final set = <String>{};
    for (final w in words) {
      final c = (w['category'] ?? '').toString();
      if (c.isNotEmpty && c != 'Semua') set.add(c);
    }
    return ['Semua', ...set];
  }

  bool _isWordOfDay(Map<String, dynamic> w) =>
      w['isWordOfDay'] == true || w['is_word_of_day'] == true;

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(vocabularyCatalogProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Kata-kataku',
          style: AppTypography.titleLg.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
          ),
        ),
      ),
      body: SafeArea(
        child: catalogAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Text(
                'Gagal memuat kosakata.\n$e',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
          data: (allWords) => _buildContent(context, allWords),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<Map<String, dynamic>> allWords,
  ) {
    final categories = _categoriesFrom(allWords);
    final q = _query.trim().toLowerCase();
    final filteredWords = allWords.where((w) {
      final matchCategory = selectedCategory == 'Semua' ||
          (w['category'] ?? '').toString() == selectedCategory;
      final matchQuery = q.isEmpty ||
          (w['word'] ?? '').toString().toLowerCase().contains(q) ||
          (w['definition'] ?? '').toString().toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();

    return Column(
      children: [
        // Subtitle
        Container(
          width: double.infinity,
          color: context.colors.surface.withValues(alpha: 0.8),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            'Temukan kata baru, simpan favorit, dan belajar lebih percaya diri setiap hari.',
            style: AppTypography.bodySm.copyWith(
              color: context.colors.textSecondary,
              height: 1.4,
            ),
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.lg),

                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: AppRadius.brCard,
                      border: Border.all(
                        color: context.colors.border,
                        width: 2,
                      ),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Cari ${allWords.length} kata...',
                        hintStyle: AppTypography.body.copyWith(
                          color: context.colors.textSecondary,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: context.colors.textSecondary,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Category Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final c in categories) ...[
                          _buildCategoryChip(c, selectedCategory == c),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Banner review (SRS) — muncul bila ada kata jatuh tempo.
                  ref.watch(dueVocabularyCountProvider).maybeWhen(
                        data: (count) =>
                            count > 0 ? _buildReviewBanner(count) : const SizedBox.shrink(),
                        orElse: () => const SizedBox.shrink(),
                      ),
                  const SizedBox(height: AppSpacing.md),

                  // Word Cards
                  if (filteredWords.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xxl,
                      ),
                      child: Center(
                        child: Text(
                          'Tidak ada kata yang cocok.',
                          style: AppTypography.body.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ...filteredWords.map((wordData) {
                      final isWod = _isWordOfDay(wordData);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: isWod
                            ? _buildWordOfDayCard(wordData)
                            : _buildWordCard(wordData),
                      );
                    }),

                  const SizedBox(height: AppSpacing.xl),

                  // Progress Section
                  _buildProgressSection(),

                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewBanner(int count) {
    return GestureDetector(
      onTap: () async {
        await context.push('/review');
        if (mounted) ref.invalidate(dueVocabularyCountProvider);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: AppRadius.brCard,
        ),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, color: AppColors.textInverse),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saatnya review!',
                    style: AppTypography.titleMd.copyWith(
                      color: AppColors.textInverse,
                    ),
                  ),
                  Text(
                    '$count kata menunggu untuk diulang',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textInverse.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.textInverse,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : context.colors.surface,
          borderRadius: AppRadius.brPill,
          border: Border.all(
            color: isSelected ? AppColors.primary : context.colors.border,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.bodySm.copyWith(
            color: isSelected
                ? AppColors.textInverse
                : context.colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildWordCard(Map<String, dynamic> wordData) {
    final word = (wordData['word'] ?? '').toString();
    final level = (wordData['level'] ?? '').toString();
    final levelColor = _levelColor(level);
    final isSaved = _savedWords.contains(word);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: context.colors.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (level.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: levelColor.withValues(alpha: 0.1),
                    borderRadius: AppRadius.brPill,
                  ),
                  child: Text(
                    level,
                    style: AppTypography.label.copyWith(
                      color: levelColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    tooltip: isSaved
                        ? 'Hapus dari Kata-kataku'
                        : 'Simpan ke Kata-kataku',
                    onPressed: () => _toggleSavedWord(wordData),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    icon: const Icon(
                      Icons.volume_up,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    tooltip: 'Dengar pelafalan',
                    onPressed: () => TtsService.instance.speak(word),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(word, style: AppTypography.headline),
          if ((wordData['pronunciation'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              (wordData['pronunciation'] ?? '').toString(),
              style: AppTypography.bodySm.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.background,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: context.colors.border, width: 1),
            ),
            child: Text(
              (wordData['definition'] ?? '').toString(),
              style: AppTypography.bodySm.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordOfDayCard(Map<String, dynamic> wordData) {
    final word = (wordData['word'] ?? '').toString();
    final isSaved = _savedWords.contains(word);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: const Border(
          bottom: BorderSide(color: AppColors.primaryDarker, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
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
              Row(
                children: [
                  const Icon(Icons.star, color: AppColors.secondary, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'KATA HARI INI',
                    style: AppTypography.label.copyWith(
                      color: AppColors.textInverse,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(
                  Icons.volume_up,
                  color: AppColors.textInverse,
                  size: 24,
                ),
                tooltip: 'Dengar pelafalan',
                onPressed: () => TtsService.instance.speak(word),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            word,
            style: AppTypography.display.copyWith(
              color: AppColors.textInverse,
              height: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            (wordData['pronunciation'] ?? '').toString(),
            style: AppTypography.body.copyWith(
              color: AppColors.textInverse.withValues(alpha: 0.9),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            (wordData['definition'] ?? '').toString(),
            style: AppTypography.body.copyWith(
              color: AppColors.textInverse.withValues(alpha: 0.95),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _toggleSavedWord(wordData),
                  icon: Icon(
                    isSaved ? Icons.check_rounded : Icons.add_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.surface,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.brMd,
                    ),
                    elevation: 0,
                  ),
                  label: Text(
                    isSaved ? 'Tersimpan' : 'Tambah ke Kata-kataku',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push('/quiz'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textInverse,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    side: const BorderSide(
                      color: AppColors.textInverse,
                      width: 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.brMd,
                    ),
                  ),
                  child: Text(
                    'Pelajari',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textInverse,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    final savedCount = _savedWords.length;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.border, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: savedCount == 0 ? 0.0 : (savedCount / 50).clamp(0.0, 1.0),
                  strokeWidth: 12,
                  backgroundColor: context.colors.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$savedCount', style: AppTypography.display),
                  Text('tersimpan', style: AppTypography.bodySm),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            savedCount == 0
                ? 'Mulai simpan kata favoritmu!'
                : 'Kamu terus berkembang!',
            style: AppTypography.titleMd,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            savedCount == 0
                ? 'Tekan ikon bookmark pada kata untuk menambahkannya ke Kata-kataku.'
                : 'Kamu sudah menyimpan $savedCount kata di koleksimu. Terus semangat!',
            style: AppTypography.bodySm,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            text: 'Mulai Kuis',
            onPressed: () => context.push('/quiz'),
          ),
        ],
      ),
    );
  }
}
