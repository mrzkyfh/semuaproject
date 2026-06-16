import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../../core/theme/colors.dart';
import '../../data/services/printer_service.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

class PrinterSettingsScreen extends ConsumerStatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  ConsumerState<PrinterSettingsScreen> createState() =>
      _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState
    extends ConsumerState<PrinterSettingsScreen> {
  final _storeNameCtrl = TextEditingController();
  final _storeAddressCtrl = TextEditingController();
  final _storePhoneCtrl = TextEditingController();
  final _networkIpCtrl = TextEditingController();
  final _networkPortCtrl = TextEditingController();
  final _footerCtrl = TextEditingController();

  bool _isTesting = false;
  bool _isScanning = false;
  List<BluetoothDevice> _btDevices = [];
  String? _testResult;

  @override
  void initState() {
    super.initState();
    final config = ref.read(printerConfigProvider);
    _storeNameCtrl.text = config.storeName;
    _storeAddressCtrl.text = config.storeAddress ?? '';
    _storePhoneCtrl.text = config.storePhone ?? '';
    _networkIpCtrl.text = config.networkIp ?? '';
    _networkPortCtrl.text = config.networkPort.toString();
    _footerCtrl.text = config.footerText;
  }

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _storeAddressCtrl.dispose();
    _storePhoneCtrl.dispose();
    _networkIpCtrl.dispose();
    _networkPortCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanBluetooth() async {
    setState(() {
      _isScanning = true;
      _btDevices = [];
    });
    try {
      final devices = await FlutterBluetoothSerial.instance.getBondedDevices();
      setState(() => _btDevices = devices);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal scan Bluetooth: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _testPrint() async {
    final config = ref.read(printerConfigProvider);
    if (!config.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfigurasi printer belum lengkap')),
      );
      return;
    }

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    try {
      // Generate test receipt
      final testReceipt = ReceiptData(
        transactionId: 'TEST001',
        dateTime: DateTime.now(),
        items: [
          const ReceiptItem(
              name: 'Produk Test', qty: 2, price: 15000, subtotal: 30000),
          const ReceiptItem(
              name: 'Produk Contoh', qty: 1, price: 25000, subtotal: 25000),
        ],
        subtotal: 55000,
        tax: 4400,
        taxRate: 8,
        total: 59400,
        paymentMethod: 'tunai',
        cashReceived: 60000,
        change: 600,
        cashierName: 'Test Kasir',
      );

      final bytes = await PrinterService.generateReceipt(
        receipt: testReceipt,
        config: config,
      );

      if (config.connectionType == PrinterConnectionType.network) {
        await PrinterService.printViaNetwork(
          ip: config.networkIp!,
          port: config.networkPort,
          bytes: bytes,
        );
        setState(() => _testResult = '✅ Struk test berhasil dicetak!');
      } else {
        // Bluetooth - handled separately
        setState(() => _testResult = '⚠️ Test Bluetooth belum tersedia di versi ini');
      }
    } catch (e) {
      setState(() => _testResult = '❌ Gagal: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isTesting = false);
    }
  }

  Future<void> _testConnection() async {
    final config = ref.read(printerConfigProvider);
    if (config.networkIp == null || config.networkIp!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan IP printer terlebih dahulu')),
      );
      return;
    }

    setState(() {
      _isTesting = true;
      _testResult = null;
    });

    final ok = await PrinterService.testNetworkConnection(
      config.networkIp!,
      config.networkPort,
    );

    if (mounted) {
      setState(() {
        _isTesting = false;
        _testResult = ok
            ? '✅ Printer terhubung!'
            : '❌ Tidak dapat terhubung ke printer';
      });
    }
  }

  void _saveConfig() {
    final current = ref.read(printerConfigProvider);
    final updated = current.copyWith(
      storeName: _storeNameCtrl.text.trim().isEmpty
          ? 'OmzetAI Store'
          : _storeNameCtrl.text.trim(),
      storeAddress: _storeAddressCtrl.text.trim().isEmpty
          ? null
          : _storeAddressCtrl.text.trim(),
      storePhone: _storePhoneCtrl.text.trim().isEmpty
          ? null
          : _storePhoneCtrl.text.trim(),
      networkIp: _networkIpCtrl.text.trim().isEmpty
          ? null
          : _networkIpCtrl.text.trim(),
      networkPort: int.tryParse(_networkPortCtrl.text) ?? 9100,
      footerText: _footerCtrl.text.trim().isEmpty
          ? 'Terima kasih telah berbelanja!'
          : _footerCtrl.text.trim(),
    );
    ref.read(printerConfigProvider.notifier).save(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengaturan printer disimpan'),
        backgroundColor: AppColors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(printerConfigProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 560,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.line)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.chipBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.print, size: 20, color: AppColors.blue),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pengaturan Printer',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Inter')),
                        Text('Konfigurasi printer thermal untuk cetak struk',
                            style: TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                                fontFamily: 'Inter')),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
            ),
            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Connection Type ─────────────────────────────────────
                    _sectionTitle('Tipe Koneksi'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _connectionTypeBtn(
                            label: 'Network (WiFi/LAN)',
                            icon: Icons.wifi,
                            type: PrinterConnectionType.network,
                            current: config.connectionType,
                            onTap: () => ref
                                .read(printerConfigProvider.notifier)
                                .save(config.copyWith(
                                    connectionType:
                                        PrinterConnectionType.network)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _connectionTypeBtn(
                            label: 'Bluetooth',
                            icon: Icons.bluetooth,
                            type: PrinterConnectionType.bluetooth,
                            current: config.connectionType,
                            onTap: () => ref
                                .read(printerConfigProvider.notifier)
                                .save(config.copyWith(
                                    connectionType:
                                        PrinterConnectionType.bluetooth)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Network Settings ────────────────────────────────────
                    if (config.connectionType ==
                        PrinterConnectionType.network) ...[
                      _sectionTitle('Pengaturan Network'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: _buildField(
                              label: 'IP Address Printer',
                              controller: _networkIpCtrl,
                              hint: '192.168.1.100',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildField(
                              label: 'Port',
                              controller: _networkPortCtrl,
                              hint: '9100',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: _isTesting ? null : _testConnection,
                            icon: _isTesting
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : const Icon(Icons.wifi_find, size: 16),
                            label: const Text('Test Koneksi'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: _isTesting ? null : _testPrint,
                            icon: const Icon(Icons.print, size: 16),
                            label: const Text('Test Print'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                            ),
                          ),
                        ],
                      ),
                      if (_testResult != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _testResult!.startsWith('✅')
                                ? AppColors.greenSoft
                                : _testResult!.startsWith('⚠️')
                                    ? AppColors.amberSoft
                                    : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _testResult!,
                            style: const TextStyle(
                                fontFamily: 'Inter', fontSize: 13),
                          ),
                        ),
                      ],
                    ],

                    // ── Bluetooth Settings ──────────────────────────────────
                    if (config.connectionType ==
                        PrinterConnectionType.bluetooth) ...[
                      _sectionTitle('Pengaturan Bluetooth'),
                      const SizedBox(height: 10),
                      if (config.bluetoothName != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.greenSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.green),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.bluetooth_connected,
                                  color: AppColors.green, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Terpilih: ${config.bluetoothName}',
                                  style: const TextStyle(
                                      color: AppColors.green,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13),
                                ),
                              ),
                              TextButton(
                                onPressed: () => ref
                                    .read(printerConfigProvider.notifier)
                                    .save(config.copyWith(
                                        bluetoothAddress: null,
                                        bluetoothName: null)),
                                child: const Text('Ganti',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: _isScanning ? null : _scanBluetooth,
                          icon: _isScanning
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.bluetooth_searching, size: 18),
                          label: Text(
                              _isScanning ? 'Scanning...' : 'Scan Perangkat'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.blue,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                          ),
                        ),
                      if (_btDevices.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.line),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: _btDevices.map((device) {
                              final isSelected =
                                  config.bluetoothAddress == device.address;
                              return ListTile(
                                dense: true,
                                leading: Icon(
                                  Icons.print,
                                  size: 20,
                                  color: isSelected
                                      ? AppColors.green
                                      : AppColors.muted,
                                ),
                                title: Text(
                                  device.name ?? 'Unknown Device',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? AppColors.green
                                        : AppColors.ink,
                                  ),
                                ),
                                subtitle: Text(
                                  device.address,
                                  style: const TextStyle(
                                      fontSize: 11, color: AppColors.muted),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle,
                                        color: AppColors.green, size: 18)
                                    : null,
                                onTap: () => ref
                                    .read(printerConfigProvider.notifier)
                                    .save(config.copyWith(
                                      bluetoothAddress: device.address,
                                      bluetoothName: device.name,
                                    )),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],

                    const SizedBox(height: 20),

                    // ── Paper Size ──────────────────────────────────────────
                    _sectionTitle('Ukuran Kertas'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _paperSizeBtn(
                            label: '58mm',
                            subtitle: 'Printer portable',
                            size: PaperSize.mm58,
                            current: config.paperSize,
                            onTap: () => ref
                                .read(printerConfigProvider.notifier)
                                .save(config.copyWith(
                                    paperSize: PaperSize.mm58)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _paperSizeBtn(
                            label: '80mm',
                            subtitle: 'Printer kasir standar',
                            size: PaperSize.mm80,
                            current: config.paperSize,
                            onTap: () => ref
                                .read(printerConfigProvider.notifier)
                                .save(config.copyWith(
                                    paperSize: PaperSize.mm80)),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Store Info ──────────────────────────────────────────
                    _sectionTitle('Info Toko (Tampil di Struk)'),
                    const SizedBox(height: 10),
                    _buildField(
                      label: 'Nama Toko',
                      controller: _storeNameCtrl,
                      hint: 'OmzetAI Store',
                    ),
                    const SizedBox(height: 10),
                    _buildField(
                      label: 'Alamat (Opsional)',
                      controller: _storeAddressCtrl,
                      hint: 'Jl. Contoh No. 1',
                    ),
                    const SizedBox(height: 10),
                    _buildField(
                      label: 'No. Telepon (Opsional)',
                      controller: _storePhoneCtrl,
                      hint: '08xxxxxxxxxx',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 10),
                    _buildField(
                      label: 'Teks Footer',
                      controller: _footerCtrl,
                      hint: 'Terima kasih telah berbelanja!',
                    ),
                  ],
                ),
              ),
            ),
            // Footer buttons
            Container(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                    ),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      _saveConfig();
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                    ),
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.muted)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontFamily: 'Inter', fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
                fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
            filled: true,
            fillColor: AppColors.background,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: AppColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: AppColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _connectionTypeBtn({
    required String label,
    required IconData icon,
    required PrinterConnectionType type,
    required PrinterConnectionType current,
    required VoidCallback onTap,
  }) {
    final isActive = type == current;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: isActive ? AppColors.ink : Colors.white,
          border: Border.all(
              color: isActive ? AppColors.ink : AppColors.line, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 18, color: isActive ? Colors.white : AppColors.muted),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paperSizeBtn({
    required String label,
    required String subtitle,
    required PaperSize size,
    required PaperSize current,
    required VoidCallback onTap,
  }) {
    final isActive = size == current;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.chipBackground : Colors.white,
          border: Border.all(
              color: isActive ? AppColors.blue : AppColors.line, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(Icons.receipt_long,
                size: 24, color: isActive ? AppColors.blue : AppColors.muted),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isActive ? AppColors.blue : AppColors.ink,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                  fontFamily: 'Inter', fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
