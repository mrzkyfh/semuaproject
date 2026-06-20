import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_typography.dart';
import '../../admin/data/admin_models.dart';
import '../../admin/data/admin_service.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  late Future<_AdminScreenData> _adminDataFuture;

  @override
  void initState() {
    super.initState();
    _adminDataFuture = _loadAdminData();
  }

  Future<_AdminScreenData> _loadAdminData() async {
    final role = await AdminService.currentRole();
    if (role != 'admin') {
      return _AdminScreenData.unauthorized();
    }
    final stats = await AdminService.getStats();
    final users = await AdminService.getUsers();
    return _AdminScreenData.authorized(stats: stats, users: users);
  }

  Future<void> _refresh() async {
    setState(() {
      _adminDataFuture = _loadAdminData();
    });
    await _adminDataFuture;
  }

  Future<void> _toggleUserRole(AdminUserRow user) async {
    final newRole = user.isAdmin ? 'user' : 'admin';
    await AdminService.setUserRole(user.id, newRole);
    await _refresh();
  }

  Future<void> _deleteUser(AdminUserRow user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Pengguna'),
          content: Text(
            'Apakah kamu yakin ingin menghapus data ${user.displayName}?\nAkun auth tidak akan dihapus dari Supabase.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await AdminService.deleteUserData(user.id);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(
          'Panel Admin',
          style: AppTypography.titleLg.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        elevation: 0,
        backgroundColor: context.colors.surface.withValues(alpha: 0.9),
      ),
      body: FutureBuilder<_AdminScreenData>(
        future: _adminDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat data admin. Coba lagi.',
                style: AppTypography.body,
              ),
            );
          }
          final data = snapshot.data;
          if (data == null || !data.isAuthorized) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Akses admin ditolak. Kamu tidak memiliki izin untuk melihat panel ini.',
                  style: AppTypography.body.copyWith(
                    color: context.colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Sistem',
                    style: AppTypography.titleLg,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildStatsRow(data.stats!),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Manajemen Pengguna',
                    style: AppTypography.titleLg,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Ubah role user atau hapus data pengguna dengan aman.',
                    style: AppTypography.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...data.users!.map((user) => _buildUserCard(user)),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatsRow(AdminStats stats) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        _buildStatCard(
          label: 'Total User',
          value: stats.userCount.toString(),
          color: AppColors.primary,
          bgColor: AppColors.primary.withValues(alpha: 0.1),
        ),
        _buildStatCard(
          label: 'Admin',
          value: stats.adminCount.toString(),
          color: AppColors.secondary,
          bgColor: AppColors.secondary.withValues(alpha: 0.12),
        ),
        _buildStatCard(
          label: 'Total Kata',
          value: stats.wordCount.toString(),
          color: AppColors.accent,
          bgColor: AppColors.accent.withValues(alpha: 0.12),
        ),
        _buildStatCard(
          label: 'Level',
          value: stats.levelCount.toString(),
          color: AppColors.success,
          bgColor: AppColors.success.withValues(alpha: 0.12),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.label.copyWith(color: context.colors.textSecondary)),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTypography.titleLg.copyWith(color: color)),
        ],
      ),
    );
  }

  Widget _buildUserCard(AdminUserRow user) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.displayName, style: AppTypography.headline.copyWith(fontSize: 18)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(user.email, style: AppTypography.bodySm.copyWith(color: context.colors.textSecondary)),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: user.isAdmin ? AppColors.secondary.withValues(alpha: 0.12) : AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 8,
                ),
                child: Text(
                  user.role.toUpperCase(),
                  style: AppTypography.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: user.isAdmin ? AppColors.secondary : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _toggleUserRole(user),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: user.isAdmin ? AppColors.warning : AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(user.isAdmin ? 'Set User' : 'Set Admin'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => _deleteUser(user),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Hapus Data'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminScreenData {
  final bool isAuthorized;
  final AdminStats? stats;
  final List<AdminUserRow>? users;

  const _AdminScreenData._({
    required this.isAuthorized,
    this.stats,
    this.users,
  });

  factory _AdminScreenData.unauthorized() => const _AdminScreenData._(isAuthorized: false);

  factory _AdminScreenData.authorized({
    required AdminStats stats,
    required List<AdminUserRow> users,
  }) => _AdminScreenData._(
        isAuthorized: true,
        stats: stats,
        users: users,
      );
}
