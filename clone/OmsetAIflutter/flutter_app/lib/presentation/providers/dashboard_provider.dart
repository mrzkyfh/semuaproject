import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/dashboard_data.dart';
import '../../data/datasources/remote/api_service.dart';
import '../../data/local/hive_service.dart';
import 'connectivity_provider.dart';

class DashboardState {
  final DashboardData? data;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;

  DashboardState({
    this.data,
    required this.isLoading,
    this.error,
    this.lastUpdated,
  });

  DashboardState copyWith({
    DashboardData? data,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
  }) {
    return DashboardState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final ApiService _apiService;
  final Ref _ref;

  DashboardNotifier(this._apiService, this._ref)
      : super(DashboardState(isLoading: false)) {
    loadDashboard();
  }

  Future<void> loadDashboard({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final isOnline = _ref.read(connectivityProvider);

      if (isOnline || forceRefresh) {
        // Fetch from API
        final data = await _apiService.getDashboard();

        // Cache dashboard data
        await HiveService.saveDashboardCache(data.toJson());

        state = DashboardState(
          data: data,
          isLoading: false,
          lastUpdated: DateTime.now(),
        );
      } else {
        // Load from cache
        final cachedData = HiveService.getDashboardCache();
        final cacheTime = HiveService.getDashboardCacheTime();

        if (cachedData != null) {
          final data = DashboardData.fromJson(cachedData);
          state = DashboardState(
            data: data,
            isLoading: false,
            lastUpdated: cacheTime,
          );
        } else {
          state = state.copyWith(
            isLoading: false,
            error: 'Tidak ada data cache tersedia',
          );
        }
      }
    } catch (e) {
      // Try to load from cache on error
      try {
        final cachedData = HiveService.getDashboardCache();
        final cacheTime = HiveService.getDashboardCacheTime();

        if (cachedData != null) {
          final data = DashboardData.fromJson(cachedData);
          state = DashboardState(
            data: data,
            isLoading: false,
            error: 'Menggunakan data cache: ${e.toString()}',
            lastUpdated: cacheTime,
          );
        } else {
          state = state.copyWith(
            isLoading: false,
            error: 'Gagal memuat dashboard: ${e.toString()}',
          );
        }
      } catch (cacheError) {
        state = state.copyWith(
          isLoading: false,
          error: 'Gagal memuat dashboard: ${e.toString()}',
        );
      }
    }
  }

  Future<void> refresh() async {
    await loadDashboard(forceRefresh: true);
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return DashboardNotifier(apiService, ref);
});
