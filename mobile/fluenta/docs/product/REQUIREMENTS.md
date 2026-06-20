# Requirements — Fluenta

> **Dokumen**: Software Requirements (Functional & Non-Functional)
> **Tanggal**: 2026-06-19 · **Versi**: 1.0
> **Audiens**: Product Manager, Developer, QA
> **Konvensi ID**: `FR-x` (functional), `NFR-x` (non-functional). Prioritas **MoSCoW**: Must / Should / Could / Won't (now).

Requirement ini mencakup **fitur eksisting yang perlu diperbaiki** dan **fitur rekomendasi** dari [FEATURE_RECOMMENDATIONS.md](./FEATURE_RECOMMENDATIONS.md).

---

## 1. Functional Requirements

### 1.1 Autentikasi & Akun
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-01 | Sistem **harus** mengizinkan registrasi & login via email/password (Supabase). | Must | F1 |
| FR-02 | Sistem **harus** menyediakan **reset password** via email. | Must | R-05 |
| FR-03 | Sistem **harus** membuat baris `profiles` otomatis saat user mendaftar (trigger). | Must | F9 |
| FR-04 | User **harus** dapat **mengedit profil**: nama, foto/avatar, target XP harian. | Should | R-05 |
| FR-05 | Sistem **sebaiknya** mendukung **social login** (Google/Apple). | Could | G-02 |

### 1.2 Kosakata (perbaikan kritis)
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-06 | Daftar kosakata **harus** dibaca dari tabel `words` (Supabase), bukan hardcoded. | Must | R-01 |
| FR-07 | User **harus** dapat menyimpan kata ke "Kata-kataku" yang **persist** di `user_vocabulary`. | Must | R-01 |
| FR-08 | User **harus** dapat menghapus kata dari koleksi pribadi. | Must | R-01 |
| FR-09 | Sistem **sebaiknya** menyediakan **filter kategori** & pencarian kata. | Should | F6 |
| FR-10 | Sistem **sebaiknya** memutar **audio pelafalan** (TTS) untuk tiap kata. | Could | R-10 |

### 1.3 Kuis
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-11 | Sistem **harus** menampilkan level & soal dari `quiz_levels`/`quiz_questions`, fallback ke data bawaan bila kosong. | Must | F4 |
| FR-12 | Sistem **harus** menghitung bintang (0–3) berbasis persentase benar & menyimpan progres. | Must | F4 |
| FR-13 | Sistem **harus** menerapkan mekanik **lives** (nyawa) per sesi kuis. | Must | F4 |
| FR-14 | Sistem **sebaiknya** menampilkan **ringkasan/pembahasan** soal salah di akhir sesi. | Should | U-04 |
| FR-15 | Aturan **unlock** level **sebaiknya** dapat dikonfigurasi (mis. minimal 2 bintang). | Should | D-06 |
| FR-16 | Sistem **sebaiknya** mendukung **tipe soal** lain (listening, menyusun kalimat, isian). | Could | R-08 |

### 1.4 Review / Spaced Repetition
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-17 | Sistem **sebaiknya** menjadwalkan **review** kata & soal yang pernah salah (SRS). | Should | R-04 |
| FR-18 | Sistem **sebaiknya** menyimpan `mastery` & `next_review_at` per item. | Should | R-04 |

### 1.5 Chat AI
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-19 | Sistem **harus** menyediakan mode **terjemah** IDN→ENG + tips (eksisting). | Must | F5 |
| FR-20 | Panggilan AI **harus** melalui **proxy server/Edge Function** tanpa mengekspos API key di klien. | Must | R-02 |
| FR-21 | Sistem **sebaiknya** menyediakan mode **percakapan/roleplay** dengan koreksi tata bahasa. | Should | R-07 |
| FR-22 | Riwayat chat **sebaiknya** tersimpan & dapat dilanjutkan (`chat_history`). | Could | F5 |

### 1.6 Gamifikasi & Retensi
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-23 | Sistem **harus** menghitung XP, level, dan **streak** secara akurat (tahan zona waktu). | Must | D-04, D-05 |
| FR-24 | Sistem **harus** mengirim **notifikasi/pengingat** harian & peringatan streak. | Must | R-03 |
| FR-25 | Sistem **sebaiknya** menyediakan **achievements/badge** & **streak freeze**. | Should | R-11 |
| FR-26 | Sistem **bisa** menampilkan **leaderboard** mingguan. | Could | R-13 |

