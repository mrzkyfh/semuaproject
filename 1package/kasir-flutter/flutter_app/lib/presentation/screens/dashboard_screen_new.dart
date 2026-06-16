import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/dashboard_data.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/app_shell.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);

    return AppShell(
      currentRoute: '/dashboard',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 700;
          final padding = isMobile ? 16.0 : 28.0;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(padding, 24, padding, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section Header
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Dashboard',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Inter',
                            color: AppColors.ink)),
                    const SizedBox(height: 4),
                    Text('Ringkasan performa toko dan metrik penjualan hari ini',
                        style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                            fontFamily: 'Inter')),
                  ],
                ),
                const SizedBox(height: 18),
                if (dashboardState.isLoading)
                  const Center(
                      child: Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator()))
                else if (dashboardState.data != null) ...[
                  _buildMetricsGrid(dashboardState.data!, isMobile),
                  const SizedBox(height: 18),
                  _buildSalesSummary(dashboardState.data!, isMobile),
                  const SizedBox(height: 18),
                  _buildTopProducts(dashboardState.data!, isMobile),
                ] else if (dashboardState.error != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.red, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            dashboardState.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                ref.read(dashboardProvider.notifier).refresh(),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricsGrid(DashboardData data, bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = isMobile
            ? (constraints.maxWidth - 16) / 2
            : (constraints.maxWidth - 48) / 4;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _MetricCard(
                title: 'Omset Hari Ini',
                value: CurrencyFormatter.format(data.totalOmset),
                subtitle: 'Total penjualan kotor',
                width: cardWidth,
                isMobile: isMobile),
            _MetricCard(
                title: 'Total Pengeluaran',
                value: CurrencyFormatter.format(data.totalPengeluaran),
                subtitle: 'Total biaya operasional',
                width: cardWidth,
                isWarning: data.totalPengeluaran > 0,
                isMobile: isMobile),
            _MetricCard(
                title: 'Omset Bersih',
                value: CurrencyFormatter.format(data.omzetBersih),
                subtitle: 'Omset - Pengeluaran',
                width: cardWidth,
                isSuccess: data.omzetBersih > 0,
                isMobile: isMobile),
            _MetricCard(
                title: 'Transaksi',
                value: '${data.totalTransaksi}',
                subtitle:
                    'Rata-rata ${CurrencyFormatter.format(data.rataRataTransaksi)}',
                width: cardWidth,
                isMobile: isMobile),
          ],
        );
      },
    );
  }

  Widget _buildSalesSummary(DashboardData data, bool isMobile) {
    final content = [
      Expanded(
        flex: isMobile ? 0 : 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ringkasan penjualan',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                    color: AppColors.ink)),
            const SizedBox(height: 4),
            Text(
                'Monitor performa toko, tren omset, dan item prioritas dalam satu tampilan ringkas.',
                style: TextStyle(
                    color: AppColors.muted, fontSize: 13, fontFamily: 'Inter')),
            if (isMobile) const SizedBox(height: 20),
          ],
        ),
      ),
      if (!isMobile) const SizedBox(width: 28),
      Expanded(flex: isMobile ? 0 : 5, child: _buildChartBars(data.salesChart)),
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line)),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: content,
            )
          : Row(
              children: content,
            ),
    );
  }

  Widget _buildChartBars(List<SalesData> salesData) {
    if (salesData.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(color: AppColors.chartBg, borderRadius: BorderRadius.circular(8)),
        child: Center(child: Text('Belum ada data', style: TextStyle(color: AppColors.muted))),
      );
    }
    final maxAmount = salesData.fold<double>(0, (max, item) => item.amount > max ? item.amount : max);
    return Container(
      height: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.chartBg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: salesData.map((item) {
          final height = (maxAmount > 0 ? (item.amount / maxAmount) : 0.0) * 148;
          return Expanded(
            child: Container(
              height: height.clamp(24.0, 148.0),
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF10B981), Color(0xFF3B82F6)]),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopProducts(DashboardData data, bool isMobile) {
    final content = [
      Expanded(
        flex: isMobile ? 0 : 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Produk terlaris',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                    color: AppColors.ink)),
            const SizedBox(height: 4),
            Text('Top 10 produk dengan penjualan tertinggi',
                style: TextStyle(
                    color: AppColors.muted, fontSize: 13, fontFamily: 'Inter')),
            if (isMobile) const SizedBox(height: 20),
          ],
        ),
      ),
      if (!isMobile) const SizedBox(width: 28),
      Expanded(
          flex: isMobile ? 0 : 5, child: _buildProductsTable(data.topProducts)),
    ];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line)),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: content,
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: content,
            ),
    );
  }

  Widget _buildProductsTable(List<TopProduct> products) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(1), 2: FlexColumnWidth(2)},
        border: TableBorder(horizontalInside: BorderSide(color: const Color(0xFFEDF2F7))),
        children: [
          TableRow(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEDF2F7)))),
            children: [_buildTableHeader('Produk'), _buildTableHeader('Qty'), _buildTableHeader('Omset')],
          ),
          if (products.isEmpty)
            TableRow(children: [
              Padding(padding: const EdgeInsets.all(32), child: Center(child: Text('Belum ada data penjualan', style: TextStyle(color: AppColors.muted, fontSize: 14)))),
              const SizedBox(), const SizedBox(),
            ])
          else
            ...products.take(10).map((item) => TableRow(children: [
              _buildTableCell(item.nama),
              _buildTableCell('${item.terjual}'),
              _buildTableCell(CurrencyFormatter.format(item.omset)),
            ])).toList(),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(text.toUpperCase(), style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w900, fontFamily: 'Inter', letterSpacing: 0.5)),
  );

  Widget _buildTableCell(String text) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(text, style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.ink)),
  );
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final bool isWarning;
  final bool isSuccess;
  final double width;
  final bool isMobile;

  const _MetricCard(
      {required this.title,
      required this.value,
      required this.subtitle,
      this.isWarning = false,
      this.isSuccess = false,
      required this.width,
      this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    Color bgColor = Colors.white;
    if (isWarning) bgColor = const Color(0xFFFFF8ED);
    if (isSuccess) bgColor = const Color(0xFFF0FDF4);

    return Container(
      width: width,
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style: TextStyle(
                  color: AppColors.muted,
                  fontSize: isMobile ? 12 : 14,
                  fontFamily: 'Inter')),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: TextStyle(
                    fontSize: isMobile ? 24 : 36,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                    color: AppColors.ink)),
          ),
          const SizedBox(height: 8),
          Text(subtitle,
              style: TextStyle(
                  color: AppColors.muted,
                  fontSize: isMobile ? 11 : 13,
                  fontFamily: 'Inter')),
        ],
      ),
    );
  }
}

// Alias for use in MainShell
typedef DashboardContent = DashboardScreen;
