# Use Cases — Fluenta

> **Dokumen**: Use Case Diagram & Descriptions
> **Tanggal**: 2026-06-19 · **Versi**: 1.0
> Mengacu pada [REQUIREMENTS.md](./REQUIREMENTS.md).

---

## 1. Aktor

| Aktor | Deskripsi |
|---|---|
| **Pelajar (User)** | Pengguna utama yang belajar bahasa. |
| **Admin** | Pengelola konten & pengguna (role `admin`). |
| **Sistem AI (Cerebras)** | Aktor sekunder yang melayani terjemahan/percakapan. |
| **Supabase** | Aktor sekunder: Auth, database, notifikasi email. |

---

## 2. Use Case Diagram (notasi teks)

```
                                   ┌───────────────────────────── Fluenta ─────────────────────────────┐
                                   │                                                                    │
        ┌──────────┐               │   (UC-01) Registrasi/Login                                         │
        │          │───────────────┼──▶(UC-02) Reset Password ───────────────────────────▶ ┌─────────┐ │
        │ Pelajar  │               │   (UC-03) Lihat Dashboard                              │Supabase │ │
        │  (User)  │───────────────┼──▶(UC-04) Mengerjakan Kuis                             └─────────┘ │
        │          │               │   (UC-05) Kelola Kosakata (simpan/hapus)                           │
        │          │───────────────┼──▶(UC-06) Chat AI (terjemah/percakapan) ──────────────▶┌─────────┐ │
        │          │               │   (UC-07) Review Terjadwal (SRS)                       │  AI     │ │
        │          │───────────────┼──▶(UC-08) Edit Profil & Preferensi                     │Cerebras │ │
        │          │               │   (UC-09) Menerima Notifikasi/Pengingat ───────────────└─────────┘ │
        └──────────┘               │   (UC-10) Onboarding & Placement Test                              │
                                   │                                                                    │
        ┌──────────┐               │   (UC-11) Kelola Soal & Level (CRUD)                                │
        │  Admin   │───────────────┼──▶(UC-12) Kelola Kosakata (CRUD)                                    │
        │          │               │   (UC-13) Kelola User & Role                                        │
        │          │───────────────┼──▶(UC-14) Lihat Dashboard Statistik                                 │
        └──────────┘               │   (UC-15) Seed Data Bawaan                                          │
                                   └────────────────────────────────────────────────────────────────────┘
```

---

## 3. Use Case Descriptions

### UC-01 — Registrasi / Login
- **Aktor**: Pelajar · **Prakondisi**: Aplikasi terpasang.
- **Alur utama**:
  1. User membuka aplikasi → splash → login.
  2. User memasukkan email & password (atau mendaftar).
  3. Sistem memvalidasi via Supabase Auth.
  4. Trigger membuat baris `profiles`. Sistem mengarahkan ke beranda.
- **Alur alternatif**: 3a. Kredensial salah → tampilkan pesan error.
- **Pascakondisi**: Sesi terautentikasi. · **Ref**: FR-01, FR-03.

### UC-02 — Reset Password
- **Aktor**: Pelajar · **Prakondisi**: Punya email terdaftar.
- **Alur**: User menekan "Lupa?" → memasukkan email → Supabase mengirim email reset → user mengganti password.
- **Pascakondisi**: Password diperbarui. · **Ref**: FR-02.

### UC-03 — Lihat Dashboard
- **Aktor**: Pelajar.
- **Alur**: Beranda menampilkan XP, level, streak, progres target harian, dan ajakan lanjut belajar.
- **Ref**: FR-23.

### UC-04 — Mengerjakan Kuis
- **Aktor**: Pelajar · **Prakondisi**: Level terbuka.
- **Alur utama**:
  1. User memilih level dari daftar (dibaca dari DB / fallback).
  2. Sistem menampilkan soal satu per satu; user menjawab.
  3. Jawaban salah mengurangi nyawa; sistem menghitung benar.
  4. Di akhir, sistem menghitung bintang & XP, menyimpan progres, membuka level berikutnya bila syarat terpenuhi.
