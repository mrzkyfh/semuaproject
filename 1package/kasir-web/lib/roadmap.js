export const roadmap = [
  {
    number: 1,
    color: "#dfeeff",
    title: "Setup project & database",
    duration: "~1-2 hari",
    sections: [
      {
        title: "Install & Konfigurasi",
        tasks: [
          ["Buat project Next.js: npx create-next-app@latest pos-app", "terminal", true],
          ["Install dependencies: npm i @supabase/supabase-js openai zustand react-hot-toast", "terminal", true],
          ["Buat project di Supabase (supabase.com) → copy URL & anon key ke .env.local", "database", false],
          ["Buat file lib/supabase.js untuk inisialisasi Supabase client", "code", true],
        ],
      },
      {
        title: "Buat Tabel di Supabase SQL Editor",
        tasks: [
          ["Tabel products: id, nama, harga, stok, kategori, gambar_url, created_at", "database", true],
          ["Tabel transactions: id, kasir_id, total, metode_bayar, status, created_at", "database", true],
          ["Tabel transaction_items: id, transaction_id, product_id, qty, harga_satuan, subtotal", "database", true],
          ["Tabel categories: id, nama, warna", "database", true],
          ["Aktifkan Row Level Security (RLS) di semua tabel", "database", true],
        ],
      },
    ],
  },
  {
    number: 2,
    color: "#d9f7ee",
    title: "Autentikasi & layout dasar",
    duration: "~1-2 hari",
    sections: [
      {
        title: "Auth Supabase",
        tasks: [
          ["Halaman login (/login) dengan email + password via Supabase Auth", "UI", true],
          ["Buat middleware.js di root untuk protect semua route selain /login", "code", true],
          ["Auth context/hook: useUser() untuk akses data user di semua halaman", "code", true],
        ],
      },
      {
        title: "Layout & Navigasi",
        tasks: [
          ["Buat layout utama dengan sidebar navigasi: Kasir, Produk, Laporan, AI Assistant", "UI", true],
          ["Halaman dashboard (/) dengan 4 metric card: omset hari ini, transaksi, produk terjual, stok rendah", "UI", true],
        ],
      },
    ],
  },
  {
    number: 3,
    color: "#fff0d7",
    title: "Fitur kasir (core POS)",
    duration: "~3-5 hari",
    sections: [
      {
        title: "Halaman Kasir (/kasir)",
        tasks: [
          ["Grid produk dengan gambar, nama, harga — klik untuk tambah ke keranjang", "UI", true],
          ["Search produk realtime (filter by nama atau scan barcode)", "UI", true],
          ["Filter produk by kategori (tab/chip di atas grid)", "UI", true],
          ["Keranjang belanja: qty +/-, hapus item, subtotal per item", "UI", true],
          ["State keranjang di Zustand store (persist di session)", "code", true],
        ],
      },
      {
        title: "Proses Pembayaran",
        tasks: [
          ["Modal checkout: total, pilih metode bayar (tunai/QRIS/transfer), input uang diterima", "UI", true],
          ["Hitung kembalian otomatis untuk pembayaran tunai", "code", true],
          ["Simpan transaksi + detail item ke Supabase dalam 1 database transaction", "database", true],
          ["Kurangi stok produk otomatis setelah transaksi berhasil (Supabase function/trigger)", "database", true],
          ["Tampilkan struk digital setelah bayar (bisa print atau share)", "UI", false],
        ],
      },
      {
        title: "Manajemen Produk (/produk)",
        tasks: [
          ["CRUD produk: tambah, edit, hapus — form dengan validasi", "code", true],
          ["Upload foto produk ke Supabase Storage", "database", false],
          ["Alert stok rendah (highlight merah kalau stok ≤ batas minimum)", "UI", true],
        ],
      },
    ],
  },
  {
    number: 4,
    color: "#ece9ff",
    title: "Laporan & analitik",
    duration: "~2-3 hari",
    sections: [
      {
        title: "Halaman Laporan (/laporan)",
        tasks: [
          ["Pilih range tanggal (hari ini / minggu ini / bulan ini / custom)", "UI", true],
          ["Grafik omset harian pakai Recharts (line chart)", "UI", true],
          ["Tabel produk terlaris (qty terjual + total omset per produk)", "UI", true],
          ["Ringkasan: total omset, total transaksi, rata-rata per transaksi, metode bayar terbanyak", "UI", true],
          ["Query Supabase dengan aggregate functions (SUM, COUNT, GROUP BY)", "database", true],
          ["Export laporan ke CSV (pakai papaparse)", "code", true],
        ],
      },
    ],
  },
  {
    number: 5,
    color: "#edf9df",
    title: "Integrasi AI (Cerebras)",
    duration: "~2-3 hari",
    sections: [
      {
        title: "Backend AI",
        tasks: [
          ["Daftar Cerebras API key gratis di cloud.cerebras.ai", "AI", false],
          ["Buat API route /api/ai-chat — query ringkasan dari Supabase, kirim ke Cerebras", "AI", true],
          ["Buat Supabase database function/view untuk ringkasan bisnis (omset, stok, terlaris)", "database", true],
          ["Rate limiting sederhana di API route (max 20 req/menit per user)", "code", true],
        ],
      },
      {
        title: "UI Chat AI (/ai-assistant)",
        tasks: [
          ["Komponen chat bubble (user + AI, typing indicator)", "UI", true],
          ["Tombol pertanyaan cepat: omset hari ini, stok mau habis, produk terlaris", "UI", true],
          ["Simpan riwayat chat di localStorage (max 20 pesan terakhir)", "code", true],
        ],
      },
    ],
  },
];
