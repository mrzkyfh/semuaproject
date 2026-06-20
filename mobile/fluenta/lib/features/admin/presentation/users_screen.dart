import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../data/admin_models.dart';
import '../data/admin_service.dart';
import 'admin_providers.dart';
import 'widgets/admin_widgets.dart';

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(adminUsersProvider);
    ref.invalidate(adminStatsProvider);
  }

  void _showActions(BuildContext context, WidgetRef ref, AdminUserRow user) {
    final selfId = Supabase.instance.client.auth.currentUser?.id;
    final isSelf = user.id == selfId;

    showModalBottomSheet(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.md),
            Text(user.displayName, style: AppTypography.titleMd),
            Text(
              user.email,
              style: AppTypography.bodySm.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: Icon(
                user.isAdmin
                    ? Icons.remove_moderator_rounded
                    : Icons.add_moderator_rounded,
                color: AppColors.primary,
              ),
              title: Text(user.isAdmin ? 'Cabut akses admin' : 'Jadikan admin'),
              enabled: !isSelf,
              subtitle: isSelf
                  ? const Text('Tidak bisa mengubah role sendiri')
                  : null,
              onTap: isSelf
                  ? null
                  : () async {
                      Navigator.pop(ctx);
                      await AdminService.setUserRole(
                        user.id,
                        user.isAdmin ? 'user' : 'admin',
                      );
                      await _refresh(ref);
                    },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger),
              title: const Text('Hapus data user'),
              enabled: !isSelf,
              subtitle: const Text('Progress & profil (akun login tetap ada)'),
              onTap: isSelf
                  ? null
                  : () async {
                      Navigator.pop(ctx);
                      final ok = await _confirmDelete(context, user);
                      if (ok != true) return;
                      await AdminService.deleteUserData(user.id);
                      await _refresh(ref);
                    },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, AdminUserRow user) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus data user?'),
        content: Text(
          'Progress dan profil "${user.displayName}" akan dihapus permanen. '
          'Tindakan ini tidak bisa dibatalkan.',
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersProvider);

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ListView(
        children: [
          const SizedBox(height: 120),
          AdminEmptyState(
            icon: Icons.error_outline_rounded,
            message: 'Gagal memuat user.\n$e',
          ),
        ],
      ),
      data: (users) => AdminPagedList<AdminUserRow>(
        items: users,
        hintText: 'Cari nama atau email...',
        emptyIcon: Icons.people_outline_rounded,
        emptyMessage: 'Tidak ada user yang cocok.',
        onRefresh: () => _refresh(ref),
        matches: (u, q) =>
            u.displayName.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q),
        itemBuilder: (context, u) => _UserTile(
          user: u,
          onTap: () => _showActions(context, ref, u),
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final AdminUserRow user;
  final VoidCallback onTap;

  const _UserTile({required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            child: Text(
              user.displayName.characters.first.toUpperCase(),
              style: AppTypography.titleMd.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  user.email,
                  style: AppTypography.bodySm.copyWith(
                    color: context.colors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (user.isAdmin) _roleBadge(),
          const Icon(Icons.chevron_right_rounded, color: AppColors.borderStrong),
        ],
      ),
    );
  }

  Widget _roleBadge() {
    return Container(
      margin: const EdgeInsets.only(right: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.15),
        borderRadius: AppRadius.brPill,
      ),
      child: Text(
        'ADMIN',
        style: AppTypography.label.copyWith(
          color: AppColors.accent,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
