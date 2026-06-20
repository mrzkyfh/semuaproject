# Feature Recommendations — Fluenta

> **Dokumen**: Feature Recommendations
> **Tanggal**: 2026-06-19 · **Versi**: 1.0
> **Basis**: [GAP_ANALYSIS.md](./GAP_ANALYSIS.md). Setiap rekomendasi menyertakan *business rationale* dan estimasi **Impact/Effort**.

Metode prioritas: **Impact × Effort** (kualitatif) + catatan **RICE** ringkas. Effort: S (≤1 minggu), M (1–3 minggu), L (>3 minggu).

---

## 1. High Priority — Dampak Besar

### R-01. Perbaikan & Persistensi Kosakata (sambungkan ke Supabase)
- **Masalah**: Kosakata hardcoded; "Kata-kataku" hilang saat app ditutup (G-01, D-01, D-03).
- **Solusi**: Pindahkan daftar kata ke tabel `words` (sudah ada + admin CRUD) dan simpan kata pilihan user ke `user_vocabulary`. Gunakan `vocabularyProvider` yang sudah ada.
- **Business rationale**: Memperbaiki fungsi inti yang rusak; tanpa ini fitur "Kata" tidak bernilai. Mendukung retensi (koleksi pribadi).
- **Impact**: Tinggi · **Effort**: M.

### R-02. Amankan Kredensial (API Key Management)
- **Masalah**: API key Cerebras ter-commit (D-02).
- **Solusi**: Pindahkan ke `--dart-define`/env saat build, rotasi key yang bocor, proxy panggilan AI lewat Edge Function agar key tak ada di klien.
- **Business rationale**: Mencegah penyalahgunaan kuota & biaya, menjaga reputasi & keamanan.
- **Impact**: Tinggi · **Effort**: S–M.

### R-03. Notifikasi & Pengingat Belajar (Retensi)
- **Solusi**: Local notification harian + peringatan "streak akan hilang". Opsional push (FCM).
- **Business rationale**: Pendorong retensi #1 di kategori ini (B-01). Menaikkan DAU & streak.
- **Impact**: Tinggi · **Effort**: M.

### R-04. Sistem Review / Spaced Repetition (SRS)
- **Solusi**: Antrian review kata & soal yang pernah salah, dijadwalkan (algoritma SM-2 sederhana). Tambah kolom `mastery`/`next_review_at` di `user_vocabulary`.
- **Business rationale**: Inti efektivitas belajar (G-03); pembeda kualitas vs. kuis sekali jalan.
- **Impact**: Tinggi · **Effort**: L.

### R-05. Reset Password & Edit Profil
- **Solusi**: Aktifkan flow reset password Supabase; layar edit nama/foto/target harian (G-02, G-04).
- **Business rationale**: Higienis akun; mengurangi user terkunci & tiket support.
- **Impact**: Sedang–Tinggi · **Effort**: S–M.

### R-06. Analytics & Event Tracking
- **Solusi**: Integrasi analytics (mis. Firebase/PostHog) untuk event funnel (register, mulai kuis, selesai level, streak).
- **Business rationale**: Tanpa data, prioritas produk menebak (B-02). Wajib untuk iterasi.
- **Impact**: Tinggi · **Effort**: S–M.

---

## 2. Medium Priority — Fitur Pendukung

### R-07. AI Conversation Partner (perluasan Chat)
- **Solusi**: Mode percakapan/roleplay + koreksi tata bahasa, selain mode terjemah (G-07).
- **Rationale**: Diferensiasi utama Fluenta; manfaatkan AI yang sudah ada.
- **Impact**: Tinggi · **Effort**: M.

### R-08. Variasi Tipe Soal
- **Solusi**: Listening (TTS), menyusun kalimat, isian, benar/salah (G-06).
- **Rationale**: Mengurangi kebosanan, melatih lebih banyak skill.
- **Impact**: Sedang · **Effort**: M–L.

### R-09. Onboarding + Placement Test
- **Solusi**: Wizard tujuan belajar + tes singkat penempatan level (G-09).
- **Rationale**: Aktivasi & personalisasi awal yang lebih baik.
- **Impact**: Sedang · **Effort**: M.

### R-10. Audio Pelafalan (TTS)
- **Solusi**: Putar audio kata/kalimat (G-10).
- **Rationale**: Melatih listening & pelafalan.
- **Impact**: Sedang · **Effort**: S–M.

### R-11. Gamifikasi Lanjutan: Achievements & Streak Freeze
- **Solusi**: Badge pencapaian, streak freeze, perbaiki logika streak/daily reset (D-04, D-05).
- **Rationale**: Memperkuat habit loop & retensi.
- **Impact**: Sedang · **Effort**: M.

### R-12. Penyempurnaan Panel Admin
- **Solusi**: Pencarian + paginasi, import CSV soal/kata, audit log, hapus akun via Edge Function (G-11, B-05).
- **Rationale**: Skala operasi konten & tata kelola.
- **Impact**: Sedang · **Effort**: M.

---

## 3. Low Priority — Nice to Have

| ID | Fitur | Rationale | Effort |
|---|---|---|---|
| R-13 | **Leaderboard / liga mingguan** | Motivasi sosial & viralitas (B-04) | M |
| R-14 | **Konten multi-bahasa** | Ekspansi pasar (G-08) | L |
| R-15 | **Monetisasi premium** (hearts/no-ads/konten premium) | Pendapatan (B-03) | L |
| R-16 | **Mode offline / caching** | Belajar tanpa internet | M |
| R-17 | **Cerita/dialog tematik (UTBK, kerja, travel)** | Konten lokal sebagai diferensiasi | M |
| R-18 | **Audit aksesibilitas** (kontras, screen reader) | Inklusivitas & kualitas (U-06) | S–M |

---

## 4. Matriks Impact vs Effort

```
        IMPACT TINGGI
            │  R-01  R-03  R-04        R-07
            │  R-02  R-05  R-06
   EFFORT   │                          R-08  R-14
   RENDAH ──┼───────────────────────────────── EFFORT TINGGI
            │  R-10  R-18   R-09 R-11 R-12     R-15  R-16
            │              R-13 R-17
        IMPACT RENDAH
```

**Quick wins (Impact tinggi, Effort rendah–sedang)**: R-02, R-05, R-06, R-10.
**Big bets (Impact tinggi, Effort besar)**: R-04 (SRS), R-07 (AI partner).

---

## 5. Rekomendasi Urutan Eksekusi

1. **Stabilkan & amankan** → R-01, R-02 (perbaiki yang rusak/berisiko).
2. **Dorong retensi & ukur** → R-03, R-06, R-05.
3. **Tingkatkan efektivitas belajar** → R-04, R-07, R-08.
4. **Skala & diferensiasi** → R-09..R-18.

Detail tahapan ada di [PRODUCT_ROADMAP.md](./PRODUCT_ROADMAP.md). Requirement teknis di [REQUIREMENTS.md](./REQUIREMENTS.md).
