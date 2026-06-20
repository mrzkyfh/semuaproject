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
import 'quiz_questions_screen.dart';
import 'widgets/admin_widgets.dart';

class AdminQuizLevelsScreen extends ConsumerWidget {
  const AdminQuizLevelsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(quizLevelsProvider);
    ref.invalidate(adminStatsProvider);
  }

  Future<void> _seed(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AdminService.seedDefaultQuiz();
      await _refresh(ref);
      messenger.showSnackBar(
        const SnackBar(content: Text('Data bawaan berhasil ditambahkan')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal seed: $e')));
    }
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    QuizLevelRow? existing,
    int nextOrder = 0,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _LevelForm(existing: existing, nextOrder: nextOrder),
    );
    if (saved == true) await _refresh(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final levelsAsync = ref.watch(quizLevelsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: levelsAsync.maybeWhen(
        data: (levels) => FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textInverse,
          onPressed: () =>
              _openForm(context, ref, nextOrder: levels.length + 1),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Level'),
        ),
        orElse: () => null,
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: levelsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [
              const SizedBox(height: 120),
              AdminEmptyState(
                icon: Icons.error_outline_rounded,
                message: 'Gagal memuat level.\n$e',
              ),
            ],
          ),
          data: (levels) {
            if (levels.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  const AdminEmptyState(
                    icon: Icons.layers_outlined,
                    message: 'Belum ada level kuis.\nTekan "Tambah Level" '
                        'atau seed dari data bawaan.',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxl,
                    ),
                    child: PrimaryButton.outline(
                      text: 'Seed dari data bawaan',
                      onPressed: () => _seed(context, ref),
                    ),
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
              itemCount: levels.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => _LevelTile(
                level: levels[i],
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AdminQuizQuestionsScreen(level: levels[i]),
                  ),
                ),
                onEdit: () => _openForm(context, ref, existing: levels[i]),
                onDelete: () async {
                  final ok = await _confirmDelete(context, levels[i]);
                  if (ok != true) return;
                  await AdminService.deleteLevel(levels[i].id);
                  await _refresh(ref);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, QuizLevelRow level) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus level?'),
        content: Text(
          'Level "${level.title}" beserta semua soalnya akan dihapus permanen.',
        ),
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

class _LevelTile extends StatelessWidget {
  final QuizLevelRow level;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LevelTile({
    required this.level,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      onTap: onOpen,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: AppRadius.brMd,
            ),
            child: Text(
              '${level.orderIndex}',
              style: AppTypography.titleMd.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        level.title,
                        style: AppTypography.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (level.isLocked) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        Icons.lock_rounded,
                        size: 16,
                        color: context.colors.textSecondary,
                      ),
                    ],
                  ],
                ),
                if (level.category.isNotEmpty)
                  Text(
                    level.category,
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppColors.danger),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _LevelForm extends StatefulWidget {
  final QuizLevelRow? existing;
  final int nextOrder;

  const _LevelForm({this.existing, required this.nextOrder});

  @override
  State<_LevelForm> createState() => _LevelFormState();
}

class _LevelFormState extends State<_LevelForm> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _order;
  late bool _isLocked;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _category = TextEditingController(text: e?.category ?? '');
    _order = TextEditingController(
      text: '${e?.orderIndex ?? widget.nextOrder}',
    );
    _isLocked = e?.isLocked ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _category.dispose();
    _order.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul level wajib diisi')),
      );
      return;
    }
    final level = QuizLevelRow(
      id: widget.existing?.id ?? 0,
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category.text.trim(),
      orderIndex: int.tryParse(_order.text.trim()) ?? widget.nextOrder,
      isLocked: _isLocked,
    );
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await AdminService.updateLevel(widget.existing!.id, level);
      } else {
        await AdminService.addLevel(level);
      }
      if (mounted) Navigator.pop(context, true);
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
              _isEdit ? 'Edit Level' : 'Tambah Level',
              style: AppTypography.titleLg,
            ),
            const SizedBox(height: AppSpacing.lg),
            _field('Judul', _title),
            _field('Deskripsi', _description),
            _field('Kategori', _category),
            _field('Urutan', _order, keyboard: TextInputType.number),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Terkunci'),
              subtitle: const Text('User harus menyelesaikan level sebelumnya'),
              value: _isLocked,
              activeThumbColor: AppColors.primary,
              onChanged: (v) => setState(() => _isLocked = v),
            ),
            const SizedBox(height: AppSpacing.sm),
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

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: controller,
            keyboardType: keyboard,
            decoration: InputDecoration(
              filled: true,
              fillColor: context.colors.surfaceMuted,
              border: const OutlineInputBorder(),
              hintText: label,
            ),
          ),
        ],
      ),
    );
  }
}
