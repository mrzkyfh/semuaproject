import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/domain/achievements.dart';
import '../../../../core/models/user_progress_model.dart';
import '../../../../core/providers/user_progress_provider.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_feedback.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final progressAsync = ref.watch(userProgressProvider);

    final displayName =
        user?.userMetadata?['full_name'] as String? ??
        user?.email?.split('@').first ??
        'User';
    final email = user?.email ?? '';
    final initials = _initialsOf(displayName);
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.surface.withValues(alpha: 0.8),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.primary,
          ),
          onPressed: () {
            try {
              if (context.canPop()) {
                context.pop();
              }
            } catch (e) {
              // Ignore pop errors
            }
          },
        ),
        title: Text(
          'Fluenta',
          style: AppTypography.titleLg.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 22,
            color: AppColors.primary,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: AppTypography.bodySm.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Header
            Stack(
              children: [
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                    child: Center(
                      child: Text(
                        initials,
                        style: AppTypography.display.copyWith(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => _showEditProfile(
                      context,
                      ref,
                      displayName,
                      progressAsync.maybeWhen(
                        data: (p) => p.dailyGoalXp,
                        orElse: () => 1000,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.colors.surface,
                          width: 4,
                        ),
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 20,
                        // Dark amber for AA contrast on the yellow badge.
                        color: Color(0xFF6F5900),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              displayName,
              style: AppTypography.display.copyWith(fontSize: 28),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(email, style: AppTypography.bodySm),
            const SizedBox(height: AppSpacing.xxs),
            progressAsync.when(
              loading: () => const SizedBox(height: 20),
              error: (e, s) => const SizedBox.shrink(),
              data: (progress) => Text(
                'Pecinta Bahasa • Level ${progress.level}',
                style: AppTypography.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLanguageTag(
                  'Inggris (Lancar)',
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.1),
                ),
                const SizedBox(width: AppSpacing.xs),
                _buildLanguageTag(
                  'Spanyol (Belajar)',
                  AppColors.accent,
                  AppColors.accent.withValues(alpha: 0.1),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxxl),

            // Statistics Grid
            progressAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => const SizedBox.shrink(),
              data: (progress) => GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.2,
                children: [
                  _buildStatCard(
                    context: context,
                    icon: Icons.menu_book,
                    value: '${progress.totalWordsLearned}',
                    label: 'KATA DIPELAJARI',
                    color: AppColors.primary,
                    bgColor: AppColors.primary.withValues(alpha: 0.1),
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.star,
                    value: '${progress.xp} XP',
                    label: 'TOTAL XP',
                    color: AppColors.secondary,
                    bgColor: AppColors.secondary.withValues(alpha: 0.2),
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.local_fire_department,
                    value: '${progress.streakDays}',
                    label: 'HARI BERUNTUN',
                    color: AppColors.accent,
                    bgColor: AppColors.accent.withValues(alpha: 0.1),
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.emoji_events,
                    value: 'Lv. ${progress.level}',
                    label: progress.levelLabel.toUpperCase(),
                    color: context.colors.textPrimary,
                    bgColor: AppColors.primary.withValues(alpha: 0.1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Pencapaian (achievements)
            progressAsync.maybeWhen(
              data: (progress) => _buildAchievements(context, progress),
              orElse: () => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Papan Peringkat
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: context.colors.border),
              ),
              child: _buildSettingItem(
                context: context,
                icon: Icons.leaderboard_rounded,
                title: 'Papan Peringkat',
                subtitle: 'Lihat peringkat XP-mu vs pelajar lain',
                trailing: Icon(
                  Icons.chevron_right,
                  color: context.colors.textSecondary,
                ),
                onTap: () => context.push('/leaderboard'),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Pengaturan Aplikasi
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pengaturan Aplikasi',
                style: AppTypography.titleLg.copyWith(fontSize: 22),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: context.colors.border),
              ),
              child: Column(
                children: [
                  _buildSettingItem(
                    context: context,
                    icon: Icons.notifications,
                    title: 'Pengingat & Notifikasi',
                    subtitle: 'Target harian dan pengingat belajar',
                    trailing: Icon(
                      Icons.chevron_right,
                      color: context.colors.textSecondary,
                    ),
                    onTap: () => _showReminderSettings(context),
                  ),
                  Divider(height: 1, color: context.colors.surfaceMuted),
                  _buildSettingItem(
                    context: context,
                    icon: Icons.dark_mode,
                    title: 'Tampilan & Tema',
                    subtitle: 'Mode Terang, Gelap, atau Sistem',
                    trailing: Switch(
                      value: Theme.of(context).brightness == Brightness.dark,
                      onChanged: (v) =>
                          ref.read(themeModeProvider.notifier).toggleDark(v),
                      activeThumbColor: context.colors.surface,
                      activeTrackColor: AppColors.primary,
                    ),
                  ),
                  Divider(height: 1, color: context.colors.surfaceMuted),
                  _buildSettingItem(
                    context: context,
                    icon: Icons.translate,
                    title: 'Bahasa Target',
                    subtitle: 'Ubah fokus belajarmu',
                    trailing: Icon(
                      Icons.chevron_right,
                      color: context.colors.textSecondary,
                    ),
                    onTap: () => AppFeedback.comingSoon(
                      context,
                      'Pilihan bahasa target',
                    ),
                  ),
                  Divider(height: 1, color: context.colors.surfaceMuted),
                  _buildSettingItem(
                    context: context,
                    icon: Icons.verified_user,
                    title: 'Privasi Akun',
                    subtitle: 'Visibilitas profil dan data',
                    trailing: Icon(
                      Icons.chevron_right,
                      color: context.colors.textSecondary,
                    ),
                    onTap: () =>
                        AppFeedback.comingSoon(context, 'Pengaturan privasi'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Sign Out Button
            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: AppRadius.brCard,
                border: Border.all(color: context.colors.border, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: InkWell(
                onTap: () async {
                  await ref
                      .read(userProgressControllerProvider.notifier)
                      .resetDailyXp();
                  await Supabase.instance.client.auth.signOut();
                  if (context.mounted) context.go('/login');
                },
                borderRadius: AppRadius.brCard,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout, color: AppColors.danger),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Keluar',
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 80), // Padding for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageTag(String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: textColor.withValues(alpha: 0.2)),
      ),
      child: Text(label, style: AppTypography.label.copyWith(color: textColor)),
    );
  }

  /// Inisial dari nama tampilan untuk avatar default (maks 2 huruf).
  String _initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((w) => w[0].toUpperCase()).join();
  }

  /// Dialog edit profil: ubah nama tampilan & target XP harian.
  Future<void> _showEditProfile(
    BuildContext context,
    WidgetRef ref,
    String currentName,
    int currentGoal,
  ) async {
    final nameController = TextEditingController(text: currentName);
    final goalController = TextEditingController(text: '$currentGoal');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nama Tampilan'),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Target XP Harian'),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: goalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved != true) return;

    final newName = nameController.text.trim();
    final newGoal = int.tryParse(goalController.text.trim()) ?? currentGoal;

    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (newName.isNotEmpty) {
        await client.auth.updateUser(
          UserAttributes(data: {'full_name': newName}),
        );
      }
      if (user != null && newGoal > 0 && newGoal != currentGoal) {
        await SupabaseService.updateUserProgress(user.id, {
          'daily_goal_xp': newGoal,
        });
      }
      ref.invalidate(currentUserProvider);
      if (context.mounted) {
        AppFeedback.success(context, 'Profil diperbarui');
      }
    } catch (e) {
      if (context.mounted) {
        AppFeedback.error(context, 'Gagal memperbarui profil: $e');
      }
    }
  }

  /// Section pencapaian + indikator streak freeze.
  Widget _buildAchievements(BuildContext context, UserProgressModel progress) {
    final achievements = computeAchievements(progress);
    final unlockedCount = achievements.where((a) => a.unlocked).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Pencapaian',
                style: AppTypography.titleLg.copyWith(fontSize: 22),
              ),
            ),
            Text(
              '$unlockedCount/${achievements.length}',
              style: AppTypography.bodySm.copyWith(
                color: context.colors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // Indikator streak freeze.
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: AppRadius.brMd,
          ),
          child: Row(
            children: [
              const Icon(Icons.ac_unit_rounded, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Streak freeze: ${progress.streakFreezes} '
                  '(otomatis menyelamatkan streak bila bolong 1 hari)',
                  style: AppTypography.bodySm,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 2.6,
          children: achievements.map(_buildAchievementCard).toList(),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(Achievement a) {
    final icon = switch (a.tier) {
      AchievementTier.streak => Icons.local_fire_department_rounded,
      AchievementTier.xp => Icons.star_rounded,
      AchievementTier.level => Icons.emoji_events_rounded,
      AchievementTier.words => Icons.menu_book_rounded,
    };
    return Builder(
      builder: (context) {
        final color = a.unlocked ? AppColors.primary : context.colors.textSecondary;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: a.unlocked
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : context.colors.border,
            ),
          ),
          child: Row(
            children: [
              Opacity(
                opacity: a.unlocked ? 1.0 : 0.4,
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title,
                      style: AppTypography.label.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.colors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      a.unlocked
                          ? 'Terbuka'
                          : '${a.current}/${a.target}',
                      style: AppTypography.label.copyWith(
                        color: a.unlocked ? AppColors.success : color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Pengaturan pengingat belajar harian (local notification).
  Future<void> _showReminderSettings(BuildContext context) async {
    final service = NotificationService.instance;
    bool enabled = await service.isEnabled();
    final time = await service.reminderTime();
    TimeOfDay selected = TimeOfDay(hour: time.hour, minute: time.minute);
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pengingat Belajar', style: AppTypography.titleLg),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Dapatkan notifikasi harian agar streak-mu tetap terjaga.',
                  style: AppTypography.bodySm.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aktifkan pengingat harian'),
                  value: enabled,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) async {
                    if (v) {
                      final ok = await service.enableReminder(
                        selected.hour,
                        selected.minute,
                      );
                      if (!ok) {
                        if (ctx.mounted) {
                          AppFeedback.error(
                            ctx,
                            'Izin notifikasi ditolak. Aktifkan dari pengaturan perangkat.',
                          );
                        }
                        return;
                      }
                    } else {
                      await service.disableReminder();
                    }
                    setSheet(() => enabled = v);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  enabled: enabled,
                  leading: const Icon(Icons.schedule, color: AppColors.primary),
                  title: const Text('Waktu pengingat'),
                  trailing: Text(
                    selected.format(ctx),
                    style: AppTypography.titleMd,
                  ),
                  onTap: enabled
                      ? () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: selected,
                          );
                          if (picked != null) {
                            await service.enableReminder(
                              picked.hour,
                              picked.minute,
                            );
                            setSheet(() => selected = picked);
                          }
                        }
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTypography.titleLg.copyWith(fontSize: 22, color: color),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: AppTypography.label.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodySm.copyWith(
                      color: context.colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(subtitle, style: AppTypography.label),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
