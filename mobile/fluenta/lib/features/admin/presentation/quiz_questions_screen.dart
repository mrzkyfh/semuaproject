import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';
import '../data/admin_models.dart';
import '../data/admin_service.dart';
import 'admin_providers.dart';
import 'widgets/admin_widgets.dart';

class AdminQuizQuestionsScreen extends ConsumerWidget {
  final QuizLevelRow level;

  const AdminQuizQuestionsScreen({super.key, required this.level});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(quizQuestionsProvider(level.id));
    ref.invalidate(adminStatsProvider);
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    QuizQuestionRow? existing,
    int nextOrder = 0,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _QuestionForm(
        levelId: level.id,
        existing: existing,
        nextOrder: nextOrder,
      ),
    );
    if (saved == true) await _refresh(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionsAsync = ref.watch(quizQuestionsProvider(level.id));

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          level.title,
          style: AppTypography.titleLg,
        ),
      ),
      floatingActionButton: questionsAsync.maybeWhen(
        data: (questions) => FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textInverse,
          onPressed: () =>
              _openForm(context, ref, nextOrder: questions.length + 1),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Soal'),
        ),
        orElse: () => null,
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: questionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [
              const SizedBox(height: 120),
              AdminEmptyState(
                icon: Icons.error_outline_rounded,
                message: 'Gagal memuat soal.\n$e',
              ),
            ],
          ),
          data: (questions) {
            if (questions.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  AdminEmptyState(
                    icon: Icons.quiz_outlined,
                    message: 'Belum ada soal di level ini.\nTekan "Tambah Soal".',
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                96,
              ),
              itemCount: questions.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => _QuestionTile(
                index: i + 1,
                question: questions[i],
                onEdit: () => _openForm(context, ref, existing: questions[i]),
                onDelete: () async {
                  final ok = await _confirmDelete(context);
                  if (ok != true) return;
                  await AdminService.deleteQuestion(questions[i].id);
                  await _refresh(ref);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus soal?'),
        content: const Text('Soal ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  final int index;
  final QuizQuestionRow question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _QuestionTile({
    required this.index,
    required this.question,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '$index. ${question.question}',
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.danger),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ...List.generate(question.options.length, (i) {
            final isCorrect = i == question.correctAnswerIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(
                    isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: isCorrect
                        ? AppColors.success
                        : context.colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      question.options[i],
                      style: AppTypography.bodySm.copyWith(
                        color: isCorrect
                            ? AppColors.success
                            : context.colors.textPrimary,
                        fontWeight:
                            isCorrect ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: AppSpacing.xs),
          _difficultyChip(question.difficulty),
        ],
      ),
    );
  }

  Widget _difficultyChip(String difficulty) {
    final color = switch (difficulty) {
      'easy' => AppColors.success,
      'hard' => AppColors.danger,
      _ => AppColors.accent,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: AppRadius.brPill,
      ),
      child: Text(
        difficulty.toUpperCase(),
        style: AppTypography.label.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _QuestionForm extends StatefulWidget {
  final int levelId;
  final QuizQuestionRow? existing;
  final int nextOrder;

  const _QuestionForm({
    required this.levelId,
    this.existing,
    required this.nextOrder,
  });

  @override
  State<_QuestionForm> createState() => _QuestionFormState();
}

class _QuestionFormState extends State<_QuestionForm> {
  late final TextEditingController _question;
  late final TextEditingController _explanation;
  late final List<TextEditingController> _options;
  late int _correctIndex;
  late String _difficulty;
  late String _type;
  bool _saving = false;

  bool get _isArrange => _type == 'arrange';

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _question = TextEditingController(text: e?.question ?? '');
    _explanation = TextEditingController(text: e?.explanation ?? '');
    final opts = e?.options ?? const ['', '', '', ''];
    _options = [
      for (final o in (opts.length < 2 ? [...opts, '', ''] : opts))
        TextEditingController(text: o),
    ];
    _correctIndex = e?.correctAnswerIndex ?? 0;
    _difficulty = e?.difficulty ?? 'medium';
    _type = e?.type ?? 'multiple_choice';
  }

  @override
  void dispose() {
    _question.dispose();
    _explanation.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    setState(() => _options.add(TextEditingController()));
  }

  void _removeOption(int i) {
    if (_options.length <= 2) return;
    setState(() {
      _options.removeAt(i).dispose();
      if (_correctIndex >= _options.length) {
        _correctIndex = _options.length - 1;
      }
    });
  }

  Future<void> _save() async {
    final options =
        _options.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    if (_question.text.trim().isEmpty) {
      _toast('Pertanyaan wajib diisi');
      return;
    }
    if (options.length < 2) {
      _toast(_isArrange ? 'Minimal 2 kata' : 'Minimal 2 opsi jawaban');
      return;
    }
    if (!_isArrange && _correctIndex >= options.length) {
      _toast('Pilih jawaban benar yang valid');
      return;
    }
    final q = QuizQuestionRow(
      id: widget.existing?.id ?? '',
      levelId: widget.levelId,
      question: _question.text.trim(),
      options: options,
      // Untuk "arrange", urutan benar = urutan input opsi; index tak dipakai.
      correctAnswerIndex: _isArrange ? 0 : _correctIndex,
      explanation: _explanation.text.trim().isEmpty
          ? null
          : _explanation.text.trim(),
      difficulty: _difficulty,
      type: _type,
      orderIndex: widget.existing?.orderIndex ?? widget.nextOrder,
    );
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await AdminService.updateQuestion(widget.existing!.id, q);
      } else {
        await AdminService.addQuestion(q);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        _toast('Gagal menyimpan: $e');
      }
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: AppSpacing.lg + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEdit ? 'Edit Soal' : 'Tambah Soal',
              style: AppTypography.titleLg,
            ),
            const SizedBox(height: AppSpacing.lg),
            _label('Tipe Soal'),
            const SizedBox(height: AppSpacing.xs),
            _typeSelector(),
            const SizedBox(height: AppSpacing.md),
            _label('Pertanyaan'),
            _textField(_question, 'Tulis pertanyaan', maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _label(
                    _isArrange
                        ? 'Kata (isi sesuai URUTAN BENAR)'
                        : 'Opsi Jawaban (pilih yang benar)',
                  ),
                ),
                TextButton.icon(
                  onPressed: _addOption,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(_isArrange ? 'Kata' : 'Opsi'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ...List.generate(_options.length, (i) => _optionRow(i)),
            const SizedBox(height: AppSpacing.md),
            _label('Tingkat Kesulitan'),
            const SizedBox(height: AppSpacing.xs),
            _difficultySelector(),
            const SizedBox(height: AppSpacing.md),
            _label('Penjelasan (opsional)'),
            _textField(_explanation, 'Penjelasan jawaban', maxLines: 2),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              text: _isEdit ? 'Simpan' : 'Tambah',
              isLoading: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _optionRow(int i) {
    final isCorrect = i == _correctIndex;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          if (_isArrange)
            // Nomor urutan kata (urutan input = urutan benar).
            Container(
              width: 40,
              alignment: Alignment.center,
              child: Text(
                '${i + 1}.',
                style: AppTypography.bodySm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            )
          else
            IconButton(
              onPressed: () => setState(() => _correctIndex = i),
              icon: Icon(
                isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: isCorrect
                    ? AppColors.success
                    : context.colors.textSecondary,
              ),
            ),
          Expanded(
            child: TextField(
              controller: _options[i],
              decoration: InputDecoration(
                filled: true,
                fillColor: context.colors.surfaceMuted,
                border: const OutlineInputBorder(),
                hintText: _isArrange ? 'Kata ke-${i + 1}' : 'Opsi ${i + 1}',
                isDense: true,
              ),
            ),
          ),
          IconButton(
            onPressed: _options.length > 2 ? () => _removeOption(i) : null,
            icon: Icon(
              Icons.close_rounded,
              color: _options.length > 2
                  ? context.colors.textSecondary
                  : context.colors.border,
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeSelector() {
    const types = {
      'multiple_choice': 'Pilihan Ganda',
      'arrange': 'Susun Kalimat',
    };
    return Row(
      children: [
        for (final entry in types.entries)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: _type == entry.key,
              selectedColor: AppColors.primary.withValues(alpha: 0.15),
              onSelected: (_) => setState(() => _type = entry.key),
            ),
          ),
      ],
    );
  }

  Widget _difficultySelector() {
    const levels = ['easy', 'medium', 'hard'];
    return Row(
      children: [
        for (final d in levels)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: ChoiceChip(
              label: Text(d),
              selected: _difficulty == d,
              selectedColor: AppColors.primary.withValues(alpha: 0.15),
              onSelected: (_) => setState(() => _difficulty = d),
            ),
          ),
      ],
    );
  }

  Widget _label(String text) => Text(
        text,
        style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
      );

  Widget _textField(
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          filled: true,
          fillColor: context.colors.surfaceMuted,
          border: const OutlineInputBorder(),
          hintText: hint,
        ),
      ),
    );
  }
}
