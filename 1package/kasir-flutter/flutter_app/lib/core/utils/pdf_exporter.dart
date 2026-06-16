import 'package:flutter/material.dart' show BuildContext, ScaffoldMessenger, SnackBar, Text;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../theme/colors.dart';

class PdfExporter {
  /// Generate and preview/print/download a PDF report.
  static Future<void> exportLaporan({
    required BuildContext context,
    required String period,
    required double totalOmset,
    required int totalTransaksi,
    required double rataRata,
    required String metodeTerbanyak,
    required List<Map<String, dynamic>> topProducts,
    required List<Map<String, dynamic>> dailySales,
  }) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          header: (ctx) => _buildHeader(period),
          footer: (ctx) => _buildFooter(ctx),
          build: (ctx) => [
            _buildSummarySection(
              totalOmset: totalOmset,
              totalTransaksi: totalTransaksi,
              rataRata: rataRata,
              metodeTerbanyak: metodeTerbanyak,
            ),
            pw.SizedBox(height: 24),
            _buildTopProductsSection(topProducts),
            if (dailySales.isNotEmpty) ...[
              pw.SizedBox(height: 24),
              _buildDailySalesSection(dailySales),
            ],
          ],
        ),
      );

      // Use printing package - works on web (print dialog) and mobile (share/print)
      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
        name: 'Laporan-$period-${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export PDF gagal: $e')),
        );
      }
    }
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  static pw.Widget _buildHeader(String period) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'OmzetAI',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.black,
                ),
              ),
              pw.Text(
                'Laporan Penjualan – $period',
                style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
              ),
            ],
          ),
          pw.Text(
            _formatDate(DateTime.now()),
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }

  // ── Footer ─────────────────────────────────────────────────────────────────

  static pw.Widget _buildFooter(pw.Context ctx) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('OmzetAI – Smart POS System',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
          pw.Text('Halaman ${ctx.pageNumber} dari ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500)),
        ],
      ),
    );
  }

  // ── Summary ────────────────────────────────────────────────────────────────

  static pw.Widget _buildSummarySection({
    required double totalOmset,
    required int totalTransaksi,
    required double rataRata,
    required String metodeTerbanyak,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Ringkasan',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 12),
        pw.Row(
          children: [
            pw.Expanded(child: _summaryCard('Total Omset', _formatRupiah(totalOmset))),
            pw.SizedBox(width: 12),
            pw.Expanded(child: _summaryCard('Total Transaksi', '$totalTransaksi')),
            pw.SizedBox(width: 12),
            pw.Expanded(child: _summaryCard('Rata-rata', _formatRupiah(rataRata))),
            pw.SizedBox(width: 12),
            pw.Expanded(child: _summaryCard('Metode Terbanyak', metodeTerbanyak.toUpperCase())),
          ],
        ),
      ],
    );
  }

  static pw.Widget _summaryCard(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        color: PdfColors.grey50,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
          pw.SizedBox(height: 4),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.black)),
        ],
      ),
    );
  }

  // ── Top Products ───────────────────────────────────────────────────────────

  static pw.Widget _buildTopProductsSection(List<Map<String, dynamic>> products) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Produk Terlaris',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(1),
            2: const pw.FlexColumnWidth(2),
          },
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                _tableCell('PRODUK', isHeader: true),
                _tableCell('QTY', isHeader: true),
                _tableCell('OMSET', isHeader: true),
              ],
            ),
            // Rows
            if (products.isEmpty)
              pw.TableRow(children: [
                _tableCell('Belum ada data', colspan: 3),
                _tableCell(''),
                _tableCell(''),
              ])
            else
              ...products.take(10).map((p) => pw.TableRow(
                    children: [
                      _tableCell(p['name']?.toString() ?? p['nama']?.toString() ?? '-'),
                      _tableCell((p['quantity'] ?? p['qty'] ?? 0).toString()),
                      _tableCell(_formatRupiah(
                          (p['revenue'] ?? p['total'] ?? 0).toDouble())),
                    ],
                  )),
          ],
        ),
      ],
    );
  }

  // ── Daily Sales ────────────────────────────────────────────────────────────

  static pw.Widget _buildDailySalesSection(List<Map<String, dynamic>> sales) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Penjualan Harian',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          columnWidths: {
            0: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(2),
            2: const pw.FlexColumnWidth(1),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                _tableCell('TANGGAL', isHeader: true),
                _tableCell('OMSET', isHeader: true),
                _tableCell('TRANSAKSI', isHeader: true),
              ],
            ),
            ...sales.map((s) => pw.TableRow(
                  children: [
                    _tableCell(s['date']?.toString() ?? s['tanggal']?.toString() ?? '-'),
                    _tableCell(_formatRupiah((s['amount'] ?? s['omset'] ?? 0).toDouble())),
                    _tableCell((s['count'] ?? 0).toString()),
                  ],
                )),
          ],
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  static pw.Widget _tableCell(String text, {bool isHeader = false, int colspan = 1}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.grey800 : PdfColors.black,
        ),
      ),
    );
  }

  static String _formatRupiah(double value) {
    if (value >= 1000000) {
      return 'Rp ${(value / 1000000).toStringAsFixed(1)}jt';
    } else if (value >= 1000) {
      final s = value.toStringAsFixed(0);
      final result = StringBuffer('Rp ');
      for (int i = 0; i < s.length; i++) {
        if (i > 0 && (s.length - i) % 3 == 0) result.write('.');
        result.write(s[i]);
      }
      return result.toString();
    }
    return 'Rp ${value.toStringAsFixed(0)}';
  }

  static String _formatDate(DateTime dt) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}';
  }
}
