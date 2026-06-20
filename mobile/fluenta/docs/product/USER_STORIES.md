# User Stories & Acceptance Criteria — Fluenta

> **Dokumen**: User Stories
> **Tanggal**: 2026-06-19 · **Versi**: 1.0
> Format: *"Sebagai [peran], saya ingin [tujuan], agar [manfaat]."* + **Acceptance Criteria** (Gherkin: Given/When/Then).
> Estimasi memakai **story points** (skala Fibonacci). Mengacu ke [REQUIREMENTS.md](./REQUIREMENTS.md).

---

## Epic A — Kosakata Persisten (R-01)

### US-A1 — Menyimpan kata ke koleksi pribadi `[Prioritas: Must · 5 pts]`
> Sebagai **pelajar**, saya ingin menyimpan kata ke "Kata-kataku", agar bisa mempelajarinya lagi nanti.

**Acceptance Criteria**
- **Given** saya melihat daftar kosakata, **when** saya menekan ikon simpan pada sebuah kata, **then** kata tersebut tersimpan di `user_vocabulary` (Supabase).
- **Given** saya menutup & membuka ulang aplikasi, **when** saya membuka "Kata-kataku", **then** kata yang tersimpan **tetap ada**.
- **Given** kata sudah tersimpan, **when** saya menekan simpan lagi, **then** kata terhapus dari koleksi (toggle) dan perubahan persist.

### US-A2 — Melihat & memfilter kosakata dari server `[Must · 3 pts]`
> Sebagai **pelajar**, saya ingin melihat daftar kata dari server dengan filter kategori, agar materi selalu terbaru.

**Acceptance Criteria**
- **Given** admin menambah kata baru, **when** saya membuka layar kosakata, **then** kata baru tampil (dibaca dari `words`).
- **Given** ada beberapa kategori, **when** saya memilih kategori, **then** daftar tersaring sesuai kategori.
- **Given** koneksi gagal, **then** ditampilkan empty/error state yang jelas (bukan layar kosong).

---

## Epic B — Keamanan & Akun (R-02, R-05)

### US-B1 — Reset password `[Must · 3 pts]`
> Sebagai **pelajar**, saya ingin mereset password lewat email, agar tetap bisa masuk saat lupa.

**Acceptance Criteria**
- **Given** saya di layar login, **when** saya menekan "Lupa?" dan memasukkan email terdaftar, **then** Supabase mengirim email reset.
- **Given** email tidak terdaftar, **then** sistem menampilkan pesan netral tanpa membocorkan keberadaan akun.

### US-B2 — API key AI tidak bocor `[Must · 5 pts]`
> Sebagai **pemilik produk**, saya ingin panggilan AI melalui server tanpa key di klien, agar kuota & biaya aman.

**Acceptance Criteria**
- **Given** aplikasi rilis, **when** APK/web di-inspeksi, **then** **tidak ada** API key Cerebras di dalamnya.
- **Given** chat dipakai, **when** permintaan dikirim, **then** melewati Edge Function/proxy yang menyimpan key di server.
- **Given** key lama, **then** key tersebut sudah dirotasi.

### US-B3 — Edit profil `[Should · 3 pts]`
> Sebagai **pelajar**, saya ingin mengubah nama, foto, dan target harian, agar profil personal.

**Acceptance Criteria**
- **Given** saya di layar profil, **when** saya menyimpan perubahan nama/foto/target, **then** data tersimpan & langsung tampil.
- **Given** foto belum diatur, **then** ditampilkan avatar default (inisial), **bukan** foto hardcoded yang sama untuk semua user.

---

## Epic C — Retensi (R-03, R-06, R-11)

### US-C1 — Pengingat harian `[Must · 5 pts]`
> Sebagai **pelajar**, saya ingin pengingat harian, agar tidak lupa belajar & streak terjaga.

**Acceptance Criteria**
- **Given** saya mengizinkan notifikasi, **when** waktu pengingat tiba, **then** muncul notifikasi lokal ajakan belajar.
- **Given** streak saya berisiko hilang hari ini, **then** dikirim peringatan khusus sebelum tengah malam.
- **Given** saya menekan notifikasi, **then** aplikasi membuka sesi belajar yang relevan.

### US-C2 — Streak akurat & streak freeze `[Should · 5 pts]`
> Sebagai **pelajar**, saya ingin streak dihitung adil dan punya "freeze", agar usaha saya tidak hangus karena 1 hari bolong.

**Acceptance Criteria**
- **Given** saya aktif di hari berbeda, **when** sistem menghitung streak, **then** perhitungan benar lintas zona waktu.
- **Given** saya punya streak freeze, **when** saya melewatkan 1 hari, **then** streak tidak hilang dan freeze terpakai.

### US-C3 — Analytics event `[Should · 3 pts]`
> Sebagai **product manager**, saya ingin event funnel terekam, agar bisa mengukur retensi & prioritas.

