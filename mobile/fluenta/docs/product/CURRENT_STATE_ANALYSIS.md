# Analisis Kondisi Aplikasi Saat Ini — Fluenta

> **Dokumen**: Current State Analysis
> **Penulis**: Business Analyst / Product Analyst
> **Tanggal**: 2026-06-19
> **Versi**: 1.0
> **Sumber analisis**: Source code aplikasi (`lib/`), skema Supabase (`SUPABASE_SQL.sql`, `ADMIN_SQL.sql`). Tidak ditemukan `PRODUCT_VISION.md` / `PROJECT_DESCRIPTION.md`, sehingga seluruh temuan diturunkan langsung dari implementasi.

---

## 1. Ringkasan Produk

**Fluenta** adalah aplikasi pembelajaran bahasa (gaya *Duolingo clone*) berbasis **Flutter** dengan backend **Supabase** dan asisten AI dari **Cerebras (llama3.1-8b)**. Fokus saat ini: belajar **Bahasa Inggris untuk penutur Bahasa Indonesia** melalui kuis pilihan ganda, chat penerjemah AI, dan daftar kosakata.

| Aspek | Detail |
|---|---|
| Platform | Android, iOS, Web, macOS, Windows, Linux (Flutter multiplatform) |
| State management | Riverpod (`flutter_riverpod` 3.x) |
| Routing | `go_router` |
| Backend / Auth | Supabase (email–password) |
| AI | Cerebras Chat Completions (`llama3.1-8b`) |
| Animasi | Rive, Lottie |
| Bahasa UI | Bahasa Indonesia |

### Target pengguna (inferred)
- Pelajar/pemula Indonesia yang ingin belajar Bahasa Inggris.
- Pengguna mobile yang menyukai pembelajaran ber-gamifikasi (XP, streak, bintang).
- **Admin/pengelola konten** (peran baru) untuk mengelola soal, kosakata, dan pengguna.

---

## 2. Arsitektur Fitur (Peta Modul)

```
lib/features/
├── auth/         → login, register (Supabase email/password)
├── splash/       → splash screen
├── home/         → dashboard + main layout (bottom nav 5 tab)
├── quiz/         → pemilihan level + layar kuis (lives, stars, XP)
├── chat_ai/      → chat penerjemah AI (Cerebras)
├── vocabulary/   → daftar kosakata + "Kata-kataku"
├── profile/      → statistik, pengaturan, tema, logout
└── admin/        → panel admin (dashboard, user, kosakata, kuis) [BARU]
```

Navigasi utama (`MainLayoutScreen`): **Beranda · Chat · Quiz · Kata · Profil**.

---

## 3. Inventaris Fitur yang Sudah Tersedia

| # | Fitur | Tujuan | Status Implementasi |
|---|---|---|---|
| F1 | **Autentikasi email/password** | Akses akun | ✅ Berfungsi (Supabase) |
| F2 | **Splash screen** | Branding & entry | ✅ |
| F3 | **Dashboard / Beranda** | Ringkasan progres (XP, level, streak, target harian) | ✅ |
| F4 | **Kuis berlevel** | Latihan terjemahan pilihan ganda | ✅ Lives (5), bintang 0–3, XP reward, progress tersimpan |
| F5 | **Chat AI penerjemah** | Terjemah IDN→ENG + tips | ✅ Dengan fallback offline sederhana |
| F6 | **Kosakata** | Belajar kata baru | ⚠️ Hanya data hardcoded; "Kata-kataku" tidak persist |
| F7 | **Profil & Statistik** | Lihat capaian, ganti tema, logout | ⚠️ Sebagian besar menu *coming soon* |
| F8 | **Tema terang/gelap** | Preferensi tampilan | ✅ |
| F9 | **Panel Admin** | Kelola user, kosakata, level & soal, statistik | ✅ Baru ditambahkan (role-based via Supabase) |
| F10 | **Progress kuis tersimpan** | Sinkron bintang & XP antar sesi | ✅ Tabel `quiz_level_progress`, realtime |

---

## 4. Analisis Kelebihan & Kekurangan per Fitur

### F1 — Autentikasi
**Kelebihan**: Sederhana, memakai Supabase Auth yang aman; ada animasi Rive yang menarik di login.
**Kekurangan**:
- Tautan **"Lupa?" (reset password) tidak berfungsi** — hanya teks statis.
- Tidak ada **social login** (Google/Apple) walau avatar Google di-hardcode di profil.
- Tidak ada **verifikasi email** flow yang jelas di UI.
- Tidak ada penangkapan **nama lengkap** saat registrasi (UI menampilkan `full_name` tapi tak diisi).

