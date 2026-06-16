import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BluetoothState {
  final bool isScanning;
  final bool isConnected;
  final String? connectedDeviceName;
  final String? error;

  const BluetoothState({
    required this.isScanning,
    required this.isConnected,
    this.connectedDeviceName,
    this.error,
  });

  BluetoothState copyWith({
    bool? isScanning,
    bool? isConnected,
    String? connectedDeviceName,
    String? error,
  }) {
    return BluetoothState(
      isScanning: isScanning ?? this.isScanning,
      isConnected: isConnected ?? this.isConnected,
      connectedDeviceName: connectedDeviceName ?? this.connectedDeviceName,
      error: error ?? this.error,
    );
  }
}

class BluetoothNotifier extends StateNotifier<BluetoothState> {
  BluetoothNotifier() : super(const BluetoothState(
    isScanning: false,
    isConnected: false,
  ));

  Future<void> startScan() async {
    state = state.copyWith(isScanning: true, error: null);
    
    try {
      // Simulate scanning for demo purposes
      await Future.delayed(const Duration(seconds: 2));
      
      state = state.copyWith(
        isScanning: false,
        connectedDeviceName: 'Demo Printer',
        isConnected: true,
      );
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        error: 'Gagal memindai perangkat Bluetooth: ${e.toString()}',
      );
    }
  }

  Future<void> disconnect() async {
    try {
      // Simulate disconnect for demo purposes
      await Future.delayed(const Duration(milliseconds: 500));
      
      state = state.copyWith(
        connectedDeviceName: null,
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
    if (!state.isConnected) {
      state = state.copyWith(error: 'Tidak ada printer yang terhubung');
      return false;
    }

    try {
      // Simulate printing for demo purposes
      await Future.delayed(const Duration(seconds: 3));
      
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Gagal mencetak struk: ${e.toString()}');
      return false;
    }
  }
}

final bluetoothProvider = StateNotifierProvider<BluetoothNotifier, BluetoothState>(
  (ref) => BluetoothNotifier(),
);
