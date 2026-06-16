import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class DateFormatter {
  static final DateFormat _dateFormat = DateFormat(AppConstants.dateFormat, 'id_ID');
  static final DateFormat _timeFormat = DateFormat(AppConstants.timeFormat, 'id_ID');
  static final DateFormat _dateTimeFormat = DateFormat(AppConstants.dateTimeFormat, 'id_ID');
  
  /// Format DateTime to date string
  /// Example: 2024-01-15 -> 15 Jan 2024
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }
  
  /// Format DateTime to time string
  /// Example: 14:30:00 -> 14:30
  static String formatTime(DateTime date) {
    return _timeFormat.format(date);
  }
  
  /// Format DateTime to date and time string
  /// Example: 2024-01-15 14:30:00 -> 15 Jan 2024 14:30
  static String formatDateTime(DateTime date) {
    return _dateTimeFormat.format(date);
  }
  
  /// Format DateTime to relative time
  /// Example: 2 minutes ago, 1 hour ago, yesterday
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inSeconds < 60) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inDays == 1) {
      return 'Kemarin';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks minggu yang lalu';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months bulan yang lalu';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years tahun yang lalu';
    }
  }
  
  /// Parse ISO string to DateTime
  static DateTime? parseIso(String? isoString) {
    if (isoString == null || isoString.isEmpty) return null;
    return DateTime.tryParse(isoString);
  }
  
  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }
  
  /// Check if date is yesterday
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year && 
           date.month == yesterday.month && 
           date.day == yesterday.day;
  }
  
  /// Get start of day
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
  
  /// Get end of day
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }
}
