import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class Product {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String nama;

  @HiveField(2)
  final double harga;

  @HiveField(3)
  final int stok;

  @HiveField(4)
  final String? kategori;

  @HiveField(5)
  final String? barcode;

  @HiveField(6)
  final String? deskripsi;

  @HiveField(7)
  final DateTime? createdAt;

  @HiveField(8)
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.nama,
    required this.harga,
    required this.stok,
    this.kategori,
    this.barcode,
    this.deskripsi,
    this.createdAt,
    this.updatedAt,
  });

  // From JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      harga: (json['harga'] is int)
          ? (json['harga'] as int).toDouble()
          : (json['harga'] as num?)?.toDouble() ?? 0.0,
      stok: (json['stok'] is int)
          ? json['stok'] as int
          : int.tryParse(json['stok']?.toString() ?? '0') ?? 0,
      kategori: json['kategori']?.toString(),
      barcode: json['barcode']?.toString(),
      deskripsi: json['deskripsi']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'harga': harga,
      'stok': stok,
      'kategori': kategori,
      'barcode': barcode,
      'deskripsi': deskripsi,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Copy with
  Product copyWith({
    String? id,
    String? nama,
    double? harga,
    int? stok,
    String? kategori,
    String? barcode,
    String? deskripsi,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      kategori: kategori ?? this.kategori,
      barcode: barcode ?? this.barcode,
      deskripsi: deskripsi ?? this.deskripsi,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Product(id: $id, nama: $nama, harga: $harga, stok: $stok)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
