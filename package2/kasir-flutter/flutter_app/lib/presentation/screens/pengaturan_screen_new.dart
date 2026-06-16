import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../data/local/hive_service.dart';
import '../providers/settings_provider.dart';
import 'printer_settings_screen.dart';

// ─── Category model ───────────────────────────────────────────────────────────

class _Category {
  final String id;
  String name;
  Color color;

  _Category({required this.id, required this.name, required this.color});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color.value.toRadixString(16).padLeft(8, '0'),
      };

  factory _Category.fromJson(Map<String, dynamic> json) => _Category(
        id: json['id'] as String,
        name: json['name'] as String,
        color: Color(int.parse(json['color'] as String, radix: 16)),
      );
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class PengaturanScreen extends ConsumerStatefulWidget {
  const PengaturanScreen({super.key});

  @override
  ConsumerState<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends ConsumerState<PengaturanScreen> {
  // Tax
  final _taxController = TextEditingController();
  double _taxRate = 0;
  bool _isSavingTax = false;

  // Category
  final _categoryNameController = TextEditingController();
  Color _selectedColor = const Color(0xFF3B82F6);
  _Category? _editingCategory;
  List<_Category> _categories = [];

  static const String _taxKey = 'tax_rate';
  static const String _categoriesKey = 'categories';

  final List<Color> _colorOptions = const [
    Color(0xFF3B82F6), // blue
    Color(0xFF10B981), // green
    Color(0xFFF59E0B), // amber
    Color(0xFFEF4444), // red
    Color(0xFF8B5CF6), // violet
    Color(0xFFEC4899), // pink
    Color(0xFF06B6D4), // cyan
    Color(0xFF84CC16), // lime
    Color(0xFFF97316), // orange
    Color(0xFF6B7280), // gray
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _taxController.dispose();
    _categoryNameController.dispose();
    super.dispose();
  }

  void _loadSettings() {
    try {
      final box = HiveService.getSettingsBox();

      // Load tax rate
      final savedTax = box.get(_taxKey, defaultValue: 0.0);
      _taxRate = (savedTax is int)
          ? savedTax.toDouble()
          : (savedTax as num).toDouble();
      _taxController.text = _taxRate.toStringAsFixed(0);

      // Load categories
      final savedCategories = box.get(_categoriesKey);
      if (savedCategories != null) {
        final list = (savedCategories as List).cast<Map>();
        _categories = list
            .map((m) => _Category.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      } else {
        // Default categories
        _categories = [
          _Category(
              id: '1', name: 'Makanan', color: const Color(0xFFF59E0B)),
          _Category(
              id: '2', name: 'Minuman', color: const Color(0xFF3B82F6)),
          _Category(
              id: '3', name: 'Snack', color: const Color(0xFF10B981)),
        ];
      }
    } catch (_) {
      _taxRate = 0;
      _taxController.text = '0';
    }
    setState(() {});
  }

  Future<void> _saveTax() async {
    setState(() => _isSavingTax = true);
    try {
      final rate = double.tryParse(_taxController.text) ?? 0;
      // Save via provider so kasir screen gets updated
      await ref.read(settingsProvider.notifier).setTaxRate(rate);
      setState(() => _taxRate = rate);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengaturan pajak berhasil disimpan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingTax = false);
    }
  }

  Future<void> _saveCategories() async {
    try {
      final box = HiveService.getSettingsBox();
      await box.put(
          _categoriesKey, _categories.map((c) => c.toJson()).toList());
    } catch (_) {}
  }

  void _addOrUpdateCategory() {
    final name = _categoryNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama kategori tidak boleh kosong')),
      );
      return;
    }

    setState(() {
      if (_editingCategory != null) {
        _editingCategory!.name = name;
        _editingCategory!.color = _selectedColor;
        _editingCategory = null;
      } else {
        _categories.add(_Category(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          color: _selectedColor,
        ));
      }
      _categoryNameController.clear();
      _selectedColor = const Color(0xFF3B82F6);
    });

    _saveCategories();
  }

  void _startEditCategory(_Category cat) {
    setState(() {
      _editingCategory = cat;
      _categoryNameController.text = cat.name;
      _selectedColor = cat.color;
    });
  }

  void _cancelEditCategory() {
    setState(() {
      _editingCategory = null;
      _categoryNameController.clear();
      _selectedColor = const Color(0xFF3B82F6);
    });
  }

  Future<void> _deleteCategory(_Category cat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kategori',
            style: TextStyle(
                fontFamily: 'Inter', fontWeight: FontWeight.w700)),
        content: Text('Yakin ingin menghapus kategori "${cat.name}"?',
            style: const TextStyle(fontFamily: 'Inter')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus',
                style: TextStyle(color: Colors.white, fontFamily: 'Inter')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _categories.removeWhere((c) => c.id == cat.id));
      await _saveCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.settings,
                      size: 22, color: AppColors.blue),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengaturan',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Konfigurasi pajak dan kategori produk',
                      style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Tax settings
            _buildTaxSection(),
            const SizedBox(height: 28),

            // Printer settings
            _buildPrinterSection(),
            const SizedBox(height: 28),

            // Category management
            _buildCategorySection(),
          ],
        ),
    );
  }

  Widget _buildTaxSection() {
    final examplePrice = 100000.0;
    final taxAmount = examplePrice * (_taxRate / 100);
    final totalWithTax = examplePrice + taxAmount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.percent,
                    size: 18, color: AppColors.green),
              ),
              const SizedBox(width: 10),
              const Text(
                'Pengaturan Pajak (Tax)',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Atur persentase pajak yang diterapkan pada setiap transaksi',
            style: TextStyle(
                fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 20),

          // Tax input
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tarif Pajak (%)',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _taxController,
                      style: const TextStyle(
                          fontFamily: 'Inter', fontSize: 14),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d{0,2}(\.\d{0,2})?$')),
                      ],
                      decoration: InputDecoration(
                        hintText: '0',
                        suffixText: '%',
                        suffixStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: AppColors.muted),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.line),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: AppColors.blue, width: 1.5),
                        ),
                      ),
                      onChanged: (v) {
                        setState(() {
                          _taxRate = double.tryParse(v) ?? 0;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              ElevatedButton(
                onPressed: _isSavingTax ? null : _saveTax,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: _isSavingTax
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text(
                        'Simpan',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tax calculation example
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contoh Kalkulasi',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                _calcRow('Harga produk', 'Rp 100.000'),
                _calcRow(
                    'Pajak ($_taxRate%)',
                    'Rp ${_formatNumber(taxAmount)}'),
                const Divider(color: AppColors.line, height: 16),
                _calcRow(
                  'Total',
                  'Rp ${_formatNumber(totalWithTax)}',
                  isBold: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _calcRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: isBold ? AppColors.ink : AppColors.muted,
              fontWeight:
                  isBold ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight:
                  isBold ? FontWeight.w800 : FontWeight.w600,
              color: isBold ? AppColors.green : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrinterSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.chipBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.print, size: 18, color: AppColors.blue),
              ),
              const SizedBox(width: 10),
              const Text(
                'Pengaturan Printer',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Konfigurasi printer thermal untuk cetak struk',
            style: TextStyle(
                fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => const PrinterSettingsScreen(),
                );
              },
              icon: const Icon(Icons.settings, size: 16),
              label: const Text('Konfigurasi Printer'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: AppColors.line),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.chipBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.category,
                    size: 18, color: AppColors.blue),
              ),
              const SizedBox(width: 10),
              const Text(
                'Manajemen Kategori',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Tambah dan kelola kategori produk Anda',
            style: TextStyle(
                fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 20),

          // Add/Edit form
          _buildCategoryForm(),
          const SizedBox(height: 20),

          // Category table
          _buildCategoryTable(),
        ],
      ),
    );
  }

  Widget _buildCategoryForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _editingCategory != null
                ? 'Edit Kategori'
                : 'Tambah Kategori Baru',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Name input
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nama Kategori',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _categoryNameController,
                      style: const TextStyle(
                          fontFamily: 'Inter', fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Minuman',
                        hintStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: AppColors.muted),
                        filled: true,
                        fillColor: AppColors.panel,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.line),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                              color: AppColors.blue, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Color picker
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Warna',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      border: Border.all(color: AppColors.line),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Wrap(
                      spacing: 6,
                      children: _colorOptions.map((color) {
                        final isSelected = _selectedColor == color;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedColor = color),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.ink, width: 2)
                                  : null,
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.4),
                                        blurRadius: 4,
                                      )
                                    ]
                                  : null,
                            ),
                            child: isSelected
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),

              // Buttons
              Column(
                children: [
                  ElevatedButton(
                    onPressed: _addOrUpdateCategory,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      _editingCategory != null ? 'Update' : 'Tambah',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (_editingCategory != null) ...[
                    const SizedBox(height: 6),
                    OutlinedButton(
                      onPressed: _cancelEditCategory,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        side: const BorderSide(color: AppColors.line),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTable() {
    if (_categories.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Belum ada kategori. Tambahkan kategori pertama Anda.',
            style: TextStyle(
                fontFamily: 'Inter', fontSize: 14, color: AppColors.muted),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Table header
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    'WARNA',
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'NAMA',
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted),
                  ),
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    'KODE WARNA',
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: Text(
                    'AKSI',
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),

          // Rows
          ..._categories.asMap().entries.map((entry) {
            final idx = entry.key;
            final cat = entry.value;
            final isLast = idx == _categories.length - 1;
            final hexCode =
                '#${cat.color.value.toRadixString(16).substring(2).toUpperCase()}';

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Color preview
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: cat.color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Name
                      Expanded(
                        child: Text(
                          cat.name,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      // Hex code
                      SizedBox(
                        width: 100,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: Text(
                            hexCode,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ),
                      // Actions
                      SizedBox(
                        width: 120,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _actionBtn(
                              label: 'Edit',
                              color: AppColors.blue,
                              onTap: () => _startEditCategory(cat),
                            ),
                            const SizedBox(width: 8),
                            _actionBtn(
                              label: 'Hapus',
                              color: AppColors.error,
                              onTap: () => _deleteCategory(cat),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  const Divider(height: 1, color: AppColors.line),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _actionBtn({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color),
        ),
      ),
    );
  }

  String _formatNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}jt';
    } else if (value >= 1000) {
      final formatted = value.toStringAsFixed(0);
      // Add thousand separator
      final result = StringBuffer();
      for (int i = 0; i < formatted.length; i++) {
        if (i > 0 && (formatted.length - i) % 3 == 0) {
          result.write('.');
        }
        result.write(formatted[i]);
      }
      return result.toString();
    }
    return value.toStringAsFixed(0);
  }
}

// Alias for use in MainShell
typedef PengaturanContent = PengaturanScreen;
