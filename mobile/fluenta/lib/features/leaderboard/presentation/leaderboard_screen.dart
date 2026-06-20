import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/user_progress_provider.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

final leaderboardProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  return SupabaseService.getLeaderboard();
});

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(leaderboardProvider);
    final currentUserId = ref.watch(currentUserProvider)?.id;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary),
          onPressed: () {
            if (context.canPop()) { context.pop(); } else { context.go('/home'); }
          },
        ),
        title: Text('Papan Peringkat', style: AppTypography.titleLg),
        centerTitle: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(leaderboardProvider),
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ListView(
              children: [
                const SizedBox(height: 120),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Text(
                      'Gagal memuat papan peringkat.\n$e',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            data: (entries) {
              if (entries.isEmpty) {
                return ListView(
                  children: [
                    const SizedBox(height: 120),
                    Center(
                      child: Text(
                        'Belum ada peserta.',
                        style: AppTypography.body.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: entries.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) => _row(
                  context,
                  rank: i + 1,
                  entry: entries[i],
                  isMe: entries[i]['user_id'] == currentUserId,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required int rank,
    required Map<String, dynamic> entry,
    required bool isMe,
  }) {
    final name = (entry['name'] ?? 'Pengguna').toString();
    final xp = (entry['xp'] as num?)?.toInt() ?? 0;
    final level = (entry['level'] as num?)?.toInt() ?? 1;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isMe
            ? AppColors.primary.withValues(alpha: 0.1)
            : context.colors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(
          color: isMe ? AppColors.primary : context.colors.border,
          width: isMe ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: 36, child: Center(child: _rankBadge(context, rank))),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? '$name (kamu)' : name,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Level $level',
                  style: AppTypography.bodySm.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$xp XP',
            style: AppTypography.titleMd.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _rankBadge(BuildContext context, int rank) {
    if (rank <= 3) {
      final color = switch (rank) {
        1 => AppColors.secondary,
        2 => const Color(0xFFB0B7C3),
        _ => AppColors.accent,
      };
      return Icon(Icons.emoji_events_rounded, color: color, size: 28);
    }
    return Text(
      '$rank',
      style: AppTypography.titleMd.copyWith(
        color: context.colors.textSecondary,
      ),
    );
  }
}
