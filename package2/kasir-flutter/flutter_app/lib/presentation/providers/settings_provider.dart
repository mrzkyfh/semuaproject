import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/hive_service.dart';

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _load();
  }

  static const String _taxKey = 'tax_rate';

  void _load() {
    try {
      final box = HiveService.getSettingsBox();
      final savedTax = box.get(_taxKey, defaultValue: 8.0);
      final rate = savedTax is int ? savedTax.toDouble() : (savedTax as num).toDouble();
      state = state.copyWith(taxRate: rate);
    } catch (_) {
      state = state.copyWith(taxRate: 8.0);
    }
  }

  Future<void> setTaxRate(double rate) async {
    try {
      final box = HiveService.getSettingsBox();
      await box.put(_taxKey, rate);
      state = state.copyWith(taxRate: rate);
    } catch (_) {}
  }

  void reload() => _load();
}

class SettingsState {
  final double taxRate;

  const SettingsState({this.taxRate = 8.0});

  SettingsState copyWith({double? taxRate}) =>
      SettingsState(taxRate: taxRate ?? this.taxRate);
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
