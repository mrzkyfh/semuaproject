import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────

enum PrinterConnectionType { bluetooth, network }

// Re-export PaperSize from esc_pos_utils_plus
// PaperSize.mm58 and PaperSize.mm80 are used directly

// ─── Printer Config ───────────────────────────────────────────────────────────

class PrinterConfig {
  final PrinterConnectionType connectionType;
  final String? bluetoothAddress;
  final String? bluetoothName;
  final String? networkIp;
  final int networkPort;
  final PaperSize paperSize;
  final String storeName;
  final String? storeAddress;
  final String? storePhone;
  final bool printFooter;
  final String footerText;

  const PrinterConfig({
    this.connectionType = PrinterConnectionType.network,
    this.bluetoothAddress,
    this.bluetoothName,
    this.networkIp,
    this.networkPort = 9100,
    this.paperSize = PaperSize.mm80,
    this.storeName = 'OmzetAI Store',
    this.storeAddress,
    this.storePhone,
    this.printFooter = true,
    this.footerText = 'Terima kasih telah berbelanja!',
  });

  bool get isConfigured {
    if (connectionType == PrinterConnectionType.network) {
      return networkIp != null && networkIp!.isNotEmpty;
    }
    return bluetoothAddress != null && bluetoothAddress!.isNotEmpty;
  }

  PrinterConfig copyWith({
    PrinterConnectionType? connectionType,
    String? bluetoothAddress,
    String? bluetoothName,
    String? networkIp,
    int? networkPort,
    PaperSize? paperSize,
    String? storeName,
    String? storeAddress,
    String? storePhone,
    bool? printFooter,
    String? footerText,
  }) {
    return PrinterConfig(
      connectionType: connectionType ?? this.connectionType,
      bluetoothAddress: bluetoothAddress ?? this.bluetoothAddress,
      bluetoothName: bluetoothName ?? this.bluetoothName,
      networkIp: networkIp ?? this.networkIp,
      networkPort: networkPort ?? this.networkPort,
      paperSize: paperSize ?? this.paperSize,
      storeName: storeName ?? this.storeName,
      storeAddress: storeAddress ?? this.storeAddress,
      storePhone: storePhone ?? this.storePhone,
      printFooter: printFooter ?? this.printFooter,
      footerText: footerText ?? this.footerText,
    );
  }

  Map<String, dynamic> toJson() => {
        'connectionType': connectionType.index,
        'bluetoothAddress': bluetoothAddress,
        'bluetoothName': bluetoothName,
        'networkIp': networkIp,
        'networkPort': networkPort,
        'paperSize': paperSize == PaperSize.mm58 ? 0 : 1,
        'storeName': storeName,
        'storeAddress': storeAddress,
        'storePhone': storePhone,
        'printFooter': printFooter,
        'footerText': footerText,
      };

  factory PrinterConfig.fromJson(Map<String, dynamic> json) => PrinterConfig(
        connectionType:
            PrinterConnectionType.values[json['connectionType'] as int? ?? 1],
        bluetoothAddress: json['bluetoothAddress'] as String?,
        bluetoothName: json['bluetoothName'] as String?,
        networkIp: json['networkIp'] as String?,
        networkPort: json['networkPort'] as int? ?? 9100,
        paperSize: (json['paperSize'] as int? ?? 1) == 0
            ? PaperSize.mm58
            : PaperSize.mm80,
        storeName: json['storeName'] as String? ?? 'OmzetAI Store',
        storeAddress: json['storeAddress'] as String?,
        storePhone: json['storePhone'] as String?,
        printFooter: json['printFooter'] as bool? ?? true,
        footerText:
            json['footerText'] as String? ?? 'Terima kasih telah berbelanja!',
      );
}

// ─── Receipt Data ─────────────────────────────────────────────────────────────

class ReceiptItem {
  final String name;
  final int qty;
  final double price;
  final double subtotal;

  const ReceiptItem({
    required this.name,
    required this.qty,
    required this.price,
    required this.subtotal,
  });
}

class ReceiptData {
  final String transactionId;
  final DateTime dateTime;
  final List<ReceiptItem> items;
  final double subtotal;
  final double discount;
  final String? promoCode;
  final double tax;
  final double taxRate;
  final double total;
  final String paymentMethod;
  final double? cashReceived;
  final double? change;
  final String? customerName;
  final String cashierName;

  const ReceiptData({
    required this.transactionId,
    required this.dateTime,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.promoCode,
    required this.tax,
    required this.taxRate,
    required this.total,
    required this.paymentMethod,
    this.cashReceived,
    this.change,
    this.customerName,
    this.cashierName = 'Kasir',
  });
}

// ─── Printer Service ──────────────────────────────────────────────────────────

