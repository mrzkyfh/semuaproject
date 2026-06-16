# API Documentation - OmniPOS

## Products API

Base URL: `/api/products`

### 1. GET - Ambil Semua Produk

**Endpoint:** `GET /api/products`

**Response Success (200):**
```json
{
  "products": [
    {
      "id": "uuid",
      "nama": "Nama Produk",
      "harga": 10000,
      "stok": 50,
      "stok_minimum": 5,
      "kategori": "Food",
      "barcode": "123456789",
      "gambar_url": null,
      "created_at": "2024-01-01T00:00:00Z"
    }
  ]
}
```

**Response Error (503):**
```json
{
  "error": "Supabase belum dikonfigurasi"
}
```

---

### 2. POST - Tambah Produk Baru

**Endpoint:** `POST /api/products`

**Request Body:**
```json
{
  "nama": "Nama Produk",
  "harga": 10000,
  "stok": 50,
  "stok_minimum": 5,
  "kategori": "Food",
  "barcode": "123456789",
  "gambar_url": null
}
```

**Required Fields:**
- `nama` (string)
- `harga` (number, >= 0)
- `kategori` (string)

**Optional Fields:**
- `stok` (number, default: 0)
- `stok_minimum` (number, default: 5)
- `barcode` (string)
- `gambar_url` (string)

**Response Success (201):**
```json
{
  "message": "Produk berhasil ditambahkan",
  "product": {
    "id": "uuid",
    "nama": "Nama Produk",
    "harga": 10000,
    "stok": 50,
    "stok_minimum": 5,
    "kategori": "Food",
    "barcode": "123456789",
    "gambar_url": null,
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

**Response Error (400):**
```json
{
  "error": "Nama, harga, dan kategori wajib diisi"
}
```

---

### 3. PUT - Update Produk

**Endpoint:** `PUT /api/products`

**Request Body:**
```json
{
  "id": "uuid",
  "nama": "Nama Produk Updated",
  "harga": 15000,
  "stok": 30,
  "stok_minimum": 10,
  "kategori": "Drinks",
  "barcode": "987654321",
  "gambar_url": "https://example.com/image.jpg"
}
```

**Required Fields:**
- `id` (string, UUID)

**Optional Fields:** (hanya field yang ingin diupdate)
- `nama` (string)
- `harga` (number)
- `stok` (number)
- `stok_minimum` (number)
- `kategori` (string)
- `barcode` (string)
- `gambar_url` (string)

**Response Success (200):**
```json
{
  "message": "Produk berhasil diupdate",
  "product": {
    "id": "uuid",
    "nama": "Nama Produk Updated",
    "harga": 15000,
    "stok": 30,
    "stok_minimum": 10,
    "kategori": "Drinks",
    "barcode": "987654321",
    "gambar_url": "https://example.com/image.jpg",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

**Response Error (400):**
```json
{
  "error": "ID produk wajib diisi"
}
```

---

### 4. DELETE - Hapus Produk

**Endpoint:** `DELETE /api/products?id={product_id}`

**Query Parameters:**
- `id` (required): UUID produk yang akan dihapus

**Response Success (200):**
```json
{
  "message": "Produk berhasil dihapus"
}
```

**Response Error (400):**
```json
{
  "error": "ID produk wajib diisi"
}
```

---

## Error Codes

| Code | Description |
|------|-------------|
| 200  | Success |
| 201  | Created |
| 400  | Bad Request - Invalid input |
| 500  | Internal Server Error |
| 503  | Service Unavailable - Supabase not configured |

---

## Kategori Produk yang Tersedia

- Food
- Drinks
- Snacks
- Electronics
- Personal Care
- Sports

---

## Contoh Penggunaan

### JavaScript/Fetch

```javascript
// GET - Ambil semua produk
const response = await fetch('/api/products');
const data = await response.json();
console.log(data.products);

// POST - Tambah produk
const response = await fetch('/api/products', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    nama: 'Kopi Susu',
    harga: 15000,
    stok: 100,
    kategori: 'Drinks'
  })
});
const data = await response.json();

// PUT - Update produk
const response = await fetch('/api/products', {
  method: 'PUT',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    id: 'product-uuid',
    harga: 18000,
    stok: 80
  })
});

// DELETE - Hapus produk
const response = await fetch('/api/products?id=product-uuid', {
  method: 'DELETE'
});
```

---

## Mode Demo

Jika Supabase belum dikonfigurasi (`.env.local` tidak diisi), aplikasi akan berjalan dalam **mode demo** dengan data lokal di state React. API akan mengembalikan error 503.

Untuk mengaktifkan mode production:
1. Isi `.env.local` dengan kredensial Supabase
2. Jalankan SQL schema di `supabase/schema.sql`
3. Restart development server
