# Product Roadmap — Fluenta

> **Dokumen**: Product Roadmap
> **Tanggal**: 2026-06-19 · **Versi**: 1.0
> **Basis**: [FEATURE_RECOMMENDATIONS.md](./FEATURE_RECOMMENDATIONS.md), [REQUIREMENTS.md](./REQUIREMENTS.md), [USER_STORIES.md](./USER_STORIES.md).
> Estimasi durasi mengasumsikan **1 tim kecil (1–2 developer Flutter + 1 backend/Supabase paruh waktu)**. Durasi indikatif, bukan komitmen.

---

## 1. Prinsip Prioritas

1. **Perbaiki yang rusak/berisiko dulu** (kosakata persist, keamanan key).
2. **Bangun mesin retensi & pengukuran** sebelum menambah fitur besar.
3. **Tingkatkan efektivitas belajar** (SRS, AI partner) sebagai diferensiasi.
4. **Skala & monetisasi** setelah retensi terbukti.

---

## 2. Tema per Fase

| Fase | Tema | Tujuan Utama (Outcome) |
|---|---|---|
| **Fase 0** | Stabilisasi & Keamanan | Fungsi inti utuh, tidak ada secret bocor |
| **Fase 1** | Retensi & Pengukuran | Naikkan D1/D7 retention, mulai data-driven |
| **Fase 2** | Efektivitas Belajar | Tingkatkan hasil belajar & engagement |
| **Fase 3** | Pertumbuhan & Skala | Sosial, multi-bahasa, monetisasi |

---

## 3. Detail Fase

### 🟥 Fase 0 — Stabilisasi & Keamanan (≈ 2–3 minggu)
**Fokus**: memperbaiki cacat kritis dari [GAP_ANALYSIS.md](./GAP_ANALYSIS.md).

| Item | Story | Req | Effort |
|---|---|---|---|
| Kosakata persist ke Supabase | US-A1, US-A2 | FR-06..FR-09 | M |
| Amankan API key (proxy/Edge Function + rotasi) | US-B2 | FR-20, NFR-01, NFR-04 | S–M |
| Reset password | US-B1 | FR-02 | S |
| Avatar default (hapus hardcode) + edit profil dasar | US-B3 | FR-04 | S |
| Bersihkan menu *coming soon* (sembunyikan / aktifkan) | — | U-01 | S |

**Definition of Done**: Kata-kataku persist; tidak ada key di artifact rilis; reset password jalan; `flutter analyze` bersih (NFR-13).

---

### 🟧 Fase 1 — Retensi & Pengukuran (≈ 3–4 minggu)
**Fokus**: habit loop & visibilitas data.

| Item | Story | Req | Effort |
|---|---|---|---|
| Notifikasi & pengingat harian + peringatan streak | US-C1 | FR-24 | M |
| Perbaiki logika streak/daily XP + streak freeze | US-C2 | FR-23, FR-25 | M |
| Analytics & event tracking | US-C3 | FR-34, NFR-16 | S–M |
| Achievements/badge dasar | — | FR-25 | M |

**Metrik sukses**: D1/D7 retention ↑, % user dengan streak ≥3 hari ↑, funnel terekam.

---

### 🟨 Fase 2 — Efektivitas Belajar (≈ 4–6 minggu)
**Fokus**: kualitas pembelajaran & diferensiasi AI.

| Item | Story | Req | Effort |
|---|---|---|---|
| Sistem review / SRS | US-D1 | FR-17, FR-18 | L |
| AI conversation partner | US-D2 | FR-21 | M |
| Pembahasan akhir kuis (review soal salah) | US-D3 | FR-14 | S |
| Audio pelafalan (TTS) | US-D4 | FR-10 | S–M |
| Variasi tipe soal (listening/menyusun) | — | FR-16 | M–L |
| Onboarding + placement test | US-E1 | FR-27 | M |

**Metrik sukses**: rata-rata sesi/hari ↑, akurasi review ↑, lama retensi ↑.

---

### 🟩 Fase 3 — Pertumbuhan & Skala (≈ 6+ minggu)
**Fokus**: ekspansi & pendapatan.

| Item | Story | Req | Effort |
|---|---|---|---|
| Leaderboard / liga mingguan | — | FR-26 | M |
| Admin lanjutan: import CSV, pencarian, paginasi, audit | US-F3 | FR-32 | M |
| Hapus akun auth via Edge Function | — | FR-33 | S–M |
| Konten multi-bahasa | — | G-08 | L |
| Monetisasi premium | — | B-03 | L |
| Mode offline / caching | — | R-16 | M |
| Audit aksesibilitas (WCAG AA) | — | NFR-11 | S–M |

**Metrik sukses**: viral coefficient, konversi premium, jangkauan bahasa baru.

---

## 4. Timeline (Gantt indikatif)

```
Minggu →     1   2   3   4   5   6   7   8   9  10  11  12  13  14  15+
Fase 0     ███████████
Fase 1               ████████████████
Fase 2                               ████████████████████████
Fase 3                                                       ███████████ →
```

> Fase boleh sedikit tumpang tindih (mis. analytics Fase 1 dipakai mengevaluasi Fase 2).

---

## 5. Ringkasan Prioritas (MoSCoW × Fase)

| Prioritas | Fitur | Fase |
|---|---|---|
| **Must** | Kosakata persist, amankan key, reset password, notifikasi, streak akurat | 0–1 |
| **Should** | Analytics, achievements, SRS, AI partner, pembahasan kuis, onboarding | 1–2 |
| **Could** | TTS, variasi soal, leaderboard, admin lanjutan, multi-bahasa, premium, offline | 2–3 |
| **Won't (now)** | Komunitas/forum, marketplace konten | — |

---

## 6. Risiko & Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Biaya/kuota AI membengkak | Biaya | Proxy + rate limit + caching jawaban umum |
| Migrasi kosakata mengubah skema `words` | Regresi | Form admin dinamis (sudah ada) + migrasi bertahap |
| Notifikasi mengganggu (opt-out tinggi) | Retensi | Frekuensi wajar + preferensi user |
| Kompleksitas SRS | Jadwal molor | Mulai algoritma sederhana (SM-2 ringkas) |
| Multi-bahasa menambah beban konten | Operasional | Tunda hingga retensi terbukti; siapkan skema sejak awal |

---

## 7. Dependensi Lintas Dokumen
- Kondisi awal → [CURRENT_STATE_ANALYSIS.md](./CURRENT_STATE_ANALYSIS.md)
- Kesenjangan → [GAP_ANALYSIS.md](./GAP_ANALYSIS.md)
- Rekomendasi → [FEATURE_RECOMMENDATIONS.md](./FEATURE_RECOMMENDATIONS.md)
- Requirement → [REQUIREMENTS.md](./REQUIREMENTS.md)
- Skenario → [USE_CASES.md](./USE_CASES.md)
- Backlog → [USER_STORIES.md](./USER_STORIES.md)