### 1.7 Onboarding
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-27 | Sistem **sebaiknya** menampilkan onboarding tujuan belajar + **placement test**. | Should | R-09 |

### 1.8 Panel Admin
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-28 | Admin **harus** dapat CRUD level & soal kuis. | Must | F9 |
| FR-29 | Admin **harus** dapat CRUD kosakata (`words`). | Must | F9 |
| FR-30 | Admin **harus** dapat melihat statistik & daftar user, mengubah role, menghapus data user. | Must | F9 |
| FR-31 | Akses admin **harus** dijaga oleh **role** (`profiles.role`) + RLS Supabase. | Must | F9 |
| FR-32 | Admin **sebaiknya** dapat **import CSV**, mencari, & paginasi data. | Should | R-12 |
| FR-33 | Admin **bisa** menghapus akun auth penuh via Edge Function (`service_role`). | Could | G-11 |

### 1.9 Analytics
| ID | Requirement | Prioritas | Ref |
|---|---|---|---|
| FR-34 | Sistem **sebaiknya** mengirim event analytics utama (register, mulai/selesai kuis, streak, retensi). | Should | R-06 |

---

## 2. Non-Functional Requirements

### 2.1 Keamanan
| ID | Requirement | Prioritas |
|---|---|---|
| NFR-01 | Tidak ada secret/API key yang di-commit ke repository; gunakan env/secret manager. | Must |
| NFR-02 | Seluruh akses data dijaga **RLS** Supabase sesuai peran; user hanya akses datanya sendiri. | Must |
| NFR-03 | Komunikasi klien–server **harus** melalui HTTPS/TLS. | Must |
| NFR-04 | Key Cerebras yang pernah bocor **harus** dirotasi. | Must |

### 2.2 Performa
| ID | Requirement | Target |
|---|---|---|
| NFR-05 | Waktu muat layar utama (beranda/kuis) | < 2 detik pada koneksi normal |
| NFR-06 | Respons AI chat | < 5 detik p95 (atau tampilkan status mengetik) |
| NFR-07 | Query daftar (kosakata, level) menghindari N+1 & mendukung paginasi untuk data besar | — |

### 2.3 Keandalan & Ketersediaan
| ID | Requirement | Target |
|---|---|---|
| NFR-08 | Fitur inti tetap berjalan saat AI/3rd-party gagal (fallback). | Must |
| NFR-09 | Crash-free sessions | ≥ 99% |

### 2.4 Usability & Aksesibilitas
| ID | Requirement | Prioritas |
|---|---|---|
| NFR-10 | Konsisten dengan **design token** (`AppColors`, `AppTypography`, `AppSpacing`). | Must |
| NFR-11 | Kontras warna & ukuran target sentuh memenuhi panduan WCAG AA. | Should |
| NFR-12 | Mendukung mode terang & gelap. | Must (sudah ada) |

### 2.5 Maintainability & Kualitas
| ID | Requirement | Prioritas |
|---|---|---|
| NFR-13 | `flutter analyze` bersih tanpa error/warning pada kode baru. | Must |
| NFR-14 | Logika domain (XP, streak, stars, SRS) memiliki **unit test**. | Should |
| NFR-15 | Struktur fitur mengikuti pola `features/<x>/{data,presentation}`. | Must |

### 2.6 Skalabilitas & Observability
| ID | Requirement | Prioritas |
|---|---|---|
| NFR-16 | Tersedia analytics & crash reporting untuk pemantauan produksi. | Should |
| NFR-17 | Skema DB mendukung pertumbuhan konten (indeks pada kolom filter). | Should |

### 2.7 Privasi & Kepatuhan
| ID | Requirement | Prioritas |
|---|---|---|
| NFR-18 | Tersedia kebijakan privasi & mekanisme hapus data pengguna. | Should |
| NFR-19 | Data pribadi minimal & sesuai kebutuhan (data minimization). | Should |

---

## 3. Asumsi & Ketergantungan
- Backend tetap **Supabase** (Auth, Postgres, RLS, Realtime, Edge Functions).
- AI tetap **Cerebras** (dapat diganti dengan provider lain di masa depan).
- Notifikasi memakai local notification (fase awal) dan/atau FCM (fase lanjut).
- Estimasi & fase ada di [PRODUCT_ROADMAP.md](./PRODUCT_ROADMAP.md); rincian skenario di [USE_CASES.md](./USE_CASES.md) & [USER_STORIES.md](./USER_STORIES.md).
