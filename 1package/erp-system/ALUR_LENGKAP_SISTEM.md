# 🔄 Alur Lengkap Sistem ERP Rumah Kue Nuraisah

## 📋 Daftar Isi
1. [Alur Absensi Reguler](#1-alur-absensi-reguler)
2. [Alur Lembur](#2-alur-lembur)
3. [Alur Penggajian](#3-alur-penggajian)
4. [Alur Inventory](#4-alur-inventory)
5. [Alur Data Karyawan](#5-alur-data-karyawan)

---

## 1. Alur Absensi Reguler

### **A. Owner Membuat Sesi QR**
```
┌─────────────┐
│   Owner     │
│   Login     │
└──────┬──────┘
       │
       │ 1. Buka menu "Absensi"
       ▼
┌─────────────────────┐
│ Halaman Absensi     │
│ - Lihat QR aktif    │
│ - Tombol "Buat QR"  │
└──────┬──────────────┘
       │
       │ 2. Klik "Buat QR"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /attendance/   │
│      sessions       │
└──────┬──────────────┘
       │
       │ 3. Generate UUID token
       │ 4. Set expires_at (+24 jam)
       ▼
┌─────────────────────┐
│ Database            │
│ attendance_sessions │
│ - qr_token: UUID    │
│ - expires_at: +24h  │
└──────┬──────────────┘
       │
       │ 5. Return QR data
       ▼
┌─────────────────────┐
│ Frontend            │
│ - Tampil QR Code    │
│ - Tampil Token      │
│ - Tampil Expired    │
└─────────────────────┘
```

### **B. Karyawan Check-in**
```
┌─────────────┐
│  Karyawan   │
│   Login     │
└──────┬──────┘
       │
       │ 1. Buka menu "Absensi"
       ▼
┌─────────────────────┐
│ Halaman Absensi     │
│ - Lihat QR aktif    │
│ - Form input token  │
└──────┬──────────────┘
       │
       │ 2. Scan QR / Input token
       │ 3. Klik "Check-in"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /attendance/   │
│      check-in       │
└──────┬──────────────┘
       │
       │ 4. Validasi token
       │ 5. Cek sudah check-in?
       │ 6. Cek keterlambatan
       ▼
┌─────────────────────┐
│ Business Logic      │
│ - Jam kerja: 08:00  │
│ - Toleransi: 15 min │
│ - Check-in: 08:20   │
│ → Status: TELAT     │
└──────┬──────────────┘
       │
       │ 7. Simpan log
       │ 8. Auto denda (jika telat)
       ▼
┌─────────────────────┐
│ Database            │
│ attendance_logs     │
│ - status: telat     │
│ - check_in_at: now  │
│                     │
│ employee_fines      │
│ - amount: 10000     │
└──────┬──────────────┘
       │
       │ 9. Broadcast realtime
       ▼
┌─────────────────────┐
│ Supabase Realtime   │
│ → Update semua      │
│   client            │
└─────────────────────┘
```

### **C. Karyawan Check-out**
```
┌─────────────┐
│  Karyawan   │
└──────┬──────┘
       │
       │ 1. Klik "Check-out"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /attendance/   │
│      check-out      │
└──────┬──────────────┘
       │
       │ 2. Cari log check-in hari ini
       │ 3. Update check_out_at
       ▼
┌─────────────────────┐
│ Database            │
│ attendance_logs     │
│ - check_out_at: now │
└──────┬──────────────┘
       │
       │ 4. Hitung jam kerja
       ▼
┌─────────────────────┐
│ Calculation         │
│ check_out - check_in│
│ = total hours       │
└─────────────────────┘
```

---

## 2. Alur Lembur

### **A. Karyawan Mulai Lembur**
```
┌─────────────┐
│  Karyawan   │
│   Login     │
└──────┬──────┘
       │
       │ 1. Buka menu "Lembur"
       ▼
┌─────────────────────┐
│ Halaman Lembur      │
│ - Summary cards     │
│ - Form mulai lembur │
└──────┬──────────────┘
       │
       │ 2. Isi alasan lembur
       │ 3. Klik "Mulai Lembur"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /overtime/start│
└──────┬──────────────┘
       │
       │ 4. Validasi alasan
       │ 5. Cek sesi aktif?
       ▼
┌─────────────────────┐
│ Database            │
│ overtime_logs       │
│ - start_time: now   │
│ - status: pending   │
│ - end_time: null    │
└──────┬──────────────┘
       │
       │ 6. Return data
       ▼
┌─────────────────────┐
│ Frontend            │
│ - Card "Sesi Aktif" │
│ - Animasi pulse     │
│ - Tombol "Selesai"  │
└─────────────────────┘
```

### **B. Karyawan Selesai Lembur**
```
┌─────────────┐
│  Karyawan   │
└──────┬──────┘
       │
       │ 1. Klik "Selesai Lembur"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /overtime/end  │
└──────┬──────────────┘
       │
       │ 2. Cari sesi aktif
       │ 3. Update end_time
       │ 4. Hitung total_hours
       ▼
┌─────────────────────┐
│ Calculation         │
│ end - start = hours │
│ 20:30 - 18:00 = 2.5 │
└──────┬──────────────┘
       │
       │ 5. Simpan total_hours
       ▼
┌─────────────────────┐
│ Database            │
│ overtime_logs       │
│ - end_time: now     │
│ - total_hours: 2.5  │
│ - status: pending   │
└──────┬──────────────┘
       │
       │ 6. Ambil upah lembur
       ▼
┌─────────────────────┐
│ employee_salary_    │
│ components          │
│ - amount: 20000     │
│ (custom per karyawan)│
└──────┬──────────────┘
       │
       │ 7. Hitung pendapatan
       ▼
┌─────────────────────┐
│ Calculation         │
│ 2.5 × 20000 = 50000 │
└──────┬──────────────┘
       │
       │ 8. Return data
       ▼
┌─────────────────────┐
│ Frontend            │
│ - Tabel update      │
│ - Status: Pending   │
│ - Pendapatan: 50000 │
│   (belum confirmed) │
└─────────────────────┘
```

### **C. Owner Approve Lembur**
```
┌─────────────┐
│   Owner     │
│   Login     │
└──────┬──────┘
       │
       │ 1. Buka menu "Lembur"
       ▼
┌─────────────────────┐
│ Halaman Lembur      │
│ - Stats cards       │
│ - Filter buttons    │
│ - Tabel semua lembur│
└──────┬──────────────┘
       │
       │ 2. Klik filter "Pending"
       ▼
┌─────────────────────┐
│ Backend             │
│ GET /overtime       │
│ ?status=pending     │
└──────┬──────────────┘
       │
       │ 3. Return pending logs
       ▼
┌─────────────────────┐
│ Frontend            │
│ - Tampil 5 pending  │
│ - Tombol "Setuju"   │
│ - Tombol "Tolak"    │
└──────┬──────────────┘
       │
       │ 4. Review lembur
       │ 5. Klik "Setuju"
       ▼
┌─────────────────────┐
│ Backend             │
│ PATCH /overtime/:id/│
│       approve       │
└──────┬──────────────┘
       │
       │ 6. Update status
       │ 7. Set approved_by
       │ 8. Set approved_at
       ▼
┌─────────────────────┐
│ Database            │
│ overtime_logs       │
│ - status: approved  │
│ - approved_by: owner│
│ - approved_at: now  │
└──────┬──────────────┘
       │
       │ 9. Return data
       ▼
┌─────────────────────┐
│ Frontend            │
│ - Status: Disetujui │
│ - Pendapatan: 50000 │
│   (confirmed)       │
│ - Tombol hilang     │
└─────────────────────┘
```

---

## 3. Alur Penggajian

### **A. Owner Proses Gaji Bulanan**
```
┌─────────────┐
│   Owner     │
│   Login     │
└──────┬──────┘
       │
       │ 1. Buka menu "Penggajian"
       ▼
┌─────────────────────┐
│ Halaman Penggajian  │
│ - Pilih bulan/tahun │
│ - Tombol "Proses"   │
└──────┬──────────────┘
       │
       │ 2. Pilih Januari 2025
       │ 3. Klik "Proses Gaji"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /payroll/      │
│      process        │
└──────┬──────────────┘
       │
       │ 4. Loop semua karyawan aktif
       ▼
┌─────────────────────┐
│ For Each Employee   │
└──────┬──────────────┘
       │
       ├─────────────────────────────┐
       │                             │
       ▼                             ▼
┌──────────────┐            ┌──────────────┐
│ Hitung       │            │ Hitung       │
│ Kehadiran    │            │ Lembur       │
└──────┬───────┘            └──────┬───────┘
       │                             │
       │ Query attendance_logs       │ Query overtime_logs
       │ status: hadir, telat        │ status: approved
       │ range: Jan 2025             │ range: Jan 2025
       │                             │
       ▼                             ▼
┌──────────────┐            ┌──────────────┐
│ Count: 22    │            │ Sum: 5 jam   │
│ Hours: 198   │            │              │
└──────┬───────┘            └──────┬───────┘
       │                             │
       └─────────────┬───────────────┘
                     │
                     ▼
            ┌─────────────────┐
            │ Ambil Komponen  │
            │ Gaji Karyawan   │
            └────────┬────────┘
                     │
                     │ Query employee_salary_components
                     ▼
            ┌─────────────────┐
            │ Komponen:       │
            │ 1. Gaji Pokok   │
            │    per_kehadiran│
            │ 2. Uang Makan   │
            │    per_kehadiran│
            │ 3. Uang Lembur  │
            │    per_jam_lembur│
            └────────┬────────┘
                     │
                     │ 5. Hitung setiap komponen
                     ▼
            ┌─────────────────┐
            │ Calculation     │
            │ - Gaji: 22×100k │
            │   = 2.200.000   │
            │ - Makan: 22×15k │
            │   = 330.000     │
            │ - Lembur: 5×20k │
            │   = 100.000     │
            │ Total: 2.630.000│
            └────────┬────────┘
                     │
                     │ 6. Kurangi potongan
                     ▼
            ┌─────────────────┐
            │ Deductions      │
            │ - Denda: 10.000 │
            │ Net: 2.620.000  │
            └────────┬────────┘
                     │
                     │ 7. Simpan payroll_details
                     │ 8. Simpan payroll_items
                     ▼
            ┌─────────────────┐
            │ Database        │
            │ payroll_details │
            │ payroll_items   │
            └────────┬────────┘
                     │
                     │ 9. Update period status
                     ▼
            ┌─────────────────┐
            │ payroll_periods │
            │ status: processed│
            └────────┬────────┘
                     │
                     │ 10. Return data
                     ▼
            ┌─────────────────┐
            │ Frontend        │
            │ - Tampil slip   │
            │ - Breakdown     │
            │ - Tombol "Bayar"│
            └─────────────────┘
```

### **B. Owner Bayar Gaji**
```
┌─────────────┐
│   Owner     │
└──────┬──────┘
       │
       │ 1. Review slip gaji
       │ 2. Klik "Tandai Dibayar"
       ▼
┌─────────────────────┐
│ Backend             │
│ PATCH /payroll/     │
│       :id/pay       │
└──────┬──────────────┘
       │
       │ 3. Update is_paid
       │ 4. Set paid_at
       │ 5. Set paid_by
       ▼
┌─────────────────────┐
│ Database            │
│ payroll_details     │
│ - is_paid: true     │
│ - paid_at: now      │
│ - paid_by: owner    │
└──────┬──────────────┘
       │
       │ 6. Return data
       ▼
┌─────────────────────┐
│ Frontend            │
│ - Badge "Dibayar"   │
│ - Tombol disabled   │
└─────────────────────┘
```

---

## 4. Alur Inventory

### **A. Tambah Item Baru**
```
┌─────────────┐
│ Owner/      │
│ Karyawan    │
└──────┬──────┘
       │
       │ 1. Buka "Inventori" → "Tambah Item"
       ▼
┌─────────────────────┐
│ Form Tambah Item    │
│ - Nama              │
│ - Kategori          │
│ - Unit              │
│ - Stok awal         │
│ - Min stok          │
└──────┬──────────────┘
       │
       │ 2. Isi form
       │ 3. Klik "Simpan"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /inventory/    │
│      items          │
└──────┬──────────────┘
       │
       │ 4. Validasi data
       │ 5. Simpan item
       ▼
┌─────────────────────┐
│ Database            │
│ inventory_items     │
│ - name: Tepung      │
│ - current_stock: 50 │
│ - min_stock: 10     │
└─────────────────────┘
```

### **B. Pembelian Stok**
```
┌─────────────┐
│ Owner/      │
│ Karyawan    │
└──────┬──────┘
       │
       │ 1. Buka "Inventori" → "Pembelian Stok"
       ▼
┌─────────────────────┐
│ Form Pembelian      │
│ - Supplier          │
│ - Tanggal           │
│ - Items (multiple)  │
└──────┬──────────────┘
       │
       │ 2. Pilih supplier
       │ 3. Tambah item:
       │    - Tepung: 100kg @ 10.000
       │    - Gula: 50kg @ 15.000
       │ 4. Klik "Simpan"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /inventory/    │
│      purchases      │
└──────┬──────────────┘
       │
       │ 5. Simpan purchase
       │ 6. Simpan purchase_items
       │ 7. Update stock
       ▼
┌─────────────────────┐
│ Database            │
│ stock_purchases     │
│ - total: 1.750.000  │
│                     │
│ stock_purchase_items│
│ - Tepung: 100kg     │
│ - Gula: 50kg        │
│                     │
│ inventory_items     │
│ - Tepung: 50→150    │
│ - Gula: 20→70       │
└─────────────────────┘
```

### **C. Penggunaan Stok**
```
┌─────────────┐
│ Owner/      │
│ Karyawan    │
└──────┬──────┘
       │
       │ 1. Buka "Inventori" → "Penggunaan Stok"
       ▼
┌─────────────────────┐
│ Form Penggunaan     │
│ - Item              │
│ - Qty               │
│ - Alasan            │
└──────┬──────────────┘
       │
       │ 2. Pilih Tepung
       │ 3. Qty: 20kg
       │ 4. Alasan: "Produksi kue"
       │ 5. Klik "Simpan"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /inventory/    │
│      usages         │
└──────┬──────────────┘
       │
       │ 6. Validasi stok cukup?
       │ 7. Simpan usage
       │ 8. Kurangi stock
       ▼
┌─────────────────────┐
│ Database            │
│ stock_usages        │
│ - item: Tepung      │
│ - qty: 20           │
│                     │
│ inventory_items     │
│ - Tepung: 150→130   │
└─────────────────────┘
```

---

## 5. Alur Data Karyawan

### **A. Tambah Karyawan Baru**
```
┌─────────────┐
│   Owner     │
└──────┬──────┘
       │
       │ 1. Buka "Karyawan" → "Data Karyawan"
       │ 2. Klik "Tambah Karyawan"
       ▼
┌─────────────────────┐
│ Form Karyawan       │
│ - Email             │
│ - Nama lengkap      │
│ - NIK               │
│ - Posisi            │
│ - Tipe gaji         │
└──────┬──────────────┘
       │
       │ 3. Isi form
       │ 4. Klik "Simpan"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /employees     │
└──────┬──────────────┘
       │
       │ 5. Buat user di Supabase Auth
       │ 6. Buat profile
       │ 7. Buat employee
       ▼
┌─────────────────────┐
│ Database            │
│ auth.users          │
│ - email             │
│                     │
│ profiles            │
│ - full_name         │
│ - role: karyawan    │
│                     │
│ employees           │
│ - profile_id        │
│ - salary_type       │
└─────────────────────┘
```

### **B. Atur Gaji Karyawan**
```
┌─────────────┐
│   Owner     │
└──────┬──────┘
       │
       │ 1. Klik karyawan
       │ 2. Klik "Atur Gaji"
       ▼
┌─────────────────────┐
│ Modal Atur Gaji     │
│ - Gaji Pokok        │
│ - Uang Makan        │
│ - Uang Lembur       │
│ - Tunjangan         │
└──────┬──────────────┘
       │
       │ 3. Set custom amount:
       │    - Gaji Pokok: 150.000
       │    - Uang Lembur: 25.000
       │ 4. Klik "Simpan"
       ▼
┌─────────────────────┐
│ Backend             │
│ POST /employees/:id/│
│      salary-config  │
└──────┬──────────────┘
       │
       │ 5. Upsert components
       ▼
┌─────────────────────┐
│ Database            │
│ employee_salary_    │
│ components          │
│ - Gaji: 150.000     │
│ - Lembur: 25.000    │
└─────────────────────┘
```

---

## 🎯 Summary Alur Lengkap

### **Daily Operations:**
1. **Pagi:** Owner buat QR → Karyawan check-in
2. **Siang:** Karyawan check-out
3. **Sore:** Karyawan mulai lembur (jika ada)
4. **Malam:** Karyawan selesai lembur
5. **Owner:** Review & approve lembur

### **Weekly Operations:**
1. **Inventory:** Cek stok, pembelian jika perlu
2. **Lembur:** Review pending lembur
3. **Absensi:** Monitor kehadiran

### **Monthly Operations:**
1. **Akhir bulan:** Owner proses gaji
2. **Review:** Cek breakdown gaji
3. **Bayar:** Tandai gaji dibayar
4. **Report:** Export slip gaji

### **Data Flow:**
```
Absensi → Kehadiran harian → Gaji per hari
Lembur → Jam tambahan → Upah lembur (approved)
Inventory → Stok barang → Laporan pengeluaran
Karyawan → Data master → Konfigurasi gaji
```

**Semua terintegrasi dan otomatis!** 🎉
