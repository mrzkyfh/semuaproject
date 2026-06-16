import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    locale: AppConstants.currencyLocale,
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );
  
  /// Format number to Rupiah currency
  /// Example: 10000 -> Rp 10.000
  static String format(num value) {
    return _formatter.format(value);
  }
  
  /// Format number to Rupiah currency without symbol
  /// Example: 10000 -> 10.000
  static String formatWithoutSymbol(num value) {
    final formatted = _formatter.format(value);
    return formatted.replaceAll(AppConstants.currencySymbol, '').trim();
  }
  
  /// Parse Rupiah string to number
  /// Example: "Rp 10.000" -> 10000
  static double parse(String value) {
    final cleaned = value
        .replaceAll(AppConstants.currencySymbol, '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    return double.tryParse(cleaned) ?? 0;
  }
  
  /// Format with compact notation
  /// Example: 1000000 -> Rp 1jt
  static String formatCompact(num value) {
    if (value >= 1000000000) {
      return '${AppConstants.currencySymbol} ${(value / 1000000000).toStringAsFixed(1)}M';
    } else if (value >= 1000000) {
      return '${AppConstants.currencySymbol} ${(value / 1000000).toStringAsFixed(1)}jt';
    } else if (value >= 1000) {
      return '${AppConstants.currencySymbol} ${(value / 1000).toStringAsFixed(1)}rb';
    }
    return format(value);
  }
}
