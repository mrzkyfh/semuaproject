import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../providers/expenses_provider.dart';
import '../../data/models/expense.dart';

class PengeluaranScreen extends ConsumerStatefulWidget {
  const PengeluaranScreen({super.key});

  @override
  ConsumerState<PengeluaranScreen> createState() => _PengeluaranScreenState();
}

class _PengeluaranScreenState extends ConsumerState<PengeluaranScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(expensesProvider.notifier).loadExpenses());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expensesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFF),
      body: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pengeluaran',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Inter',
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Catat dan pantau semua pengeluaran operasional Anda',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 14,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddExpenseDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Pengeluaran'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            
            // Stats Row
            Row(
              children: [
                _buildStatCard(
                  'Total Hari Ini',
                  CurrencyFormatter.format(ref.read(expensesProvider.notifier).totalHariIni),
                  Icons.today,
                  AppColors.blue,
                ),
                const SizedBox(width: 20),
                _buildStatCard(
                  'Total Bulan Ini',
                  CurrencyFormatter.format(ref.read(expensesProvider.notifier).totalBulanIni),
                  Icons.calendar_month,
                  AppColors.green,
                ),
                const SizedBox(width: 20),
                _buildStatCard(
                  'Jumlah Transaksi',
                  '${state.expenses.length} Transaksi',
                  Icons.receipt_long,
                  Colors.orange,
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // List Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                border: Border(
                  bottom: BorderSide(color: AppColors.line),
                ),
              ),
              child: Row(
                children: const [
                  Expanded(flex: 2, child: Text('TANGGAL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.muted))),
                  Expanded(flex: 2, child: Text('KATEGORI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.muted))),
                  Expanded(flex: 4, child: Text('DESKRIPSI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.muted))),
                  Expanded(flex: 2, child: Text('JUMLAH', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.muted))),
                  SizedBox(width: 48),
                ],
              ),
            ),
            
            // List Content
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
                ),
                child: state.isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : state.expenses.isEmpty
                    ? Center(child: Text('Belum ada data pengeluaran', style: TextStyle(color: AppColors.muted)))
                    : ListView.separated(
                        itemCount: state.expenses.length,
                        separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.line),
                        itemBuilder: (context, index) {
                          final expense = state.expenses[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    DateFormat('dd MMM yyyy').format(expense.tanggal),
                                    style: const TextStyle(fontSize: 14, fontFamily: 'Inter'),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.blueSoft,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      expense.kategori,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.blue),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 4,
                                  child: Text(
                                    expense.deskripsi,
                                    style: const TextStyle(fontSize: 14, fontFamily: 'Inter', color: AppColors.ink),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    CurrencyFormatter.format(expense.jumlah),
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Inter', color: Colors.red),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                  onPressed: () => _confirmDelete(context, expense),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String kategori = ExpenseKategori.all.first;
    final deskripsiController = TextEditingController();
    final jumlahController = TextEditingController();
    final catatanController = TextEditingController();
    DateTime tanggal = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Tambah Pengeluaran', style: TextStyle(fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: kategori,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: ExpenseKategori.all.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                    onChanged: (v) => setState(() => kategori = v!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: deskripsiController,
                    decoration: const InputDecoration(labelText: 'Deskripsi', hintText: 'Contoh: Bayar Listrik'),
                    validator: (v) => v == null || v.isEmpty ? 'Harus diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: jumlahController,
                    decoration: const InputDecoration(labelText: 'Jumlah (Rp)', hintText: '0'),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? 'Harus diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tanggal'),
                    subtitle: Text(DateFormat('dd MMMM yyyy').format(tanggal)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: tanggal,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => tanggal = picked);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: catatanController,
                    decoration: const InputDecoration(labelText: 'Catatan (Opsional)'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  try {
                    await ref.read(expensesProvider.notifier).addExpense(
                      kategori: kategori,
                      deskripsi: deskripsiController.text,
                      jumlah: double.parse(jumlahController.text.replaceAll('.', '')),
                      tanggal: tanggal,
                      catatan: catatanController.text,
                    );
                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pengeluaran berhasil ditambahkan'),
                          backgroundColor: Color(0xFF10B981),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${e.toString()}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: Colors.white),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Expense expense) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pengeluaran?'),
        content: Text('Apakah Anda yakin ingin menghapus catatan "${expense.deskripsi}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              try {
                await ref.read(expensesProvider.notifier).deleteExpense(expense.id);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pengeluaran berhasil dihapus'),
                      backgroundColor: Color(0xFF10B981),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

typedef PengeluaranContent = PengeluaranScreen;
