# Gap Analysis — Fluenta

> **Dokumen**: Gap Analysis
> **Tanggal**: 2026-06-19 · **Versi**: 1.0
> **Pendekatan**: Membandingkan *kondisi saat ini* (lihat [CURRENT_STATE_ANALYSIS.md](./CURRENT_STATE_ANALYSIS.md)) dengan *kebutuhan ideal* pengguna & standar kompetitor.

Skala: **Severity** (Kritis / Tinggi / Sedang / Rendah) menggambarkan dampak ke pengguna/bisnis.

---

## 1. Functional Gaps (Kebutuhan User yang Belum Terakomodasi)

| ID | Gap | Kondisi Saat Ini | Kondisi Diharapkan | Severity |
|---|---|---|---|---|
| G-01 | **Kosakata tidak tersimpan** | "Kata-kataku" di `Set` in-memory, daftar kata hardcoded | Tersimpan di `user_vocabulary` (Supabase), sinkron antar perangkat | **Kritis** |
| G-02 | **Reset password tidak ada** | Tautan "Lupa?" statis | Flow reset password via email Supabase | **Tinggi** |
| G-03 | **Tidak ada review/spaced repetition** | Sekali jawab, tidak diulang | Sistem review terjadwal (SRS) untuk kata & soal salah | **Tinggi** |
| G-04 | **Edit profil tidak ada** | Nama & avatar hardcoded | Edit nama, foto, target harian, bahasa | Sedang |
| G-05 | **Tidak ada notifikasi/pengingat** | Tidak ada | Pengingat harian & peringatan streak | **Tinggi** |
| G-06 | **Variasi soal minim** | Hanya pilihan ganda terjemahan | Listening, menyusun kalimat, isian, speaking | Sedang |
| G-07 | **Chat hanya menerjemah** | Mode terjemah 2 baris | Mode percakapan/roleplay + koreksi tata bahasa | Sedang |
| G-08 | **Bahasa target tunggal** | Terkunci IDN→ENG | Pilihan beberapa bahasa/level | Rendah |
| G-09 | **Tidak ada onboarding/placement** | Langsung ke beranda | Onboarding tujuan belajar + tes penempatan | Sedang |
| G-10 | **Tidak ada audio pelafalan** | Teks pelafalan saja | TTS / audio kata & kalimat | Sedang |
| G-11 | **Admin tak bisa hapus akun auth** | Hanya hapus profil+progress | Hapus akun penuh via Edge Function (`service_role`) | Rendah |

---

## 2. UX / UI Gaps

| ID | Gap | Detail | Severity |
|---|---|---|---|
| U-01 | Menu *coming soon* menumpuk | Notifikasi, Bahasa, Privasi belum berfungsi → kesan produk belum jadi | Sedang |
| U-02 | Avatar identik untuk semua user | URL Google hardcoded → membingungkan & tidak personal | Sedang |
| U-03 | Tidak ada empty state bermakna di beberapa layar | Mis. kosakata bila kosong | Rendah |
| U-04 | Tidak ada feedback pembahasan akhir kuis | User tak tahu kesalahan spesifik | Sedang |
| U-05 | Tidak ada indikator loading/skeleton konsisten | Sebagian pakai spinner polos | Rendah |
| U-06 | Aksesibilitas belum diaudit | Kontras, ukuran sentuh, screen reader | Sedang |

---

## 3. Business Process Gaps

| ID | Gap | Dampak Bisnis | Severity |
|---|---|---|---|
| B-01 | **Tidak ada strategi retensi** (notifikasi, streak freeze, reward) | Churn tinggi, streak mudah putus | **Tinggi** |
| B-02 | **Tidak ada analytics/event tracking** | Tidak bisa mengukur funnel, retensi, fitur populer | **Tinggi** |
| B-03 | **Tidak ada monetisasi** | Tidak ada jalur pendapatan (premium, hapus iklan, hearts) | Sedang |
| B-04 | **Tidak ada model pertumbuhan/sosial** | Tidak ada leaderboard, teman, share → minim viralitas | Sedang |
| B-05 | **Manajemen konten terbatas** | Belum ada import massal/CSV, versi konten, audit | Rendah |

