import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:riverpod/riverpod.dart';

class BluetoothState {
  final List<BluetoothDevice> availableDevices;
  final BluetoothDevice? connectedDevice;
  final bool isScanning;
  final bool isConnected;
  final String? error;

  const BluetoothState({
    required this.availableDevices,
    this.connectedDevice,
    required this.isScanning,
    required this.isConnected,
    this.error,
  });

  BluetoothState copyWith({
    List<BluetoothDevice>? availableDevices,
    BluetoothDevice? connectedDevice,
    bool? isScanning,
    bool? isConnected,
    String? error,
  }) {
    return BluetoothState(
      availableDevices: availableDevices ?? this.availableDevices,
      connectedDevice: connectedDevice ?? this.connectedDevice,
      isScanning: isScanning ?? this.isScanning,
      isConnected: isConnected ?? this.isConnected,
      error: error ?? this.error,
    );
  }
}

class BluetoothNotifier extends StateNotifier<BluetoothState> {
  BluetoothNotifier() : super(const BluetoothState(
    availableDevices: [],
    isScanning: false,
    isConnected: false,
  ));

  Future<void> startScan() async {
    state = state.copyWith(isScanning: true, error: null);
    
    try {
      final devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      
      // Filter for printer devices (typically have specific names or services)
      final printerDevices = devices.where((device) {
        final name = device.name?.toLowerCase() ?? '';
        return name.contains('printer') || 
               name.contains('pos') || 
               name.contains('thermal') ||
               false; // device.address check removed
      }).toList();
      
      state = state.copyWith(
        availableDevices: printerDevices,
        isScanning: false,
      );
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        error: 'Gagal memindai perangkat Bluetooth: ${e.toString()}',
      );
    }
  }

  Future<bool> connectToDevice(BluetoothDevice device) async {
    try {
      state = state.copyWith(isScanning: true, error: null);
      
      await FlutterBluetoothSerial.instance.connect(device);
      
      state = state.copyWith(
        connectedDevice: device,
        isConnected: true,
        isScanning: false,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        error: 'Gagal terhubung ke printer: ${e.toString()}',
      );
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await FlutterBluetoothSerial.instance.disconnect();
      state = state.copyWith(
        connectedDevice: null,
        isConnected: false,
        error: null,
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Gagal memutus koneksi: ${e.toString()}',
      );
    }
  }

  Future<bool> printReceipt(Map<String, dynamic> receiptData) async {
    if (!state.isConnected || state.connectedDevice == null) {
      state = state.copyWith(error: 'Tidak ada printer yang terhubung');
      return false;
    }

    try {
      // Generate ESC/POS commands for thermal printer
      final receiptCommands = _generateReceiptCommands(receiptData);
      
      // Send commands to printer
      await FlutterBluetoothSerial.instance.writeBytes(Uint8List.fromList(receiptCommands));
      
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Gagal mencetak struk: ${e.toString()}');
      return false;
    }
  }

  List<int> _generateReceiptCommands(Map<String, dynamic> receiptData) {
    final commands = <int>[];
    
    // Initialize printer
    commands.addAll([0x1B, 0x40]); // ESC @
    
    // Add receipt content (simplified thermal printer commands)
    commands.addAll(_generateReceiptText(receiptData));
    
    // Cut paper
    commands.addAll([0x1D, 0x56, 0x00]); // GS V 0 (paper cut)
    
    return commands;
  }

  List<int> _generateReceiptText(Map<String, dynamic> receiptData) {
    final commands = <int>[];
    
    // Header
    commands.addAll(_centerText('=== STRUK PEMBAYARAN ==='));
    commands.add(0x0A); // Line feed
    
    // Transaction details
    if (receiptData['items'] != null) {
      final items = receiptData['items'] as List;
      for (final item in items) {
        commands.addAll(_textToCommands('${item['name']}'));
        commands.add(0x09); // Tab
        commands.addAll(_textToCommands('${item['qty']} x ${_formatCurrency(item['price'])}'));
        commands.add(0x09); // Tab
        commands.addAll(_textToCommands('${_formatCurrency(item['total'])}'));
        commands.add(0x0A); // Line feed
      }
    }
    
    // Separator
    commands.add(0x0A); // Line feed
    commands.addAll(_centerText('-------------------------------'));
    commands.add(0x0A); // Line feed
    
    // Total
    if (receiptData['total'] != null) {
      commands.addAll(_textToCommands('TOTAL: ${_formatCurrency(receiptData['total'])}'));
      commands.add(0x0A); // Line feed
    }
    
    // Footer
    commands.add(0x0A); // Line feed
    commands.addAll(_centerText('Terima Kasih'));
    commands.add(0x0A); // Line feed
    commands.addAll(_centerText(receiptData['datetime'] ?? DateTime.now().toString()));
    commands.add(0x0A);
    commands.add(0x0A);
    commands.add(0x0A); // Multiple line feeds
    
    return commands;
  }

  List<int> _centerText(String text) {
    final screenWidth = 32; // Typical thermal printer width
    final padding = (screenWidth - text.length) ~/ 2;
    final centeredText = ' ' * padding + text + ' ' * padding;
    return _textToCommands(centeredText);
  }

  List<int> _addText(String text) {
    return _textToCommands(text + '\n'); // Add line feed
  }

  List<int> _textToCommands(String text) {
    return text.codeUnits;
  }

  String _formatCurrency(dynamic amount) {
    if (amount is num) {
      return amount.toStringAsFixed(2);
    }
    return amount.toString();
  }
}

final bluetoothProvider = StateNotifierProvider<BluetoothNotifier, BluetoothState>(
  (ref) => BluetoothNotifier(),
);
