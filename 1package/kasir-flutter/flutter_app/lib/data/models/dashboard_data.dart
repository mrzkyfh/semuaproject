class DashboardData {
  final double totalOmset;
  final double totalPengeluaran;
  final double omzetBersih;
  final int totalTransaksi;
  final double rataRataTransaksi;
  final int totalProduk;
  final List<TopProduct> topProducts;
  final List<SalesData> salesChart;
  final DateTime lastUpdated;

  DashboardData({
    required this.totalOmset,
    this.totalPengeluaran = 0,
    this.omzetBersih = 0,
    required this.totalTransaksi,
    required this.rataRataTransaksi,
    required this.totalProduk,
    required this.topProducts,
    required this.salesChart,
    required this.lastUpdated,
  });

  // From JSON
  factory DashboardData.fromJson(Map<String, dynamic> json) {
    // Support both API formats: omset_hari_ini (backend) and total_omset (cache)
    final omset = (json['omset_hari_ini'] ?? json['total_omset']);
    final transaksi = (json['transaksi_hari_ini'] ?? json['total_transaksi']);
    final rataRata = (json['rata_rata_transaksi']);
    final totalProduk = (json['total_produk'] ?? 0);

    // Parse produk_terlaris from backend format
    List<TopProduct> topProducts = [];
    final produkTerlaris = json['produk_terlaris'];
    if (produkTerlaris is List) {
      topProducts = produkTerlaris.map((item) => TopProduct.fromJson(item)).toList();
    }

    // Parse salesChart - backend uses {tanggal, omset}, we use {date, amount}
    List<SalesData> salesChart = [];
    final rawChart = json['salesChart'] ?? json['sales_chart'];
    if (rawChart is List) {
      salesChart = rawChart.map((item) => SalesData.fromJson(item)).toList();
    }

    return DashboardData(
      totalOmset: (omset is int) ? omset.toDouble() : (omset as num?)?.toDouble() ?? 0.0,
      totalPengeluaran: (json['total_pengeluaran'] is num) ? (json['total_pengeluaran'] as num).toDouble() : 0.0,
      omzetBersih: (json['omzet_bersih'] is num) ? (json['omzet_bersih'] as num).toDouble() : 0.0,
      totalTransaksi: (transaksi is int) ? transaksi : (transaksi as num?)?.toInt() ?? 0,
      rataRataTransaksi: (rataRata is int) ? rataRata.toDouble() : (rataRata as num?)?.toDouble() ?? 0.0,
      totalProduk: (totalProduk is int) ? totalProduk : (totalProduk as num?)?.toInt() ?? 0,
      topProducts: topProducts,
      salesChart: salesChart,
      lastUpdated: DateTime.now(),
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'total_omset': totalOmset,
      'total_pengeluaran': totalPengeluaran,
      'omzet_bersih': omzetBersih,
      'total_transaksi': totalTransaksi,
      'rata_rata_transaksi': rataRataTransaksi,
      'total_produk': totalProduk,
      'top_products': topProducts.map((item) => item.toJson()).toList(),
      'sales_chart': salesChart.map((item) => item.toJson()).toList(),
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'DashboardData(omset: $totalOmset, transaksi: $totalTransaksi)';
  }
}

class TopProduct {
  final String nama;
  final int terjual;
  final double omset;

  TopProduct({
    required this.nama,
    required this.terjual,
    required this.omset,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    // Support both formats:
    // Backend: {nama, qty_terjual/qty, total_omset/total}
    // Cache: {nama, terjual, omset}
    final terjual = json['terjual'] ?? json['qty_terjual'] ?? json['qty'] ?? 0;
    final omset = json['omset'] ?? json['total_omset'] ?? json['total'] ?? 0;
    return TopProduct(
      nama: json['nama']?.toString() ?? '',
      terjual: (terjual is int) ? terjual : (terjual as num?)?.toInt() ?? 0,
      omset: (omset is int) ? omset.toDouble() : (omset as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'terjual': terjual,
      'omset': omset,
    };
  }
}

class SalesData {
  final String date;
  final double amount;

  SalesData({
    required this.date,
    required this.amount,
  });

  factory SalesData.fromJson(Map<String, dynamic> json) {
    // Support both formats:
    // Backend: {tanggal, omset}
    // Cache: {date, amount}
    final date = json['date'] ?? json['tanggal'] ?? '';
    final amount = json['amount'] ?? json['omset'] ?? 0;
    return SalesData(
      date: date.toString(),
      amount: (amount is int) ? amount.toDouble() : (amount as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'amount': amount,
    };
  }
}
