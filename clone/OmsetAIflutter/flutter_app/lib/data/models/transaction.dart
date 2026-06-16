import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class Transaction {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final double total;

  @HiveField(3)
  final String paymentMethod;

  @HiveField(4)
  final List<TransactionItem> items;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final String? notes;

  @HiveField(7)
  final bool isSynced;

  @HiveField(8)
  final String? syncError;

  @HiveField(9)
  final bool isVoid;

  @HiveField(10)
  final String? voidReason;

  Transaction({
    required this.id,
    required this.userId,
    required this.total,
    required this.paymentMethod,
    required this.items,
    required this.createdAt,
    this.notes,
    this.isSynced = false,
    this.syncError,
    this.isVoid = false,
    this.voidReason,
  });

  // From JSON - supports backend format
  factory Transaction.fromJson(Map<String, dynamic> json) {
    // Backend uses metode_bayar, Flutter model uses paymentMethod
    final paymentMethod = json['payment_method']?.toString() 
        ?? json['metode_bayar']?.toString() 
        ?? 'cash';

    // Backend transactions may not have items array
    List<TransactionItem> items = [];
    if (json['items'] != null && json['items'] is List) {
      items = (json['items'] as List)
          .map((item) => TransactionItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return Transaction(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      total: (json['total'] is int)
          ? (json['total'] as int).toDouble()
          : (json['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: paymentMethod,
      items: items,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      notes: json['notes']?.toString(),
      isSynced: json['status'] == 'paid' || (json['is_synced'] as bool? ?? true),
      syncError: json['sync_error']?.toString(),
      isVoid: json['status'] == 'void' || (json['is_void'] as bool? ?? false),
      voidReason: json['void_reason']?.toString(),
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'total': total,
      'payment_method': paymentMethod,
      'items': items.map((item) => item.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'notes': notes,
      'is_synced': isSynced,
      'sync_error': syncError,
      'is_void': isVoid,
      'void_reason': voidReason,
    };
  }

  Transaction copyWith({
    String? id,
    String? userId,
    double? total,
    String? paymentMethod,
    List<TransactionItem>? items,
    DateTime? createdAt,
    String? notes,
    bool? isSynced,
    String? syncError,
    bool? isVoid,
    String? voidReason,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      total: total ?? this.total,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
      isSynced: isSynced ?? this.isSynced,
      syncError: syncError ?? this.syncError,
      isVoid: isVoid ?? this.isVoid,
      voidReason: voidReason ?? this.voidReason,
    );
  }

  @override
  String toString() {
    return 'Transaction(id: $id, total: $total, items: ${items.length}, synced: $isSynced)';
  }
}

@HiveType(typeId: 2)
class TransactionItem {
  @HiveField(0)
  final String productId;

  @HiveField(1)
  final String productName;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final int quantity;

  @HiveField(4)
  final double subtotal;

  TransactionItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subtotal,
  });

  // From JSON
  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? '',
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] is int)
          ? json['quantity'] as int
          : int.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      subtotal: (json['subtotal'] is int)
          ? (json['subtotal'] as int).toDouble()
          : (json['subtotal'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }

  @override
  String toString() {
    return 'TransactionItem(product: $productName, qty: $quantity, subtotal: $subtotal)';
  }
}
