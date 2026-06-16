import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../models/transaction.dart';

class BluetoothService {
  static Future<List<BluetoothDevice>> scanForPrinters() async {
    try {
      final devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      
      // Filter for printer devices
      final printerDevices = devices.where((device) {
        final name = device.name?.toLowerCase() ?? '';
        return name.contains('printer') || 
               name.contains('pos') || 
               name.contains('thermal') ||
               name.contains('epson') ||
               name.contains('citizen');
      }).toList();
      
      return printerDevices;
    } catch (e) {
      print('Error scanning for printers: $e');
      return [];
    }
  }

  static Future<bool> connectToPrinter(BluetoothDevice device) async {
    try {
      await FlutterBluetoothSerial.instance.connect(device);
      return true;
    } catch (e) {
      print('Error connecting to printer: $e');
      return false;
    }
  }

  static Future<void> disconnect() async {
    try {
      await FlutterBluetoothSerial.instance.disconnect();
    } catch (e) {
      print('Error disconnecting: $e');
    }
  }

  static Future<bool> printReceipt({
    required List<Map<String, dynamic>> items,
    required double total,
    required String paymentMethod,
    required DateTime dateTime,
  }) async {
    try {
      final commands = _generateReceiptCommands(
        items: items,
        total: total,
        paymentMethod: paymentMethod,
        dateTime: dateTime,
      );
      
      await FlutterBluetoothSerial.instance.writeBytes(Uint8List.fromList(commands));
      return true;
    } catch (e) {
      print('Error printing receipt: $e');
      return false;
    }
  }

  static Future<bool> printTransactionReceipt(Transaction transaction) async {
    try {
      // Convert transaction to receipt format
      final items = <Map<String, dynamic>>[];
      
      for (final item in transaction.items) {
        items.add({
          'name': item.productName,
          'qty': item.quantity,
          'price': item.price,
          'total': item.subtotal,
        });
      }

      return printReceipt(
        items: items,
        total: transaction.total,
        paymentMethod: transaction.paymentMethod ?? 'tunai',
        dateTime: transaction.createdAt ?? DateTime.now(),
      );
    } catch (e) {
      print('Error printing transaction receipt: $e');
      return false;
    }
  }

  static List<int> _generateReceiptCommands({
    required List<Map<String, dynamic>> items,
    required double total,
    required String paymentMethod,
    required DateTime dateTime,
  }) {
    final commands = <int>[];
    
    // Initialize printer
    commands.addAll([0x1B, 0x40]); // ESC @
    
    // Header
    commands.addAll(_centerText('=== STRUK PEMBAYARAN ==='));
    commands.add(0x0A); // Line feed
    
    // Transaction details
    for (final item in items) {
      commands.addAll(_textToCommands('${item['name']}'));
      commands.add(0x09); // Tab
      commands.addAll(_textToCommands('${item['qty']} x ${_formatCurrency(item['price'])}'));
      commands.add(0x09); // Tab
      commands.addAll(_textToCommands('${_formatCurrency(item['total'])}'));
      commands.add(0x0A); // Line feed
    }
    
    // Separator
    commands.add(0x0A); // Line feed
    commands.addAll(_centerText('-------------------------------'));
    commands.add(0x0A); // Line feed
    
    // Total
    commands.addAll(_textToCommands('TOTAL: ${_formatCurrency(total)}'));
    commands.add(0x0A); // Line feed
    
    // Payment method
    commands.addAll(_textToCommands('Metode: $paymentMethod'));
    commands.add(0x0A); // Line feed
    
    // Footer
    commands.add(0x0A); // Line feed
    commands.addAll(_centerText('Terima Kasih'));
    commands.add(0x0A); // Line feed
    commands.addAll(_centerText('${_formatDateTime(dateTime)}'));
    commands.addAll([0x0A, 0x0A, 0x0A]); // Multiple line feeds
    
    // Cut paper
    commands.addAll([0x1D, 0x56, 0x00]); // GS V 0 (paper cut)
    
    return commands;
  }

  static List<int> _centerText(String text) {
    final screenWidth = 32; // Typical thermal printer width
    final padding = (screenWidth - text.length) ~/ 2;
    final centeredText = ' ' * padding + text + ' ' * padding;
    return _textToCommands(centeredText);
  }

  static List<int> _addText(String text) {
    return _textToCommands(text + '\n'); // Add line feed
  }

  static List<int> _textToCommands(String text) {
    return text.codeUnits;
  }

  static String _formatCurrency(dynamic amount) {
    if (amount is num) {
      return 'Rp ${amount.toStringAsFixed(2)}';
    }
    return 'Rp $amount';
  }

  static String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