class PrinterService {
  /// Generate ESC/POS bytes for a receipt
  static Future<List<int>> generateReceipt({
    required ReceiptData receipt,
    required PrinterConfig config,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(config.paperSize, profile);
    var bytes = <int>[];

    // ── Store Header ──────────────────────────────────────────────────────────
    bytes += generator.setGlobalCodeTable('CP1252');
    bytes += generator.text(
      config.storeName,
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );

    if (config.storeAddress != null && config.storeAddress!.isNotEmpty) {
      bytes += generator.text(
        config.storeAddress!,
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    if (config.storePhone != null && config.storePhone!.isNotEmpty) {
      bytes += generator.text(
        'Telp: ${config.storePhone}',
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    bytes += generator.hr();

    // ── Transaction Info ──────────────────────────────────────────────────────
    bytes += generator.row([
      PosColumn(text: 'No:', width: 4),
      PosColumn(
        text: receipt.transactionId.length >= 8
            ? receipt.transactionId.substring(0, 8).toUpperCase()
            : receipt.transactionId.toUpperCase(),
        width: 8,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Tanggal:', width: 4),
      PosColumn(
        text: _formatDate(receipt.dateTime),
        width: 8,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Waktu:', width: 4),
      PosColumn(
        text: _formatTime(receipt.dateTime),
        width: 8,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Kasir:', width: 4),
      PosColumn(
        text: receipt.cashierName,
        width: 8,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    if (receipt.customerName != null && receipt.customerName!.isNotEmpty) {
      bytes += generator.row([
        PosColumn(text: 'Customer:', width: 4),
        PosColumn(
          text: receipt.customerName!,
          width: 8,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    bytes += generator.hr();

    // ── Items ─────────────────────────────────────────────────────────────────
    for (final item in receipt.items) {
      final maxLen = config.paperSize == PaperSize.mm58 ? 20 : 28;
      final name = item.name.length > maxLen
          ? '${item.name.substring(0, maxLen - 2)}..'
          : item.name;

      bytes += generator.text(name);
      bytes += generator.row([
        PosColumn(
          text: '  ${item.qty} x ${_formatAmount(item.price)}',
          width: 8,
        ),
        PosColumn(
          text: _formatAmount(item.subtotal),
          width: 4,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    bytes += generator.hr();

    // ── Totals ────────────────────────────────────────────────────────────────
    bytes += generator.row([
      PosColumn(text: 'Subtotal', width: 6),
      PosColumn(
        text: _formatAmount(receipt.subtotal),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    if (receipt.discount > 0) {
      final discLabel = receipt.promoCode != null
          ? 'Diskon (${receipt.promoCode})'
          : 'Diskon';
      bytes += generator.row([
        PosColumn(text: discLabel, width: 6),
        PosColumn(
          text: '- ${_formatAmount(receipt.discount)}',
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    final taxLabel =
        'Pajak (${receipt.taxRate % 1 == 0 ? receipt.taxRate.toInt() : receipt.taxRate}%)';
    bytes += generator.row([
      PosColumn(text: taxLabel, width: 6),
      PosColumn(
        text: _formatAmount(receipt.tax),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    bytes += generator.hr(ch: '=');

    bytes += generator.row([
      PosColumn(
        text: 'TOTAL',
        width: 6,
        styles: const PosStyles(
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size1,
        ),
      ),
      PosColumn(
        text: _formatAmount(receipt.total),
        width: 6,
        styles: const PosStyles(
          bold: true,
          align: PosAlign.right,
          height: PosTextSize.size2,
          width: PosTextSize.size1,
        ),
      ),
    ]);

    bytes += generator.hr();

    // ── Payment ───────────────────────────────────────────────────────────────
    final methodLabel = _getPaymentLabel(receipt.paymentMethod);
    bytes += generator.row([
      PosColumn(text: 'Bayar ($methodLabel)', width: 6),
      PosColumn(
        text: receipt.cashReceived != null
            ? _formatAmount(receipt.cashReceived!)
            : _formatAmount(receipt.total),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    if (receipt.change != null && receipt.change! > 0) {
      bytes += generator.row([
        PosColumn(text: 'Kembali', width: 6),
        PosColumn(
          text: _formatAmount(receipt.change!),
          width: 6,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]);
    }

    bytes += generator.hr();

    // ── Footer ────────────────────────────────────────────────────────────────
    if (config.printFooter) {
      bytes += generator.feed(1);
      bytes += generator.text(
        config.footerText,
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    bytes += generator.text(
      'Powered by OmzetAI',
      styles: const PosStyles(align: PosAlign.center),
    );

    bytes += generator.feed(3);
    bytes += generator.cut();

    return bytes;
  }

  /// Print via Network (TCP/IP) - works on Android/iOS
  static Future<void> printViaNetwork({
    required String ip,
    required int port,
    required List<int> bytes,
  }) async {
    if (kIsWeb) throw UnsupportedError('Network printing not supported on web');
    final socket = await Socket.connect(ip, port,
        timeout: const Duration(seconds: 5));
    socket.add(Uint8List.fromList(bytes));
    await socket.flush();
    await socket.close();
  }

  /// Test connection to network printer
  static Future<bool> testNetworkConnection(String ip, int port) async {
    if (kIsWeb) return false;
    try {
      final socket = await Socket.connect(ip, port,
          timeout: const Duration(seconds: 3));
      await socket.close();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static String _formatAmount(double value) {
    final n = value.round();
    return n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  static String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}';
  }

  static String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }

  static String _getPaymentLabel(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
      case 'tunai':
        return 'Tunai';
      case 'qris':
        return 'QRIS';
      case 'transfer':
        return 'Transfer';
      default:
        return method.toUpperCase();
    }
  }
}

// ─── Printer Config Provider ──────────────────────────────────────────────────

class PrinterConfigNotifier extends StateNotifier<PrinterConfig> {
  PrinterConfigNotifier() : super(const PrinterConfig()) {
    _load();
  }

  static const _key = 'printer_config';

  void _load() {
    try {
      final box = Hive.box('settings_box');
      final saved = box.get(_key);
      if (saved != null && saved is Map) {
        state = PrinterConfig.fromJson(Map<String, dynamic>.from(saved));
      }
    } catch (_) {}
  }

  Future<void> save(PrinterConfig config) async {
    state = config;
    try {
      final box = Hive.box('settings_box');
      await box.put(_key, config.toJson());
    } catch (_) {}
  }
}

final printerConfigProvider =
    StateNotifierProvider<PrinterConfigNotifier, PrinterConfig>((ref) {
  return PrinterConfigNotifier();
});
