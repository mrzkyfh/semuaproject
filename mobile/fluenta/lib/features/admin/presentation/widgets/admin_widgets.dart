import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Kartu putih standar untuk konten admin.
class AdminCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: context.colors.border),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(
      borderRadius: AppRadius.brCard,
      onTap: onTap,
      child: card,
    );
  }
}

/// Kartu statistik pada dashboard.
class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTypography.headline.copyWith(fontSize: 26)),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label.toUpperCase(),
            style: AppTypography.label.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul section dengan tombol aksi opsional.
class AdminSectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AdminSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: AppTypography.titleLg),
        ),
        if (actionLabel != null)
          TextButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(actionLabel!),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          ),
      ],
    );
  }
}

/// Daftar dengan pencarian + paginasi client-side ("muat lebih banyak").
///
/// Memfilter [items] dengan [matches] terhadap query, dan hanya menampilkan
/// [pageSize] item dulu (bisa ditambah). Cocok untuk daftar admin yang tumbuh.
class AdminPagedList<T> extends StatefulWidget {
  final List<T> items;
  final bool Function(T item, String query) matches;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String hintText;
  final String emptyMessage;
  final IconData emptyIcon;
  final Future<void> Function()? onRefresh;
  final int pageSize;
  final EdgeInsetsGeometry padding;

  const AdminPagedList({
    super.key,
    required this.items,
    required this.matches,
    required this.itemBuilder,
    required this.hintText,
    required this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.onRefresh,
    this.pageSize = 20,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  State<AdminPagedList<T>> createState() => _AdminPagedListState<T>();
}

class _AdminPagedListState<T> extends State<AdminPagedList<T>> {
  String _query = '';
  late int _visible = widget.pageSize;

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.items
        : widget.items.where((e) => widget.matches(e, q)).toList();
    final shown = filtered.take(_visible).toList();
    final hasMore = filtered.length > shown.length;

    final list = ListView(
      padding: widget.padding,
      children: [
        TextField(
          onChanged: (v) => setState(() {
            _query = v;
            _visible = widget.pageSize;
          }),
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: context.colors.surface,
            border: OutlineInputBorder(
              borderRadius: AppRadius.brCard,
              borderSide: BorderSide(color: context.colors.border),
            ),
            isDense: true,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (filtered.isEmpty)
          AdminEmptyState(icon: widget.emptyIcon, message: widget.emptyMessage)
        else ...[
          for (final item in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: widget.itemBuilder(context, item),
            ),
          if (hasMore)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: TextButton(
                onPressed: () =>
                    setState(() => _visible += widget.pageSize),
                child: Text('Muat lebih banyak (${filtered.length - shown.length})'),
              ),
            ),
        ],
      ],
    );

    if (widget.onRefresh == null) return list;
    return RefreshIndicator(onRefresh: widget.onRefresh!, child: list);
  }
}

/// Tampilan kosong yang ramah.
class AdminEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const AdminEmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: context.colors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
