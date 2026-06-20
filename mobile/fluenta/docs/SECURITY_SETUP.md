# Security Setup — API Keys & Edge Function

> Terkait perbaikan **D-02** (lihat `docs/product/GAP_ANALYSIS.md`): API key Cerebras
> tidak lagi disimpan di aplikasi klien. Panggilan AI sekarang melewati Edge
> Function `cerebras-chat` yang menyimpan key sebagai **secret di server**.

---

## ⚠️ WAJIB: Rotasi Key yang Sudah Bocor

Key Cerebras lama (`csk-...`) pernah ter-commit di `lib/core/constants/api_constants.dart`
dan **masih ada di riwayat Git**. Menghapus dari kode saja **tidak cukup**.

1. **Buat key baru** di dashboard Cerebras dan **cabut/nonaktifkan key lama**.
2. Gunakan key baru hanya sebagai secret server (langkah di bawah), jangan di klien.
3. (Opsional, untuk repo publik) bersihkan riwayat dengan `git filter-repo`/BFG.

---

## Deploy Edge Function `cerebras-chat`

Prasyarat: [Supabase CLI](https://supabase.com/docs/guides/cli) sudah login & ter-link ke project.

```bash
# 1. Set secret (key BARU hasil rotasi) — disimpan di server, bukan di app
supabase secrets set CEREBRAS_API_KEY=csk-xxxxxxxx

# 2. Deploy function
supabase functions deploy cerebras-chat
```

Lokasi kode function: [`supabase/functions/cerebras-chat/index.ts`](../supabase/functions/cerebras-chat/index.ts).

### Verifikasi
```bash
curl -i -X POST \
  "https://<PROJECT_REF>.supabase.co/functions/v1/cerebras-chat" \
  -H "Authorization: Bearer <SUPABASE_ANON_KEY>" \
  -H "Content-Type: application/json" \
  -d '{"text":"saya mau belajar"}'
# Ekspektasi: { "content": "Terjemahan: ...\nTips: ..." }
```

Aplikasi memanggilnya lewat `supabase.functions.invoke('cerebras-chat', body: {'text': ...})`
([`lib/features/chat_ai/data/cerebras_service.dart`](../lib/features/chat_ai/data/cerebras_service.dart)).
Jika function belum di-deploy / gagal, chat otomatis memakai **terjemahan offline** (fallback).

---

## Catatan Konfigurasi Klien

- `SUPABASE_URL` & `SUPABASE_ANON_KEY` (di `api_constants.dart`) **aman** berada di
  klien — anon key memang dirancang publik dan dilindungi RLS.
- Override saat build bila perlu:
  ```bash
  flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
  ```
- Paket `dio` sudah tidak dipakai di `lib/` setelah perubahan ini dan bisa
  dihapus dari `pubspec.yaml` bila tidak ada rencana pemakaian lain.

---

## Checklist Keamanan (status saat ini)

- [x] API key Cerebras dihapus dari kode klien.
- [x] Panggilan AI melewati Edge Function proxy (key di server).
- [x] RLS untuk `user_vocabulary` ditambahkan (`ADMIN_SQL.sql`).
- [ ] **Rotasi key Cerebras lama** (tindakan manual — lihat di atas).
- [ ] Set secret `CEREBRAS_API_KEY` & deploy function.
- [ ] (Opsional) bersihkan key lama dari riwayat Git.