- **Alur alternatif**: 3a. Nyawa habis → layar *game over*.
- **Pascakondisi**: Progres tersimpan (`quiz_level_progress`). · **Ref**: FR-11..FR-15.

### UC-05 — Kelola Kosakata
- **Aktor**: Pelajar.
- **Alur**: User menelusuri kata (dari `words`), menyimpan ke "Kata-kataku" (`user_vocabulary`), atau menghapusnya; opsional memutar audio.
- **Pascakondisi**: Koleksi pribadi **persist**. · **Ref**: FR-06..FR-10.

### UC-06 — Chat AI
- **Aktor**: Pelajar, Sistem AI.
- **Alur**: User mengetik teks → permintaan dikirim via proxy/Edge Function → AI membalas (terjemahan+tips atau percakapan). Bila AI gagal → fallback.
- **Ref**: FR-19..FR-22, FR-20 (keamanan key).

### UC-07 — Review Terjadwal (SRS)
- **Aktor**: Pelajar.
- **Alur**: Sistem menampilkan item yang jatuh tempo (`next_review_at` ≤ sekarang); jawaban memperbarui `mastery` & jadwal berikutnya.
- **Ref**: FR-17, FR-18.

### UC-08 — Edit Profil & Preferensi
- **Aktor**: Pelajar.
- **Alur**: User mengubah nama, foto, target harian, tema; perubahan tersimpan.
- **Ref**: FR-04, NFR-12.

### UC-09 — Menerima Notifikasi/Pengingat
- **Aktor**: Pelajar.
- **Alur**: Sistem menjadwalkan pengingat harian & peringatan streak; user menekan notifikasi → masuk ke sesi belajar.
- **Ref**: FR-24.

### UC-10 — Onboarding & Placement Test
- **Aktor**: Pelajar baru.
- **Alur**: Setelah registrasi pertama, user memilih tujuan belajar & mengerjakan tes singkat → sistem menentukan level awal.
- **Ref**: FR-27.

### UC-11 — Kelola Soal & Level (Admin)
- **Aktor**: Admin · **Prakondisi**: role `admin`.
- **Alur**: Admin membuat/mengubah/menghapus level & soal; perubahan tampil ke user saat membuka kuis.
- **Ref**: FR-28, FR-31.

### UC-12 — Kelola Kosakata (Admin)
- **Aktor**: Admin.
- **Alur**: Admin CRUD entri `words` (form dinamis mengikuti kolom tabel).
- **Ref**: FR-29.

### UC-13 — Kelola User & Role (Admin)
- **Aktor**: Admin.
- **Alur**: Admin melihat daftar user, menjadikan/mencabut admin, menghapus data user (profil+progress).
- **Alur alternatif**: Hapus akun auth penuh → via Edge Function (opsional).
- **Ref**: FR-30, FR-33.

### UC-14 — Lihat Dashboard Statistik (Admin)
- **Aktor**: Admin.
- **Alur**: Menampilkan jumlah user, admin, kosakata, level, soal, level selesai.
- **Ref**: FR-30.

### UC-15 — Seed Data Bawaan (Admin)
- **Aktor**: Admin · **Prakondisi**: Tabel kuis kosong.
- **Alur**: Admin menekan "Seed dari data bawaan" → data contoh dimasukkan ke `quiz_levels`/`quiz_questions`.
- **Ref**: FR-28.

---

## 4. Matriks Use Case ↔ Requirement

| Use Case | Requirement Terkait |
|---|---|
| UC-01, UC-02 | FR-01, FR-02, FR-03 |
| UC-04 | FR-11..FR-16 |
| UC-05 | FR-06..FR-10 |
| UC-06 | FR-19..FR-22 |
| UC-07 | FR-17, FR-18 |
| UC-09 | FR-24 |
| UC-11..UC-15 | FR-28..FR-33 |
