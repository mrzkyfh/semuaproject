import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 3)
class Expense {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String kategori;

  @HiveField(3)
  final String deskripsi;

  @HiveField(4)
  final double jumlah;

  @HiveField(5)
  final DateTime tanggal;

  @HiveField(6)
  final String? catatan;

  @HiveField(7)
  final bool isSynced;

  @HiveField(8)
  final String? syncError;

  Expense({
    required this.id,
    required this.userId,
    required this.kategori,
    required this.deskripsi,
    required this.jumlah,
    required this.tanggal,
    this.catatan,
    this.isSynced = false,
    this.syncError,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? 'Lainnya',
      deskripsi: json['deskripsi']?.toString() ?? '',
      jumlah: (json['jumlah'] is int)
          ? (json['jumlah'] as int).toDouble()
          : (json['jumlah'] as num?)?.toDouble() ?? 0.0,
      tanggal: json['tanggal'] != null
          ? DateTime.parse(json['tanggal'])
          : DateTime.now(),
      catatan: json['catatan']?.toString(),
      isSynced: json['is_synced'] as bool? ?? json['isSynced'] as bool? ?? true,
      syncError: json['sync_error']?.toString() ?? json['syncError']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'jumlah': jumlah,
      'tanggal': tanggal.toIso8601String(),
      'catatan': catatan,
      'is_synced': isSynced,
      'sync_error': syncError,
    };
  }

  Expense copyWith({
    String? id,
    String? userId,
    String? kategori,
    String? deskripsi,
    double? jumlah,
    DateTime? tanggal,
    String? catatan,
    bool? isSynced,
    String? syncError,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      kategori: kategori ?? this.kategori,
      deskripsi: deskripsi ?? this.deskripsi,
      jumlah: jumlah ?? this.jumlah,
      tanggal: tanggal ?? this.tanggal,
      catatan: catatan ?? this.catatan,
      isSynced: isSynced ?? this.isSynced,
      syncError: syncError ?? this.syncError,
    );
  }

  @override
  String toString() {
    return 'Expense(id: $id, kategori: $kategori, jumlah: $jumlah)';
  }
}

/// Kategori pengeluaran yang tersedia
class ExpenseKategori {
  static const List<String> all = [
    'Bahan Baku',
    'Gaji Karyawan',
    'Sewa Tempat',
    'Listrik & Air',
    'Transportasi',
    'Peralatan',
    'Marketing',
    'Lainnya',
  ];
}