### F3 — Dashboard
**Kelebihan**: Menampilkan XP, level, streak, target harian dengan visual yang rapi & konsisten dengan design token.
**Kekurangan**: Sebagian aksi cepat belum terhubung; tidak ada ringkasan "lanjutkan belajar" yang kontekstual.

### F4 — Kuis
**Kelebihan**: Mekanik gamifikasi solid (lives, bintang berbasis %, XP), progress tersimpan & realtime, kini **konten dapat dikelola admin** dari DB dengan *fallback* ke data bawaan.
**Kekurangan**:
- **Unlock terlalu longgar**: 1 bintang (skor ≥50%) sudah membuka level berikutnya.
- Hanya satu tipe soal (pilihan ganda terjemahan). Tidak ada listening/speaking/menyusun kalimat.
- Tidak ada **pembahasan akhir** menyeluruh / review soal yang salah.
- Bahasa terkunci Indonesia→Inggris.

### F5 — Chat AI
**Kelebihan**: Persona ramah, format keluaran ringkas (Terjemahan + Tips), ada fallback bila API mati.
**Kekurangan**:
- **API key Cerebras ter-commit** sebagai nilai default di `api_constants.dart` → risiko keamanan.
- Hanya mode **penerjemah**, bukan **percakapan bebas / latihan dialog**.
- Riwayat chat (`chat_history`) ada di service namun pemanfaatannya terbatas.

### F6 — Kosakata
**Kelebihan**: Tampilan kartu kata informatif (pelafalan, definisi, kategori).
**Kekurangan (kritis)**:
- **Tidak tersambung ke Supabase**. Daftar kata **hardcoded** di layar; "Kata-kataku" disimpan di `Set` **in-memory** → **hilang saat aplikasi ditutup**.
- `vocabularyProvider` + tabel `user_vocabulary` sudah ada tetapi **tidak dipakai** layar.
- Tidak ada mekanisme **review/spaced repetition**, tidak ada audio pelafalan.

### F7 — Profil
**Kelebihan**: Statistik ringkas, toggle tema berfungsi.
**Kekurangan**:
- Menu **Notifikasi, Bahasa Target, Privasi = *coming soon***.
- **Avatar di-hardcode** (URL Google yang sama untuk semua pengguna).
- Tidak ada edit profil (nama, foto, target harian).

### F9 — Panel Admin (baru)
**Kelebihan**: CRUD level & soal, kelola role, kelola kosakata (form dinamis), dashboard statistik, dijaga RLS.
**Kekurangan**:
- **Tidak bisa menghapus akun auth** (butuh `service_role`/Edge Function).
- Belum ada audit log, pencarian/paginasi, bulk import (CSV).

---

## 5. Kondisi Teknis & Non-Fungsional

| Area | Temuan |
|---|---|
| **Keamanan** | Cerebras API key & Supabase key hardcoded di source (key Cerebras = secret nyata). Perlu dipindah ke env/secret manager. |
| **Persistensi** | Kosakata & "Kata-kataku" tidak persist. Beberapa state hanya lokal. |
| **Kualitas data** | Konten kuis baru dipindah ke DB; kosakata masih statis. |
| **Observability** | Tidak ada analytics/telemetry/crash reporting. |
| **Pengujian** | Hanya widget test bawaan; belum ada test untuk logika domain (XP, streak, stars). |
| **Notifikasi** | Tidak ada push/local notification (risiko putus streak). |
| **Offline** | Tidak ada dukungan offline/caching. |
| **Aksesibilitas** | Belum ada audit kontras/ukuran font/screen reader. |
| **i18n** | UI hanya Bahasa Indonesia; target belajar hanya Inggris. |

---

## 6. Kesimpulan

Fluenta memiliki **fondasi gamifikasi dan UI yang kuat** serta arsitektur modular yang rapi. Namun terdapat **kesenjangan fungsional kritis** (kosakata tidak persist), **isu keamanan** (API key ter-commit), dan **fitur retensi yang belum ada** (notifikasi, review, sosial). Detail kesenjangan diuraikan di [GAP_ANALYSIS.md](./GAP_ANALYSIS.md) dan rekomendasi di [FEATURE_RECOMMENDATIONS.md](./FEATURE_RECOMMENDATIONS.md).
