import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../providers/transactions_provider.dart';
import '../providers/expenses_provider.dart';
import '../../data/models/transaction.dart' as models;
import '../../data/models/expense.dart';

class RiwayatScreen extends ConsumerStatefulWidget {
  const RiwayatScreen({super.key});

  @override
  ConsumerState<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends ConsumerState<RiwayatScreen> {
  final _searchController = TextEditingController();
  String _filterStatus = 'Semua';
  String _filterMetode = 'Semua';
  bool _isExpensesMode = false;

  final List<String> _statusOptions = ['Semua', 'Sudah Sync', 'Pending'];
  final List<String> _metodeOptions = ['Semua', 'Tunai', 'QRIS', 'Transfer'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(transactionsProvider.notifier).loadTransactions();
      ref.read(expensesProvider.notifier).loadExpenses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<models.Transaction> _getFilteredTransactions(
      List<models.Transaction> all) {
    var filtered = all;

    // Search filter
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered
          .where((t) =>
              t.id.toLowerCase().contains(query) ||
              t.paymentMethod.toLowerCase().contains(query))
          .toList();
    }

    // Metode filter
    if (_filterMetode != 'Semua') {
      final methodMap = {
        'Tunai': 'cash',
        'QRIS': 'qris',
        'Transfer': 'transfer',
      };
      final targetMethod = methodMap[_filterMetode] ?? _filterMetode.toLowerCase();
      filtered = filtered
          .where((t) => t.paymentMethod.toLowerCase() == targetMethod)
          .toList();
    }

    // Status filter
    if (_filterStatus != 'Semua') {
      final isSynced = _filterStatus == 'Sudah Sync';
      filtered = filtered.where((t) => t.isSynced == isSynced).toList();
    }

    return filtered;
  }

  void _showDetailDialog(models.Transaction transaction) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 480,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Detail Transaksi',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(color: AppColors.line),
              const SizedBox(height: 8),

              // Void banner
              if (transaction.isVoid) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.block, size: 16, color: AppColors.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Transaksi ini telah di-void'
                          '${transaction.voidReason != null ? ': ${transaction.voidReason}' : ''}',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              _detailRow('ID Transaksi', '#${transaction.id.substring(0, 8).toUpperCase()}'),
              _detailRow('Tanggal', _formatDate(transaction.createdAt)),
              _detailRow('Metode', _getMetodeLabel(transaction.paymentMethod)),
              _detailRow(
                'Status',
                transaction.isVoid
                    ? 'Void'
                    : (transaction.isSynced ? 'Lunas' : 'Pending'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Item Pesanan',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              if (transaction.items.isEmpty)
                const Text(
                  'Detail item tidak tersedia',
                  style: TextStyle(
                      fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
                )
              else
                ...transaction.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item.productName} x${item.quantity}',
                              style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  color: AppColors.ink),
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(item.subtotal),
                            style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink),
                          ),
                        ],
                      ),
                    )),
              const Divider(color: AppColors.line),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink),
                  ),
                  Text(
                    CurrencyFormatter.format(transaction.total),
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: transaction.isVoid
                            ? AppColors.muted
                            : AppColors.green),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  // Void button — only show for synced, non-void transactions
                  if (transaction.isSynced && !transaction.isVoid) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showVoidConfirmDialog(transaction);
                        },
                        icon: const Icon(Icons.block, size: 16,
                            color: AppColors.error),
                        label: const Text(
                          'Void',
                          style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              color: AppColors.error),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: AppColors.error),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        'Tutup',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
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

  void _showVoidConfirmDialog(models.Transaction transaction) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.block, color: AppColors.error, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Void Transaksi',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Transaksi #${transaction.id.substring(0, 8).toUpperCase()} senilai '
                '${CurrencyFormatter.format(transaction.total)} akan di-void. '
                'Tindakan ini tidak dapat dibatalkan.',
                style: const TextStyle(
                    fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              const Text(
                'Alasan Void *',
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonController,
                maxLines: 2,
                style: const TextStyle(fontFamily: 'Inter', fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Contoh: Salah input, pembatalan pelanggan...',
                  hintStyle: const TextStyle(
                      fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
                  filled: true,
                  fillColor: AppColors.background,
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
                    borderSide:
                        const BorderSide(color: AppColors.blue, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppColors.line),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final reason = reasonController.text.trim();
                        if (reason.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Alasan void tidak boleh kosong'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                          return;
                        }
                        Navigator.pop(ctx);
                        await _doVoidTransaction(transaction.id, reason);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text(
                        'Konfirmasi Void',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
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

  Future<void> _doVoidTransaction(String id, String reason) async {
    try {
      await ref
          .read(transactionsProvider.notifier)
          .voidTransaction(id, reason);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaksi berhasil di-void'),
            backgroundColor: AppColors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal void transaksi: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                  fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}, '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _getMetodeLabel(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Tunai';
      case 'qris':
        return 'QRIS';
      case 'transfer':
        return 'Transfer';
      default:
        return method.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(transactionsProvider);
    final allTransactions = state.transactions;
    final filtered = _getFilteredTransactions(allTransactions);

    // Metrics
    final totalOmset =
        allTransactions.fold<double>(0, (s, t) => s + t.total);
    final avgTransaksi = allTransactions.isEmpty
        ? 0.0
        : totalOmset / allTransactions.length;
    final now = DateTime.now();
    final transactionsHariIni = allTransactions
        .where((t) =>
            t.createdAt.year == now.year &&
            t.createdAt.month == now.month &&
            t.createdAt.day == now.day)
        .fold<double>(0, (s, t) => s + t.total);

    final expensesState = ref.watch(expensesProvider);
    final allExpenses = expensesState.expenses;
    final totalPengeluaran = allExpenses.fold<double>(0, (s, e) => s + e.jumlah);
    final pengeluaranHariIni = allExpenses
        .where((e) =>
            e.tanggal.year == now.year &&
            e.tanggal.month == now.month &&
            e.tanggal.day == now.day)
        .fold<double>(0, (s, e) => s + e.jumlah);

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
                const Text(
                  'Riwayat Pesanan',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Lihat semua transaksi penjualan dan detail pembayaran',
                  style: TextStyle(
                      fontFamily: 'Inter', fontSize: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 24),

                // Tab Switcher
                Container(
                  height: 48,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTabItem('Transaksi', !_isExpensesMode, () => setState(() => _isExpensesMode = false)),
                      _buildTabItem('Pengeluaran', _isExpensesMode, () => setState(() => _isExpensesMode = true)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Filter bar
                if (!_isExpensesMode) ...[
                  _buildFilterBar(state, isTablet, isMobile),
                  const SizedBox(height: 24),
                ],

                // Metric cards
                _buildMetricCards(
                  allTransactions.length,
                  totalOmset,
                  totalPengeluaran,
                  totalOmset - totalPengeluaran,
                  isTablet,
                  isMobile,
                ),
                const SizedBox(height: 24),

                // Table
                if (!_isExpensesMode)
                  _buildTransactionTable(filtered, state.isLoading, isTablet, isMobile)
                else
                  _buildExpenseTable(allExpenses, expensesState.isLoading, isTablet, isMobile),
              ],
            ),
        );
      },
    );
  }

  Widget _buildFilterBar(TransactionsState state, bool isTablet, bool isMobile) {
    final searchWidth = isMobile ? 120 : (isTablet ? 180 : 240);
    
    return Wrap(
      spacing: isMobile ? 8 : 12,
      runSpacing: isMobile ? 8 : 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Search
        SizedBox(
          width: searchWidth.toDouble(),
          height: 40,
          child: TextField(
            controller: _searchController,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Cari ID...',
              hintStyle: const TextStyle(
                  fontFamily: 'Inter', fontSize: 13, color: AppColors.muted),
              prefixIcon:
                  const Icon(Icons.search, size: 18, color: AppColors.muted),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                      },
                      icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
                      splashRadius: 20,
                    ),
              filled: true,
              fillColor: AppColors.searchBoxBg,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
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
                borderSide:
                    const BorderSide(color: AppColors.blue, width: 1.5),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),

        // Status dropdown
        _buildDropdown(
          value: _filterStatus,
          items: _statusOptions,
          onChanged: (v) => setState(() => _filterStatus = v!),
          hint: 'Status',
        ),

        // Metode dropdown
        _buildDropdown(
          value: _filterMetode,
          items: _metodeOptions,
          onChanged: (v) => setState(() => _filterMetode = v!),
          hint: 'Metode',
        ),

        // Refresh button
        if (!isMobile)
          OutlinedButton.icon(
            onPressed: () => ref
                .read(transactionsProvider.notifier)
                .loadTransactions(forceRefresh: true),
            icon: state.isLoading
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.muted))
                : const Icon(Icons.refresh, size: 16, color: AppColors.muted),
            label: const Text(
              'Refresh',
              style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted),
            ),
            style: OutlinedButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              side: const BorderSide(color: AppColors.line),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          )
        else
          IconButton(
            onPressed: () => ref
                .read(transactionsProvider.notifier)
                .loadTransactions(forceRefresh: true),
            icon: state.isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.muted))
                : const Icon(Icons.refresh, size: 18, color: AppColors.muted),
          ),
      ],
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required String hint,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          style: const TextStyle(
              fontFamily: 'Inter', fontSize: 13, color: AppColors.ink),
          items: items
              .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(s,
                        style: const TextStyle(
                            fontFamily: 'Inter', fontSize: 13)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildMetricCards(
      int total, double omset, double pengeluaran, double bersih, bool isTablet, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        late int cardsPerRow;
        if (isMobile) {
          cardsPerRow = 2;
        } else if (isTablet) {
          cardsPerRow = 2;
        } else {
          cardsPerRow = 4;
        }

        final cardWidth = (constraints.maxWidth / cardsPerRow) - ((cardsPerRow - 1) * 14 / cardsPerRow);

        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            SizedBox(
              width: cardWidth,
              child: _metricCard('Total Omset', CurrencyFormatter.formatCompact(omset),
                  Icons.trending_up, AppColors.green, isMobile),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                'Pengeluaran',
                CurrencyFormatter.formatCompact(pengeluaran),
                Icons.account_balance_wallet_outlined,
                Colors.red,
                isMobile,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard('Omset Bersih', CurrencyFormatter.formatCompact(bersih),
                  Icons.auto_graph, AppColors.blue, isMobile),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard('Transaksi', '$total',
                  Icons.receipt_long, AppColors.ink, isMobile),
            ),
          ],
        );
      },
    );
  }

  Widget _metricCard(
      String label, String value, IconData icon, Color color, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: isMobile ? 11 : 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTable(
      List<models.Transaction> transactions, bool isLoading, bool isTablet, bool isMobile) {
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
            child: Text(
              'Daftar Transaksi (${transactions.length})',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: isMobile ? 13 : 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Belum ada transaksi.',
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
              itemCount: transactions.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final t = transactions[index];
                return _buildTransactionMobileCard(t);
              },
            )
          else
            SizedBox(
              width: double.infinity,
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(AppColors.background),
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
                columns: _buildTransactionColumns(isTablet, isMobile),
                rows: transactions.map((t) {
                  final index = transactions.indexOf(t);
                  return DataRow(
                    color: WidgetStateProperty.all(
                      index.isEven
                          ? Colors.transparent
                          : const Color(0xFFFAFAFA),
                    ),
                    cells: _buildTransactionCells(t, isTablet, isMobile),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildTransactionMobileCard(models.Transaction t) {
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
            children: [
              Text(
                '#${t.id.substring(0, 8).toUpperCase()}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blue,
                ),
              ),
              _buildImprovedStatusBadge(t.isSynced, isVoid: t.isVoid),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tanggal',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(t.createdAt),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              _buildMetodeBadge(t.paymentMethod),
            ],
          ),
          const Divider(height: 24, color: AppColors.line),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.format(t.total),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.isVoid ? AppColors.muted : AppColors.green,
                      decoration: t.isVoid ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () => _showDetailDialog(t),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text(
                  'Detail',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<DataColumn> _buildTransactionColumns(bool isTablet, bool isMobile) {
    return [
      const DataColumn(label: Text('ID TRANSAKSI')),
      if (!isTablet && !isMobile) const DataColumn(label: Text('TANGGAL & WAKTU')),
      const DataColumn(label: Text('TOTAL')),
      if (!isTablet && !isMobile) const DataColumn(label: Text('METODE')),
      if (!isTablet && !isMobile) const DataColumn(label: Text('STATUS')),
      const DataColumn(label: Text('AKSI')),
    ];
  }

  List<DataCell> _buildTransactionCells(models.Transaction t, bool isTablet, bool isMobile) {
    final cells = <DataCell>[
      DataCell(Text(
        '#${t.id.substring(0, 8).toUpperCase()}',
        style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
            color: AppColors.blue),
      )),
      if (!isTablet && !isMobile)
        DataCell(Text(
          _formatDate(t.createdAt),
          style: const TextStyle(fontFamily: 'Inter'),
        )),
      DataCell(Text(
        CurrencyFormatter.format(t.total),
        style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            color: AppColors.green),
      )),
      if (!isTablet && !isMobile) DataCell(_buildMetodeBadge(t.paymentMethod)),
      if (!isTablet && !isMobile) DataCell(_buildImprovedStatusBadge(t.isSynced, isVoid: t.isVoid)),
      DataCell(
        InkWell(
          onTap: () => _showDetailDialog(t),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: AppColors.blue.withValues(alpha: 0.2),
              ),
            ),
            child: isMobile
                ? Icon(Icons.visibility, size: 14, color: AppColors.blue)
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility,
                          size: 14, color: AppColors.blue),
                      SizedBox(width: 4),
                      Text(
                        'Detail',
                        style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.blue),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    ];
    return cells;
  }

  Widget _buildImprovedStatusBadge(bool isSynced, {bool isVoid = false}) {
    if (isVoid) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block, size: 12, color: AppColors.error),
            SizedBox(width: 4),
            Text(
              'Void',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isSynced
            ? AppColors.greenSoft
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isSynced ? AppColors.green : const Color(0xFFF59E0B))
              .withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSynced ? Icons.check_circle : Icons.schedule,
            size: 12,
            color: isSynced ? AppColors.green : const Color(0xFFF59E0B),
          ),
          const SizedBox(width: 4),
          Text(
            isSynced ? 'Synced' : 'Pending',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSynced ? AppColors.green : const Color(0xFFF59E0B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetodeBadge(String method) {
    String label;
    IconData icon;
    Color bg;
    Color fg;

    switch (method.toLowerCase()) {
      case 'cash':
        label = 'TUNAI';
        icon = Icons.paid;
        bg = AppColors.blueSoft;
        fg = AppColors.blue;
        break;
      case 'qris':
        label = 'QRIS';
        icon = Icons.qr_code_2;
        bg = AppColors.violetSoft;
        fg = const Color(0xFF7C3AED);
        break;
      case 'transfer':
        label = 'TRANSFER';
        icon = Icons.account_balance;
        bg = AppColors.chipBackground;
        fg = const Color(0xFF1D4ED8);
        break;
      default:
        label = method.toUpperCase();
        icon = Icons.payment;
        bg = AppColors.background;
        fg = AppColors.muted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isActive ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              )
            ] : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppColors.ink : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseTable(List<Expense> expenses, bool isLoading, bool isTablet, bool isMobile) {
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
            child: Text(
              'Daftar Pengeluaran (${expenses.length})',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: isMobile ? 13 : 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (expenses.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'Belum ada data pengeluaran.',
                  style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: AppColors.muted),
                ),
              ),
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
                columnSpacing: 12,
                horizontalMargin: 12,
                columns: const [
                  DataColumn(label: Text('TANGGAL')),
                  DataColumn(label: Text('KATEGORI')),
                  DataColumn(label: Text('DESKRIPSI')),
                  DataColumn(label: Text('JUMLAH')),
                ],
                rows: expenses.map((e) {
                  final index = expenses.indexOf(e);
                  return DataRow(
                    color: WidgetStateProperty.all(
                      index.isEven ? Colors.transparent : const Color(0xFFFAFAFA),
                    ),
                    cells: [
                      DataCell(Text(DateFormat('dd/MM/yyyy').format(e.tanggal))),
                      DataCell(Text(e.kategori, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.blue))),
                      DataCell(Text(e.deskripsi)),
                      DataCell(Text(CurrencyFormatter.format(e.jumlah), style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.red))),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

// Alias for use in MainShell
typedef RiwayatContent = RiwayatScreen;
