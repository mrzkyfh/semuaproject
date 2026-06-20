import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/primary_button.dart';
import '../data/admin_service.dart';
import 'admin_providers.dart';
import 'widgets/admin_widgets.dart';

/// Kolom yang tidak diedit lewat form (dikelola otomatis oleh DB).
const _hiddenWordKeys = {'id', 'created_at', 'updated_at', 'user_id'};

/// Kolom default bila tabel words masih kosong.
const _defaultWordKeys = ['word', 'meaning', 'example', 'category'];

class AdminWordsScreen extends ConsumerWidget {
  const AdminWordsScreen({super.key});

  List<String> _fieldKeys(List<Map<String, dynamic>> words) {
    if (words.isEmpty) return _defaultWordKeys;
    return words.first.keys.where((k) => !_hiddenWordKeys.contains(k)).toList();
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(adminWordsProvider);
    ref.invalidate(adminStatsProvider);
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    required List<String> keys,
    Map<String, dynamic>? existing,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _WordForm(keys: keys, existing: existing),
    );
    if (saved == true) await _refresh(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wordsAsync = ref.watch(adminWordsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: wordsAsync.maybeWhen(
        data: (words) => FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textInverse,
          onPressed: () => _openForm(context, ref, keys: _fieldKeys(words)),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah Kata'),
        ),
        orElse: () => null,
      ),
      body: wordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ListView(
          children: [
            const SizedBox(height: 120),
            AdminEmptyState(
              icon: Icons.error_outline_rounded,
              message: 'Gagal memuat kosakata.\n$e',
            ),
          ],
        ),
        data: (words) {
          final keys = _fieldKeys(words);
          return AdminPagedList<Map<String, dynamic>>(
            items: words,
            hintText: 'Cari kata...',
            emptyIcon: Icons.menu_book_outlined,
            emptyMessage: 'Tidak ada kata yang cocok.\nTekan "Tambah Kata".',
            onRefresh: () => _refresh(ref),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              96,
            ),
            matches: (word, q) => keys.any(
              (k) => '${word[k] ?? ''}'.toLowerCase().contains(q),
            ),
            itemBuilder: (context, word) {
              final title = keys.isNotEmpty ? '${word[keys.first] ?? ''}' : '(kata)';
              final subtitle = keys.length > 1 ? '${word[keys[1]] ?? ''}' : '';
              return AdminCard(
                onTap: () =>
                    _openForm(context, ref, keys: keys, existing: word),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title.isEmpty ? '(kosong)' : title,
                            style: AppTypography.body.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              style: AppTypography.bodySm.copyWith(
                                color: context.colors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.danger),
                      onPressed: () async {
                        final ok = await _confirmDelete(context, title);
                        if (ok != true) return;
                        await AdminService.deleteWord(word['id']);
                        await _refresh(ref);
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, String title) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kata?'),
        content: Text('"$title" akan dihapus permanen.'),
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

class _WordForm extends StatefulWidget {
  final List<String> keys;
  final Map<String, dynamic>? existing;

  const _WordForm({required this.keys, this.existing});

  @override
  State<_WordForm> createState() => _WordFormState();
}

class _WordFormState extends State<_WordForm> {
  late final Map<String, TextEditingController> _controllers;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final k in widget.keys)
        k: TextEditingController(
          text: widget.existing?[k]?.toString() ?? '',
        ),
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final data = <String, dynamic>{
      for (final entry in _controllers.entries)
        entry.key: entry.value.text.trim(),
    };
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await AdminService.updateWord(widget.existing!['id'], data);
      } else {
        await AdminService.addWord(data);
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
              _isEdit ? 'Edit Kata' : 'Tambah Kata',
              style: AppTypography.titleLg,
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final k in widget.keys) ...[
              Text(
                _labelOf(k),
                style: AppTypography.bodySm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _controllers[k],
                decoration: InputDecoration(
                  filled: true,
                  fillColor: context.colors.surfaceMuted,
                  border: const OutlineInputBorder(),
                  hintText: _labelOf(k),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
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

  String _labelOf(String key) {
    final spaced = key.replaceAll('_', ' ');
    return spaced.isEmpty
        ? key
        : spaced[0].toUpperCase() + spaced.substring(1);
  }
}