**Acceptance Criteria**
- **Given** user melakukan aksi kunci (register, mulai/selesai kuis, streak), **then** event terkirim ke analytics dengan properti relevan.

---

## Epic D — Efektivitas Belajar (R-04, R-07, R-08, R-10)

### US-D1 — Review terjadwal (SRS) `[Should · 8 pts]`
> Sebagai **pelajar**, saya ingin meninjau ulang kata & soal yang sulit secara terjadwal, agar ingatan lebih kuat.

**Acceptance Criteria**
- **Given** saya menjawab sebuah item, **when** sistem menilai, **then** `mastery` & `next_review_at` diperbarui sesuai algoritma SRS.
- **Given** ada item jatuh tempo, **when** saya membuka Review, **then** hanya item due yang ditampilkan.
- **Given** tidak ada item due, **then** ditampilkan empty state positif.

### US-D2 — AI conversation partner `[Should · 8 pts]`
> Sebagai **pelajar**, saya ingin berlatih percakapan dengan AI dan dapat koreksi, agar lebih lancar berbahasa.

**Acceptance Criteria**
- **Given** saya memilih mode percakapan, **when** saya mengirim pesan, **then** AI membalas secara kontekstual dan menandai koreksi tata bahasa.
- **Given** AI gagal/timeout, **then** ditampilkan fallback & opsi coba lagi.

### US-D3 — Pembahasan akhir kuis `[Should · 3 pts]`
> Sebagai **pelajar**, saya ingin melihat soal yang salah beserta penjelasan di akhir kuis, agar belajar dari kesalahan.

**Acceptance Criteria**
- **Given** saya menyelesaikan kuis, **when** layar hasil tampil, **then** terdaftar soal yang salah + jawaban benar + penjelasan.

### US-D4 — Audio pelafalan `[Could · 3 pts]`
> Sebagai **pelajar**, saya ingin mendengar pelafalan kata, agar bisa menirukan dengan benar.

**Acceptance Criteria**
- **Given** sebuah kata, **when** saya menekan ikon audio, **then** pelafalan diputar (TTS/audio).

---

## Epic E — Onboarding (R-09)

### US-E1 — Placement test `[Should · 5 pts]`
> Sebagai **pelajar baru**, saya ingin tes penempatan singkat, agar mulai dari level yang sesuai.

**Acceptance Criteria**
- **Given** saya baru pertama login, **when** saya menyelesaikan onboarding + tes, **then** level awal saya ditentukan & disimpan.
- **Given** saya melewati tes, **then** level default (pemula) diterapkan.

---

## Epic F — Panel Admin (eksisting + R-12)

### US-F1 — Kelola soal & level `[Must · 5 pts]` *(sudah diimplementasikan)*
> Sebagai **admin**, saya ingin CRUD level & soal, agar konten kuis selalu relevan.

**Acceptance Criteria**
- **Given** saya admin, **when** saya menambah/mengubah/menghapus level & soal, **then** perubahan tersimpan di Supabase dan tampil ke user saat membuka kuis.
- **Given** saya bukan admin, **when** saya mencoba akses `/admin`, **then** akses ditolak.

### US-F2 — Kelola user & role `[Must · 3 pts]` *(sudah diimplementasikan)*
> Sebagai **admin**, saya ingin mengubah role & menghapus data user, agar tata kelola terjaga.

**Acceptance Criteria**
- **Given** daftar user, **when** saya menjadikan/mencabut admin, **then** `profiles.role` berubah & dijaga RLS.
- **Given** saya menghapus data user, **then** profil + progress terhapus; (catatan: akun auth butuh Edge Function).
- **Given** target adalah akun saya sendiri, **then** aksi ubah-role/hapus dinonaktifkan.

### US-F3 — Import CSV & pencarian `[Should · 5 pts]`
> Sebagai **admin**, saya ingin impor massal & mencari data, agar efisien mengelola konten besar.

**Acceptance Criteria**
- **Given** file CSV valid, **when** saya impor soal/kata, **then** baris ditambahkan dengan ringkasan sukses/gagal.
- **Given** daftar panjang, **when** saya mencari/menggulir, **then** hasil terfilter & ter-paginasi.

---

## Ringkasan Estimasi per Epic

| Epic | Total Story Points | Prioritas Dominan |
|---|---|---|
| A — Kosakata persisten | 8 | Must |
| B — Keamanan & akun | 11 | Must |
| C — Retensi | 13 | Must/Should |
| D — Efektivitas belajar | 22 | Should/Could |
| E — Onboarding | 5 | Should |
| F — Admin lanjutan | 13 | Must/Should |

Urutan eksekusi & fase ada di [PRODUCT_ROADMAP.md](./PRODUCT_ROADMAP.md).