---

## 4. Potensi Bug / Usability Issue (dari Pembacaan Kode)

| ID | Temuan | Lokasi | Severity |
|---|---|---|---|
| D-01 | **"Kata-kataku" hilang saat app ditutup** (state in-memory) | `vocabulary_screen.dart` | **Kritis** |
| D-02 | **API key Cerebras ter-commit** sebagai default | `core/constants/api_constants.dart` | **Kritis (keamanan)** |
| D-03 | **`vocabularyProvider`/`user_vocabulary` tidak dipakai** layar kosakata | `vocabulary_screen.dart` | Tinggi |
| D-04 | **Logika streak naif** — increment per hari aktif, tanpa toleransi/freeze; berisiko salah hitung | `user_progress_provider.dart` | Sedang |
| D-05 | **Reset daily XP** bergantung pada `lastActivityDate` & perbedaan hari (rentan zona waktu) | `user_progress_provider.dart` | Sedang |
| D-06 | **Unlock level longgar** (≥50% / 1 bintang membuka berikutnya) | `level_selection_screen.dart` | Rendah |
| D-07 | **Tautan "Lupa?" tanpa handler** | `login_screen.dart` | Sedang |
| D-08 | **Avatar hardcoded** di profil & app bar | `profile_screen.dart` | Rendah |
| D-09 | Bahasa target di profil ("Spanyol Belajar") **tidak mencerminkan** kemampuan nyata | `profile_screen.dart` | Rendah |

---

## 5. Competitor Benchmark

Dibandingkan dengan **Duolingo, Babbel, Memrise, Busuu**:

| Kapabilitas | Duolingo | Babbel | Memrise | **Fluenta** | Status Gap |
|---|:--:|:--:|:--:|:--:|---|
| Kuis ber-gamifikasi (XP, hearts) | ✅ | ✅ | ✅ | ✅ | Setara |
| Streak + **streak freeze** | ✅ | ➖ | ➖ | ⚠️ (streak saja) | Gap |
| **Spaced repetition / review** | ✅ | ✅ | ✅ | ❌ | Gap besar |
| **Leaderboard / liga / sosial** | ✅ | ➖ | ✅ | ❌ | Gap |
| **Notifikasi/pengingat** | ✅ | ✅ | ✅ | ❌ | Gap besar |
| Latihan **listening & speaking** | ✅ | ✅ | ✅ | ❌ | Gap |
| **AI conversation partner** | ✅ (Max) | ✅ | ➖ | ⚠️ (terjemah saja) | Peluang diferensiasi |
| **Placement test / onboarding** | ✅ | ✅ | ✅ | ❌ | Gap |
| Konten **multi-bahasa** | ✅ | ✅ | ✅ | ❌ | Gap |
| **Monetisasi** (premium) | ✅ | ✅ | ✅ | ❌ | Gap |
| Audio pelafalan / TTS | ✅ | ✅ | ✅ | ❌ | Gap |
| **Panel admin konten** | ✅ (internal) | ✅ | ✅ | ✅ | Setara/keunggulan |

### Peluang Diferensiasi Fluenta
1. **AI tutor lokal berbahasa Indonesia** (persona ramah, konteks lokal) — perkuat jadi *conversation partner* sungguhan.
2. **Konten dikelola admin secara fleksibel** sejak awal → cepat tambah materi bertema lokal (UTBK, TOEFL, wawancara kerja).
3. **Gabungan kuis + chat AI** dalam satu alur belajar yang mulus.

---

## 6. Ringkasan Prioritas Gap

```
KRITIS  : G-01, D-01, D-02  (kosakata persist, keamanan API key)
TINGGI  : G-02, G-03, G-05, B-01, B-02, D-03
SEDANG  : G-04, G-06, G-07, G-09, G-10, U-01..U-06, B-03, B-04, D-04, D-05, D-07
RENDAH  : G-08, G-11, B-05, D-06, D-08, D-09
```

Tindak lanjut: lihat [FEATURE_RECOMMENDATIONS.md](./FEATURE_RECOMMENDATIONS.md) dan [PRODUCT_ROADMAP.md](./PRODUCT_ROADMAP.md).
