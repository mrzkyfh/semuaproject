import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/responsive_helper.dart';
import '../providers/products_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/settings_provider.dart';
import '../../data/datasources/remote/api_service.dart';
import '../../data/models/product.dart';
import '../../data/services/printer_service.dart';
import 'printer_settings_screen.dart';
import '../providers/auth_provider.dart';

class KasirScreen extends ConsumerStatefulWidget {
  const KasirScreen({super.key});

  @override
  ConsumerState<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends ConsumerState<KasirScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'Semua Produk';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);
    final cartState = ref.watch(cartProvider);
    
    // Filter products
    List<Product> filteredProducts = productsState.products;
    
    if (_searchQuery.isNotEmpty) {
      filteredProducts = ref.read(productsProvider.notifier).searchProducts(_searchQuery);
    }
    
    if (_selectedCategory != 'Semua Produk') {
      filteredProducts = filteredProducts.where((p) => p.kategori == _selectedCategory).toList();
    }
    
    final categories = ['Semua Produk', ...ref.read(productsProvider.notifier).getCategories().where((c) => c != 'Semua')];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 1100;
        
        final content = Column(
          children: [
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section Header + Search
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Kasir',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Inter',
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pilih produk dan proses transaksi dengan cepat',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 14,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        // Search box
                        if (constraints.maxWidth > 600)
                          Container(
                            width: 320,
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: AppColors.searchBoxBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search, size: 20, color: Color(0xFF667085)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                                    decoration: const InputDecoration(
                                      hintText: 'Search products...',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      isDense: true,
                                    ),
                                    onChanged: (value) => setState(() => _searchQuery = value),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (constraints.maxWidth <= 600) ...[
                      const SizedBox(height: 16),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.searchBoxBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, size: 20, color: Color(0xFF667085)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                                decoration: const InputDecoration(
                                  hintText: 'Search products...',
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                ),
                                onChanged: (value) => setState(() => _searchQuery = value),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    // Category chips - horizontal scroll like web
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isActive = _selectedCategory == category;
                          return InkWell(
                            onTap: () => setState(() => _selectedCategory = category),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 112),
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: isActive ? AppColors.dark : AppColors.chipBackground,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  category,
                                  style: TextStyle(
                                    color: isActive ? Colors.white : const Color(0xFF2F3A4E),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Product Grid
                    if (productsState.isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(48.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (filteredProducts.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(48.0),
                          child: Text(
                            'Tidak ada produk ditemukan',
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, gridConstraints) {
                          final crossAxisCount = (gridConstraints.maxWidth / 200).floor().clamp(1, 6);
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 0.75,
                              crossAxisSpacing: 18,
                              mainAxisSpacing: 18,
                            ),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];
                              return _buildProductCard(product);
                            },
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        );

        if (isNarrow) {
          final settings = ref.watch(settingsProvider);
          final cartSubtotal = cartState.total;
          final cartTax = cartSubtotal * (settings.taxRate / 100);
          final cartTotal = cartSubtotal + cartTax;

          return Stack(
            children: [
              Column(
                children: [
                  Expanded(child: content),
                  // Bottom safe area padding when cart bar is visible
                  if (cartState.items.isNotEmpty) const SizedBox(height: 140),
                ],
              ),
              if (cartState.items.isNotEmpty)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildMobileCartBar(cartState, cartSubtotal, cartTax, cartTotal),
                ),
            ],
          );
        }

        return Row(
          children: [
            // Main content area (products)
            Expanded(child: content),
            // Order Panel (right side)
            _OrderPanel(isNarrow: false),
          ],
        );
      }
    );
  }

  Widget _buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE6F0FF),
                border: Border.all(color: const Color(0xFFE6EDF7)),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: const Center(
                child: Icon(
                  Icons.fastfood,
                  size: 48,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ),
          ),
          // Product Info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.nama,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  product.kategori ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF617089),
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      CurrencyFormatter.format(product.harga),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                    InkWell(
                      onTap: product.stok > 0
                          ? () => ref.read(cartProvider.notifier).addToCart(product)
                          : null,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: product.stok > 0 ? const Color(0xFF020617) : Colors.grey,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Center(
                          child: Text(
                            '+',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (product.stok <= 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Stok Habis',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade600,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 12, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Text(
                          'Stok: ${product.stok}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileCartBar(CartState cartState, double subtotal, double tax, double total) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Stack(
                  children: [
                    const Icon(Icons.shopping_bag_outlined, size: 24, color: AppColors.ink),
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Text(
                          '${cartState.items.fold<int>(0, (sum, i) => sum + i.quantity)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                const Text(
                  'Current Order',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        fontFamily: 'Inter',
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(total),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => ref.read(cartProvider.notifier).clearCart(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: const BorderSide(color: AppColors.line),
                    ),
                    child: const Text('Clear', style: TextStyle(color: AppColors.ink)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () => _showMobileCheckout(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Pay Now',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showMobileCheckout(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.sizeOf(context).height * 0.92,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        clipBehavior: Clip.antiAlias,
        child: _OrderPanel(isNarrow: true),
      ),
    );
  }
}

class _OrderPanel extends ConsumerStatefulWidget {
  final bool isNarrow;
  const _OrderPanel({required this.isNarrow});

  @override
  ConsumerState<_OrderPanel> createState() => _OrderPanelState();
}

class _OrderPanelState extends ConsumerState<_OrderPanel> {
  String _method = 'tunai';
  final _receivedController = TextEditingController();
  bool _showCheckout = false;
  bool _isProcessing = false;

  // Customer
  String? _customerName;
  String? _customerPhone;

  // Promo
  String? _promoCode;
  double _discountPercent = 0;
  double _discountAmount = 0;

  @override
  void dispose() {
    _receivedController.dispose();
    super.dispose();
  }

  String get _orderId => 'TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

  List<int> _getQuickAmounts(int total) {
    final amounts = <int>[total];
    for (final r in [1000, 5000, 10000, 50000, 100000]) {
      final rounded = ((total / r).ceil() * r).toInt();
      if (rounded > total && !amounts.contains(rounded)) amounts.add(rounded);
      if (amounts.length >= 6) break;
    }
    return amounts.take(6).toList();
  }

  String _formatNumber(String value) {
    if (value.isEmpty) return '';
    final n = int.tryParse(value.replaceAll('.', '')) ?? 0;
    return n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Future<void> _completeTransaction() async {
    final cartState = ref.read(cartProvider);
    final taxRate = ref.read(settingsProvider).taxRate;
    final subtotal = cartState.total;
    final discount = _discountAmount > 0
        ? _discountAmount
        : (subtotal * _discountPercent / 100);
    final afterDiscount = subtotal - discount;
    final tax = afterDiscount * (taxRate / 100);
    final total = (afterDiscount + tax).round();

    if (_method == 'tunai') {
      final received = int.tryParse(_receivedController.text.replaceAll('.', '')) ?? 0;
      if (received < total) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uang yang diterima kurang dari total.')),
        );
        return;
      }
    }

    setState(() => _isProcessing = true);

    try {
      final apiService = ref.read(apiServiceProvider);
      final items = cartState.items.map((item) => {
        'id': item.product.id,
        'qty': item.quantity,
        'harga': item.product.harga,
      }).toList();

      // Build receipt data before clearing cart
      final receivedRaw = int.tryParse(_receivedController.text.replaceAll('.', '')) ?? 0;
      final receiptItems = cartState.items.map((item) => ReceiptItem(
        name: item.product.nama,
        qty: item.quantity,
        price: item.product.harga,
        subtotal: item.product.harga * item.quantity,
      )).toList();

      final authState = ref.read(authProvider);
      final response = await apiService.checkout({
        'items': items,
        'total': total,
        'metode_bayar': _method,
        'user_id': authState.user?.id,
        'tax_rate': taxRate,
        'discount_amount': discount,
      });

      final receiptData = ReceiptData(
        transactionId: response.id,
        dateTime: DateTime.now(),
        items: receiptItems,
        subtotal: subtotal,
        discount: discount,
        promoCode: _promoCode,
        tax: afterDiscount * (taxRate / 100),
        taxRate: taxRate,
        total: total.toDouble(),
        paymentMethod: _method,
        cashReceived: _method == 'tunai' && receivedRaw > 0 ? receivedRaw.toDouble() : null,
        change: _method == 'tunai' && receivedRaw > total ? (receivedRaw - total).toDouble() : null,
        customerName: _customerName,
      );

      await ref.read(cartProvider.notifier).clearCart();
      
      // Refresh products to update stock display in UI
      await ref.read(productsProvider.notifier).loadProducts(forceRefresh: true);

      if (mounted) {
        setState(() {
          _showCheckout = false;
          _isProcessing = false;
          _receivedController.clear();
          _method = 'tunai';
          _customerName = null;
          _customerPhone = null;
          _promoCode = null;
          _discountPercent = 0;
          _discountAmount = 0;
        });

        // Show success dialog directly on top of bottom sheet
        _showSuccessDialog(receiptData);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _showSuccessDialog(ReceiptData receiptData) {
    final now = DateTime.now();
    final dialogWidth = MediaQuery.sizeOf(context).width < 500
        ? MediaQuery.sizeOf(context).width * 0.9
        : 420.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: dialogWidth,
          constraints: const BoxConstraints(maxWidth: 480),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: AppColors.green, size: 36),
              ),
              const SizedBox(height: 16),

              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified, color: AppColors.green, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'SUKSES - LUNAS',
                      style: TextStyle(
                        color: AppColors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Title
              const Text(
                'Transaksi Berhasil!',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pembayaran telah diterima',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 20),

              // Transaction details card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  children: [
                    _detailRow('ID Transaksi', receiptData.transactionId.substring(0, receiptData.transactionId.length.clamp(0, 16))),
                    const Divider(height: 16),
                    _detailRow('Waktu', '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}'),
                    const Divider(height: 16),
                    _detailRow('Metode', receiptData.paymentMethod.toUpperCase()),
                    const Divider(height: 16),
                    _detailRow('Item', '${receiptData.items.length} produk'),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Inter'),
                        ),
                        Text(
                          CurrencyFormatter.format(receiptData.total),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.green,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Print button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx); // close success dialog
                    _printReceipt(receiptData);
                  },
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text('Cetak Struk'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx); // close success dialog
                    // Pop the bottom sheet or dialog underneath
                    if (Navigator.canPop(context)) {
                      Navigator.of(context, rootNavigator: true).pop();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Transaksi Baru'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.muted, fontFamily: 'Inter'),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFamily: 'Inter'),
        ),
      ],
    );
  }

  Future<void> _printReceipt(ReceiptData receiptData) async {
    final printerConfig = ref.read(printerConfigProvider);

    if (!printerConfig.isConfigured) {
      // Show printer settings first
      final result = await showDialog<bool>(
        context: context,
        builder: (ctx) => const PrinterSettingsScreen(),
      );
      if (result != true) return;
    }

    try {
      final bytes = await PrinterService.generateReceipt(
        receipt: receiptData,
        config: printerConfig,
      );

      if (printerConfig.connectionType == PrinterConnectionType.network) {
        await PrinterService.printViaNetwork(
          ip: printerConfig.networkIp!,
          port: printerConfig.networkPort,
          bytes: bytes,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Struk berhasil dicetak!'),
              backgroundColor: AppColors.green,
            ),
          );
        }
      } else {
        // Bluetooth - show message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bluetooth printing akan tersedia di update berikutnya'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal cetak: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final taxRate = ref.watch(settingsProvider).taxRate;
    final subtotal = cartState.total;
    final discount = _discountAmount > 0
        ? _discountAmount
        : (subtotal * _discountPercent / 100);
    final afterDiscount = subtotal - discount;
    final tax = afterDiscount * (taxRate / 100);
    final total = afterDiscount + tax;
    final receivedRaw = int.tryParse(_receivedController.text.replaceAll('.', '')) ?? 0;
    final change = receivedRaw - total.round();
    final quickAmounts = _getQuickAmounts(total.round());

    final panelContent = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Order Head
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Current Order',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                  Text('Terminal #01', style: TextStyle(color: AppColors.muted, fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('#${_orderId}',
                    style: const TextStyle(color: Color(0xFF087357), fontSize: 12, fontWeight: FontWeight.w900)),
              ),
              TextButton(
                onPressed: cartState.items.isNotEmpty
                    ? () {
                        if (true) {
                          ref.read(cartProvider.notifier).clearCart();
                        }
                      }
                    : null,
                child: Text('Clear',
                    style: TextStyle(
                        fontSize: 12, color: cartState.items.isNotEmpty ? Colors.red.shade600 : Colors.grey)),
              ),
            ],
          ),
        ),
        // Order Actions
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showCustomerDialog(context),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 8),
                      backgroundColor: _customerName != null ? AppColors.blueSoft : null),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_add, size: 14,
                          color: _customerName != null ? AppColors.blue : null),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _customerName ?? 'Customer',
                          style: TextStyle(
                              fontSize: 11,
                              color: _customerName != null ? AppColors.blue : null,
                              fontWeight: _customerName != null ? FontWeight.w700 : FontWeight.normal),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _showPromoDialog(context),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 8),
                      backgroundColor: _promoCode != null ? AppColors.greenSoft : null),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_offer, size: 14,
                          color: _promoCode != null ? AppColors.green : null),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _promoCode ?? 'Promo',
                          style: TextStyle(
                              fontSize: 11,
                              color: _promoCode != null ? AppColors.green : null,
                              fontWeight: _promoCode != null ? FontWeight.w700 : FontWeight.normal),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Order Labels
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line), bottom: BorderSide(color: AppColors.line))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('ITEM',
                  style: TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w900)),
              Text('PRICE',
                  style: TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        // Cart List — flexible height
        Flexible(
          child: cartState.items.isEmpty
              ? Center(
                  child: Text('Keranjang masih kosong.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13)))
              : ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: cartState.items.length,
                  itemBuilder: (context, index) {
                    final item = cartState.items[index];
                    return Container(
                      padding: const EdgeInsets.fromLTRB(28, 12, 28, 12),
                      decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: Color(0xFFEEF2F7)))),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.nama,
                                    style: const TextStyle(
                                        fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    _qtyBtn(Icons.remove, () => ref
                                        .read(cartProvider.notifier)
                                        .decrementQuantity(item.product.id)),
                                    const SizedBox(width: 12),
                                    Text('${item.quantity}',
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                                    const SizedBox(width: 12),
                                    _qtyBtn(Icons.add, () {
                                      try {
                                        ref.read(cartProvider.notifier).incrementQuantity(item.product.id);
                                      } catch (_) {}
                                    }),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(item.product.harga * item.quantity),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        // Totals
        Container(
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 12),
          decoration: const BoxDecoration(
              color: Color(0xFFF8FBFF), border: Border(top: BorderSide(color: AppColors.line))),
          child: Column(
            children: [
              _totalRow('Subtotal', CurrencyFormatter.format(subtotal)),
              if (discount > 0) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _promoCode != null ? 'Diskon ($_promoCode)' : 'Diskon',
                      style: const TextStyle(fontSize: 14, color: AppColors.green),
                    ),
                    Text(
                      '- ${CurrencyFormatter.format(discount)}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.green),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              _totalRow('Tax (${taxRate % 1 == 0 ? taxRate.toInt() : taxRate}%)', CurrencyFormatter.format(tax)),
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(CurrencyFormatter.format(total),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        // Payment method buttons
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
          child: Row(
            children: [
              Expanded(
                child: _paymentBtn('tunai', Icons.receipt, 'Cash'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _paymentBtn('qris', Icons.credit_card, 'QRIS'),
              ),
            ],
          ),
        ),
        // Pay Now button
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 0, 28, 20),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: cartState.items.isNotEmpty
                  ? () => _openCheckoutDialog(context, subtotal, discount, tax, total)
                  : null,
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 50)),
              child: const Text('Pay Now',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
          ),
        ),
      ],
    );

    return Container(
      width: widget.isNarrow ? double.infinity : 360,
      decoration: BoxDecoration(
        color: Colors.white,
        border: widget.isNarrow ? null : const Border(left: BorderSide(color: AppColors.line)),
      ),
      child: widget.isNarrow
          ? SingleChildScrollView(
              child: panelContent,
            )
          : panelContent,
    );
  }

  void _openCheckoutDialog(BuildContext context, double subtotal, double discount, double tax, double total) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 440,
          padding: const EdgeInsets.all(22),
          child: StatefulBuilder(
            builder: (ctx, setDialogState) {
              final receivedRaw = int.tryParse(_receivedController.text.replaceAll('.', '')) ?? 0;
              final change = receivedRaw - total.round();
              final quickAmounts = _getQuickAmounts(total.round());

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Checkout',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                          Text('Total: ${CurrencyFormatter.format(total)}',
                              style: TextStyle(color: AppColors.muted, fontSize: 13)),
                          if (_customerName != null)
                            Text('Customer: $_customerName',
                                style: const TextStyle(color: AppColors.blue, fontSize: 12, fontWeight: FontWeight.w600)),
                          if (_promoCode != null)
                            Text('Promo: $_promoCode (-${CurrencyFormatter.format(discount)})',
                                style: const TextStyle(color: AppColors.green, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      IconButton(
                        onPressed: _isProcessing ? null : () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Metode bayar
                  const Text('Metode bayar',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.muted)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _method,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: AppColors.line)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: AppColors.line)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'tunai', child: Text('Tunai')),
                      DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                      DropdownMenuItem(value: 'transfer', child: Text('Transfer')),
                    ],
                    onChanged: _isProcessing ? null : (v) {
                      setState(() => _method = v!);
                      setDialogState(() {});
                    },
                  ),
                  if (_method == 'tunai') ...[
                    const SizedBox(height: 14),
                    const Text('Uang diterima',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.muted)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _receivedController,
                      keyboardType: TextInputType.number,
                      enabled: !_isProcessing,
                      decoration: InputDecoration(
                        hintText: '100.000',
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: AppColors.line)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(color: AppColors.line)),
                      ),
                      onChanged: (v) {
                        final digits = v.replaceAll('.', '');
                        if (digits.isEmpty || RegExp(r'^\d+$').hasMatch(digits)) {
                          final formatted = _formatNumber(digits);
                          _receivedController.value = TextEditingValue(
                            text: formatted,
                            selection: TextSelection.collapsed(offset: formatted.length),
                          );
                          setDialogState(() {});
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text('Nominal Cepat:',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.muted)),
                    const SizedBox(height: 6),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 3,
                      childAspectRatio: 2.5,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                      children: quickAmounts.asMap().entries.map((e) {
                        final isSelected = _receivedController.text.replaceAll('.', '') == e.value.toString();
                        return InkWell(
                          onTap: _isProcessing ? null : () {
                            final formatted = _formatNumber(e.value.toString());
                            _receivedController.value = TextEditingValue(
                              text: formatted,
                              selection: TextSelection.collapsed(offset: formatted.length),
                            );
                            setDialogState(() {});
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.greenSoft : Colors.white,
                              border: Border.all(
                                  color: isSelected ? AppColors.green : AppColors.line,
                                  width: isSelected ? 2 : 1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                e.key == 0 ? 'Pas' : _formatNumber(e.value.toString()),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? AppColors.green : AppColors.ink,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (_receivedController.text.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: change >= 0 ? AppColors.greenSoft : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Kembalian:',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            Text(
                              CurrencyFormatter.format(change.abs()),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: change >= 0 ? AppColors.green : Colors.red.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : () async {
                        await _completeTransaction();
                      },
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Selesaikan Transaksi',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
  void _showCustomerDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: _customerName ?? '');
    final phoneCtrl = TextEditingController(text: _customerPhone ?? '');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tambah Customer',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, size: 20)),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Nama Customer',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
              const SizedBox(height: 6),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  hintText: 'Contoh: Budi Santoso',
                  filled: true, fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                ),
              ),
              const SizedBox(height: 14),
              const Text('No. Telepon (Opsional)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
              const SizedBox(height: 6),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: '08xxxxxxxxxx',
                  filled: true, fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (_customerName != null)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() { _customerName = null; _customerPhone = null; });
                          Navigator.pop(ctx);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          side: const BorderSide(color: AppColors.error),
                          foregroundColor: AppColors.error,
                        ),
                        child: const Text('Hapus'),
                      ),
                    ),
                  if (_customerName != null) const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        if (name.isNotEmpty) {
                          setState(() {
                            _customerName = name;
                            _customerPhone = phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim();
                          });
                        }
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                      child: const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPromoDialog(BuildContext context) {
    final codeCtrl = TextEditingController(text: _promoCode ?? '');
    String promoType = 'percent';
    final valueCtrl = TextEditingController(
        text: _discountPercent > 0 ? _discountPercent.toStringAsFixed(0) : '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Apply Promo',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                    IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, size: 20)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Kode Promo',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
                const SizedBox(height: 6),
                TextField(
                  controller: codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Contoh: DISKON10',
                    filled: true, fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Tipe Diskon',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => setDialogState(() => promoType = 'percent'),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: promoType == 'percent' ? AppColors.ink : Colors.white,
                            border: Border.all(color: promoType == 'percent' ? AppColors.ink : AppColors.line),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text('Persen (%)',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    color: promoType == 'percent' ? Colors.white : AppColors.muted)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => setDialogState(() => promoType = 'fixed'),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: promoType == 'fixed' ? AppColors.ink : Colors.white,
                            border: Border.all(color: promoType == 'fixed' ? AppColors.ink : AppColors.line),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text('Nominal (Rp)',
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    color: promoType == 'fixed' ? Colors.white : AppColors.muted)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(promoType == 'percent' ? 'Besar Diskon (%)' : 'Besar Diskon (Rp)',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted)),
                const SizedBox(height: 6),
                TextField(
                  controller: valueCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: promoType == 'percent' ? '10' : '50000',
                    suffixText: promoType == 'percent' ? '%' : null,
                    prefixText: promoType == 'fixed' ? 'Rp ' : null,
                    filled: true, fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: AppColors.line)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    if (_promoCode != null)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _promoCode = null;
                              _discountPercent = 0;
                              _discountAmount = 0;
                            });
                            Navigator.pop(ctx);
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            side: const BorderSide(color: AppColors.error),
                            foregroundColor: AppColors.error,
                          ),
                          child: const Text('Hapus'),
                        ),
                      ),
                    if (_promoCode != null) const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          final code = codeCtrl.text.trim();
                          final val = double.tryParse(valueCtrl.text) ?? 0;
                          if (code.isNotEmpty && val > 0) {
                            setState(() {
                              _promoCode = code;
                              if (promoType == 'percent') {
                                _discountPercent = val.clamp(0, 100);
                                _discountAmount = 0;
                              } else {
                                _discountAmount = val;
                                _discountPercent = 0;
                              }
                            });
                          }
                          Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                        child: const Text('Terapkan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
            border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(7)),
        child: Icon(icon, size: 14),
      ),
    );
  }

  Widget _totalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _paymentBtn(String value, IconData icon, String label) {
    final isActive = _method == value;
    return OutlinedButton(
      onPressed: () => setState(() => _method = value),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        side: BorderSide(color: isActive ? const Color(0xFFB7C9E5) : AppColors.line),
        backgroundColor: isActive ? AppColors.blueSoft : Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: isActive ? AppColors.blue : AppColors.muted),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isActive ? AppColors.blue : AppColors.muted)),
        ],
      ),
    );
  }
}

// Alias for use in MainShell
typedef KasirContent = KasirScreen;
