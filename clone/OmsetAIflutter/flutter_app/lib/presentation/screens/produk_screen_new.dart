import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../providers/products_provider.dart';
import '../../data/models/product.dart';

class ProdukScreen extends ConsumerStatefulWidget {
  const ProdukScreen({super.key});

  @override
  ConsumerState<ProdukScreen> createState() => _ProdukScreenState();
}

class _ProdukScreenState extends ConsumerState<ProdukScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController();
  final _barcodeController = TextEditingController();

  String _selectedKategori = 'Makanan';
  Product? _editingProduct;
  bool _isSubmitting = false;

  final List<String> _kategoriOptions = [
    'Makanan',
    'Minuman',
    'Snack',
    'Elektronik',
    'Pakaian',
    'Lainnya',
  ];

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  void _startEdit(Product product) {
    setState(() {
      _editingProduct = product;
      _namaController.text = product.nama;
      _hargaController.text = product.harga.toStringAsFixed(0);
      _stokController.text = product.stok.toString();
      _barcodeController.text = product.barcode ?? '';
      _selectedKategori = product.kategori ?? 'Makanan';
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingProduct = null;
      _namaController.clear();
      _hargaController.clear();
      _stokController.clear();
      _barcodeController.clear();
      _selectedKategori = 'Makanan';
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final data = {
      'nama': _namaController.text.trim(),
      'harga': double.tryParse(_hargaController.text.replaceAll('.', '')) ?? 0,
      'stok': int.tryParse(_stokController.text) ?? 0,
      'kategori': _selectedKategori,
      'barcode': _barcodeController.text.trim().isEmpty
          ? null
          : _barcodeController.text.trim(),
    };

    try {
      if (_editingProduct != null) {
        await ref
            .read(productsProvider.notifier)
            .updateProduct(_editingProduct!.id, data);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Produk berhasil diperbarui')),
          );
        }
      } else {
        data['id'] = DateTime.now().millisecondsSinceEpoch.toString();
        await ref.read(productsProvider.notifier).addProduct(data);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Produk berhasil ditambahkan')),
          );
        }
      }
      _cancelEdit();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk',
            style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700)),
        content: Text('Yakin ingin menghapus "${product.nama}"?',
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
      try {
        await ref.read(productsProvider.notifier).deleteProduct(product.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Produk berhasil dihapus')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);
    final products = productsState.products;
    final lowStockProducts =
        products.where((p) => p.stok <= 5 && p.stok > 0).toList();
    final outOfStockProducts = products.where((p) => p.stok == 0).toList();
    final hasLowStock =
        lowStockProducts.isNotEmpty || outOfStockProducts.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 900 && constraints.maxWidth < 1200;
        final isMobile = constraints.maxWidth < 900;
        final padding = isMobile ? 16.0 : 28.0;

        return SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(),
                const SizedBox(height: 20),

                // Low stock alert
                if (hasLowStock) ...[
                  _buildLowStockBanner(lowStockProducts, outOfStockProducts),
                  const SizedBox(height: 20),
                ],

                // Form
                _buildForm(isTablet: isTablet, isMobile: isMobile),
                const SizedBox(height: 28),

                // Table
                _buildProductTable(products, isTablet: isTablet, isMobile: isMobile),
              ],
            ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Manajemen Produk',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Kelola daftar produk, harga, dan stok toko Anda',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  Widget _buildLowStockBanner(
      List<Product> lowStock, List<Product> outOfStock) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        border: Border.all(color: const Color(0xFFFCD34D)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${lowStock.length + outOfStock.length} produk membutuhkan perhatian: '
              '${outOfStock.length} habis, ${lowStock.length} stok rendah',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF92400E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm({bool isTablet = false, bool isMobile = false}) {
    final columnCount = isMobile ? 1 : (isTablet ? 2 : 2);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _editingProduct != null ? 'Edit Produk' : 'Tambah Produk Baru',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),

            // Nama Produk
            _buildLabel('Nama Produk'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _namaController,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
              decoration: _inputDecoration('Contoh: Nasi Goreng Spesial'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Nama produk wajib diisi' : null,
            ),
            const SizedBox(height: 14),

            // Harga + Kategori
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: isMobile
                      ? double.infinity
                      : (isTablet
                          ? (MediaQuery.of(context).size.width - 88) / 2
                          : 200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Harga (Rp)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _hargaController,
                        style:
                            const TextStyle(fontFamily: 'Inter', fontSize: 14),
                        decoration: _inputDecoration('0'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Harga wajib diisi';
                          if ((double.tryParse(v) ?? 0) <= 0) {
                            return 'Harga harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: isMobile
                      ? double.infinity
                      : (isTablet
                          ? (MediaQuery.of(context).size.width - 88) / 2
                          : 200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Kategori'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedKategori,
                        style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: AppColors.ink),
                        decoration: _inputDecoration(''),
                        items: _kategoriOptions
                            .map((k) => DropdownMenuItem(
                                  value: k,
                                  child: Text(k,
                                      style: const TextStyle(
                                          fontFamily: 'Inter', fontSize: 14)),
                                ))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedKategori = v!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Stok Awal
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Stok Awal'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _stokController,
                  style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                  decoration: _inputDecoration('0'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => v == null || v.isEmpty
                      ? 'Stok wajib diisi'
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Stok rendah otomatis ditandai saat kurang dari atau sama dengan 5 unit.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 14),

            // Barcode
            _buildLabel('Barcode (Opsional)'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _barcodeController,
              style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
              decoration: _inputDecoration('Scan atau ketik barcode'),
            ),
            const SizedBox(height: 20),

            // Buttons
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(
                          _editingProduct != null
                              ? 'Simpan Perubahan'
                              : 'Tambah Produk',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
                if (_editingProduct != null)
                  OutlinedButton(
                    onPressed: _cancelEdit,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductTable(List<Product> products, {bool isTablet = false, bool isMobile = false}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Produk (${products.length})',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: isMobile ? 13 : 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20, color: AppColors.muted),
                  onPressed: () =>
                      ref.read(productsProvider.notifier).loadProducts(forceRefresh: true),
                  tooltip: 'Refresh',
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (products.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Belum ada produk. Tambahkan produk pertama Anda.',
                  style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: AppColors.muted),
                ),
              ),
            )
          else if (isMobile)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final product = products[index];
                final isLowStock = product.stok <= 5;
                return _buildProductMobileCard(product, isLowStock);
              },
            )
          else
            SizedBox(
              width: double.infinity,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                headingTextStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: isMobile ? 11 : 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
                dataTextStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: isMobile ? 12 : 13,
                  color: AppColors.ink,
                ),
                columnSpacing: isTablet ? 12 : 24,
                horizontalMargin: 12,
                columns: _buildTableColumns(isTablet, isMobile),
                rows: products.map((product) {
                  final isLowStock = product.stok <= 5;
                  final index = products.indexOf(product);
                  return DataRow(
                    color: WidgetStateProperty.all(
                      index.isEven
                          ? Colors.transparent
                          : const Color(0xFFFAFAFA),
                    ),
                    cells: _buildTableCells(product, isLowStock, isTablet, isMobile),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildProductMobileCard(Product product, bool isLowStock) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nama,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.kategori ?? 'Lainnya',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(isLowStock, product.stok),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Harga',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(product.harga),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Stok',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.stok.toString(),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24, color: AppColors.line),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildImprovedActionButton(
                label: 'Edit',
                icon: Icons.edit,
                color: AppColors.blue,
                onTap: () => _startEdit(product),
              ),
              const SizedBox(width: 12),
              _buildImprovedActionButton(
                label: 'Hapus',
                icon: Icons.delete_outline,
                color: AppColors.error,
                onTap: () => _deleteProduct(product),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<DataColumn> _buildTableColumns(bool isTablet, bool isMobile) {
    return [
      const DataColumn(label: Text('PRODUK')),
      if (!isTablet && !isMobile) const DataColumn(label: Text('KATEGORI')),
      const DataColumn(label: Text('HARGA')),
      if (!isTablet && !isMobile) const DataColumn(label: Text('STOK')),
      if (!isTablet && !isMobile) const DataColumn(label: Text('STATUS')),
      const DataColumn(label: Text('AKSI')),
    ];
  }

  List<DataCell> _buildTableCells(Product product, bool isLowStock, bool isTablet, bool isMobile) {
    final cells = <DataCell>[
      DataCell(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              product.nama,
              style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (product.barcode != null &&
                product.barcode!.isNotEmpty)
              Text(
                product.barcode!,
                style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: AppColors.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
      if (!isTablet && !isMobile)
        DataCell(Text(
          product.kategori ?? '-',
          style: const TextStyle(fontFamily: 'Inter'),
        )),
      DataCell(Text(
        CurrencyFormatter.format(product.harga),
        style: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          color: AppColors.green,
        ),
      )),
      if (!isTablet && !isMobile)
        DataCell(Text(
          product.stok.toString(),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        )),
      if (!isTablet && !isMobile)
        DataCell(_buildStatusBadge(isLowStock, product.stok)),
      DataCell(
        _buildActionButtonsRow(product, isTablet, isMobile),
      ),
    ];
    return cells;
  }

  Widget _buildActionButtonsRow(Product product, bool isTablet, bool isMobile) {
    if (isMobile) {
      return SizedBox(
        width: 60,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => _startEdit(product),
              child: Icon(Icons.edit, size: 16, color: AppColors.blue),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => _deleteProduct(product),
              child: Icon(Icons.delete_outline, size: 16, color: AppColors.error),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildImprovedActionButton(
          label: 'Edit',
          icon: Icons.edit,
          color: AppColors.blue,
          onTap: () => _startEdit(product),
        ),
        const SizedBox(width: 8),
        _buildImprovedActionButton(
          label: 'Hapus',
          icon: Icons.delete_outline,
          color: AppColors.error,
          onTap: () => _deleteProduct(product),
        ),
      ],
    );
  }

  Widget _buildImprovedActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Tooltip(
        message: label,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isLowStock, int stok) {
    if (stok == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFDC2626).withValues(alpha: 0.2)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.close, size: 12, color: Color(0xFFDC2626)),
            SizedBox(width: 4),
            Text(
              'Habis',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFDC2626),
              ),
            ),
          ],
        ),
      );
    }
    if (isLowStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.amberSoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFCD34D).withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning, size: 12, color: Color(0xFF92400E)),
            SizedBox(width: 4),
            Text(
              'Stok Rendah',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF92400E),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.green.withValues(alpha: 0.2)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 12, color: AppColors.green),
          SizedBox(width: 4),
          Text(
            'Tersedia',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          const TextStyle(fontFamily: 'Inter', fontSize: 14, color: AppColors.muted),
      filled: true,
      fillColor: AppColors.background,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }
}

// Alias for use in MainShell
typedef ProdukContent = ProdukScreen;
