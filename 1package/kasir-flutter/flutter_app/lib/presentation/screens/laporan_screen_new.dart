import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/pdf_exporter.dart';
import '../providers/reports_provider.dart';
import '../providers/transactions_provider.dart';

class LaporanScreen extends ConsumerStatefulWidget {
  const LaporanScreen({super.key});

  @override
  ConsumerState<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends ConsumerState<LaporanScreen> {
  String _selectedPeriod = 'Hari ini';
  final List<String> _periods = ['Hari ini', 'Minggu ini', 'Bulan ini'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    // Load transactions first
    ref.read(transactionsProvider.notifier).loadTransactions();
    // Then load reports
    final range = _getDateRange();
    ref.read(reportsProvider.notifier).loadReports(
          startDate: range.$1,
          endDate: range.$2,
        );
  }

  (DateTime, DateTime) _getDateRange() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 'Hari ini':
        return (
          DateTime(now.year, now.month, now.day),
          DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
      case 'Minggu ini':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return (
          DateTime(weekStart.year, weekStart.month, weekStart.day),
          DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
      case 'Bulan ini':
      default:
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
    }
  }

  void _onPeriodChanged(String period) {
    setState(() => _selectedPeriod = period);
    final range = _getDateRange();
    ref.read(reportsProvider.notifier).loadReports(
          startDate: range.$1,
          endDate: range.$2,
        );
  }

  void _exportPdf(BuildContext context) {
    final reportsState = ref.read(reportsProvider);
    final data = reportsState.data;

    if (data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada data untuk diekspor')),
      );
      return;
    }

    // Convert topProducts to Map list
    final topProducts = data.topProducts.map((p) => {
          'name': p.name,
          'quantity': p.quantity,
          'revenue': p.revenue,
        }).toList();

    // Convert dailySales to Map list
    final dailySales = data.dailySales.map((s) => {
          'date': '${s.date.day}/${s.date.month}/${s.date.year}',
          'amount': s.amount,
          'count': s.count,
        }).toList();

    // Determine top payment method
    String metodeTerbanyak = '-';
    if (data.paymentMethods.isNotEmpty) {
      final sorted = data.paymentMethods.entries.toList()
        ..sort((a, b) => b.value.count.compareTo(a.value.count));
      metodeTerbanyak = sorted.first.key;
    }

    PdfExporter.exportLaporan(
      context: context,
      period: _selectedPeriod,
      totalOmset: data.totalRevenue,
      totalTransaksi: data.totalTransactions,
      rataRata: data.averageTransaction,
      metodeTerbanyak: metodeTerbanyak,
      topProducts: topProducts,
      dailySales: dailySales,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportsState = ref.watch(reportsProvider);
    final data = reportsState.data;

    // Determine top payment method
    String topMetode = '-';
    if (data != null && data.paymentMethods.isNotEmpty) {
      final sorted = data.paymentMethods.entries.toList()
        ..sort((a, b) => b.value.count.compareTo(a.value.count));
      topMetode = sorted.first.key.toUpperCase();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;
        final padding = isMobile ? 16.0 : 28.0;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'Laporan Penjualan',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Analisis performa penjualan dan produk terlaris',
                style: TextStyle(
                    fontFamily: 'Inter', fontSize: 14, color: AppColors.muted),
              ),
              const SizedBox(height: 24),

              // Filter bar
              _buildFilterBar(reportsState.isLoading, isMobile),
              const SizedBox(height: 24),

              // Metric cards
              _buildMetricCards(data, topMetode, isMobile),
              const SizedBox(height: 24),

              // Main layout: chart + top products
              _buildMainLayout(data, reportsState.isLoading, isMobile),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterBar(bool isLoading, bool isMobile) {
    final chips = _periods
        .map((p) => GestureDetector(
              onTap: () => _onPeriodChanged(p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedPeriod == p
                      ? AppColors.ink
                      : AppColors.background,
                  border: Border.all(
                    color: _selectedPeriod == p ? AppColors.ink : AppColors.line,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  p,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _selectedPeriod == p ? Colors.white : AppColors.muted,
                  ),
                ),
              ),
            ))
        .toList();

    final actions = [
      OutlinedButton.icon(
        onPressed: isLoading ? null : _loadData,
        icon: isLoading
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      const SizedBox(width: 10),
      ElevatedButton.icon(
        onPressed: () => _exportPdf(context),
        icon: const Icon(Icons.picture_as_pdf, size: 16, color: Colors.white),
        label: const Text(
          'Export PDF',
          style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    ];

    if (isMobile) {
      return Wrap(
        spacing: 8,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [...chips, ...actions],
      );
    }

    return Row(
      children: [
        ...chips.map((c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: c,
            )),
        const Spacer(),
        ...actions,
      ],
    );
  }

  Widget _buildMetricCards(ReportsData? data, String topMetode, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = isMobile 
            ? (constraints.maxWidth - 14) / 2 
            : (constraints.maxWidth - 42) / 4;
            
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                'Total Omset',
                data != null
                    ? CurrencyFormatter.formatCompact(data.totalRevenue)
                    : '-',
                Icons.trending_up,
                AppColors.green,
                isMobile,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                'Total Pengeluaran',
                data != null
                    ? CurrencyFormatter.formatCompact(data.totalExpenses)
                    : '-',
                Icons.account_balance_wallet_outlined,
                Colors.red,
                isMobile,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                'Omset Bersih',
                data != null
                    ? CurrencyFormatter.formatCompact(data.netProfit)
                    : '-',
                Icons.auto_graph,
                AppColors.blue,
                isMobile,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _metricCard(
                'Transaksi',
                data != null ? '${data.totalTransactions}' : '-',
                Icons.receipt_long,
                AppColors.ink,
                isMobile,
              ),
            ),
          ],
        );
      }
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
              Text(
                label,
                style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: isMobile ? 11 : 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted),
              ),
              Container(
                padding: EdgeInsets.all(isMobile ? 4 : 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: isMobile ? 14 : 16, color: color),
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
          ),
        ],
      ),
    );
  }

  Widget _buildMainLayout(ReportsData? data, bool isLoading, bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          _buildChartSection(data, isLoading),
          const SizedBox(height: 20),
          _buildTopProductsSection(data, isLoading, isMobile),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Chart
        Expanded(
          flex: 3,
          child: _buildChartSection(data, isLoading),
        ),
        const SizedBox(width: 20),
        // Top products
        Expanded(
          flex: 2,
          child: _buildTopProductsSection(data, isLoading, isMobile),
        ),
      ],
    );
  }

  Widget _buildChartSection(ReportsData? data, bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.chartBg,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Grafik Omset',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _selectedPeriod,
            style: const TextStyle(
                fontFamily: 'Inter', fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 220,
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : (data == null || data.dailySales.isEmpty)
                    ? const Center(
                        child: Text(
                          'Tidak ada data untuk periode ini',
                          style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              color: AppColors.muted),
                        ),
                      )
                    : _buildLineChart(data),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(ReportsData data) {
    final spots = data.dailySales.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.amount);
    }).toList();

    final maxY = data.dailySales.isEmpty
        ? 100.0
        : data.dailySales
                .map((s) => s.amount)
                .reduce((a, b) => a > b ? a : b) *
            1.2;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.line,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              getTitlesWidget: (value, meta) => Text(
                CurrencyFormatter.formatCompact(value),
                style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    color: AppColors.muted),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.dailySales.length) {
                  return const SizedBox.shrink();
                }
                final date = data.dailySales[idx].date;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${date.day}/${date.month}',
                    style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        color: AppColors.muted),
                  ),
                );
              },
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (data.dailySales.length - 1).toDouble().clamp(0, double.infinity),
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppColors.green,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 4,
                color: AppColors.green,
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.green.withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsSection(ReportsData? data, bool isLoading, bool isMobile) {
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
          const Text(
            'Produk Terlaris',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Berdasarkan total omset',
            style: TextStyle(
                fontFamily: 'Inter', fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (data == null || data.topProducts.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Tidak ada data produk',
                  style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppColors.muted),
                ),
              ),
            )
          else
            Column(
              children: [
                // Table header
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'PRODUK',
                          style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.muted),
                        ),
                      ),
                      SizedBox(
                        width: 50,
                        child: Text(
                          'QTY',
                          style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.muted),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'OMSET',
                          style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.muted),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                ...data.topProducts.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final product = entry.value;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      border: idx < data.topProducts.length - 1
                          ? const Border(
                              bottom: BorderSide(color: AppColors.line))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: idx == 0
                                ? const Color(0xFFFEF3C7)
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              '${idx + 1}',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: idx == 0
                                    ? const Color(0xFFD97706)
                                    : AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: Text(
                            product.name,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(
                          width: 50,
                          child: Text(
                            '${product.quantity}',
                            style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: AppColors.muted),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            CurrencyFormatter.formatCompact(product.revenue),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.green,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
    );
  }
}

// Alias for use in MainShell
typedef LaporanContent = LaporanScreen;
