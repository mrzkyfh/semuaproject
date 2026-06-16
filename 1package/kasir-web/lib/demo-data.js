export const categories = [
  { id: "food", name: "Food", color: "#dbeafe" },
  { id: "drinks", name: "Drinks", color: "#dbeafe" },
  { id: "snacks", name: "Snacks", color: "#dbeafe" },
  { id: "electronics", name: "Electronics", color: "#dbeafe" },
  { id: "personal-care", name: "Personal Care", color: "#dbeafe" },
  { id: "sports", name: "Sports", color: "#dbeafe" },
];

export const products = [
  {
    id: "p1",
    nama: "Artisan Sourdough",
    harga: 8500,
    stok: 42,
    stok_minimum: 12,
    kategori: "Food",
    gambar_url: null,
    accent: "from-lime-200 via-emerald-200 to-slate-900",
  },
  {
    id: "p2",
    nama: "Insulated Flask 500ml",
    harga: 24000,
    stok: 18,
    stok_minimum: 10,
    kategori: "Personal Care",
    gambar_url: null,
    accent: "from-slate-100 via-slate-300 to-slate-950",
  },
  {
    id: "p3",
    nama: "Wireless Studio Headset",
    harga: 189990,
    stok: 9,
    stok_minimum: 8,
    kategori: "Electronics",
    gambar_url: null,
    accent: "from-cyan-950 via-slate-700 to-slate-950",
  },
  {
    id: "p4",
    nama: "Organic Face Serum",
    harga: 42000,
    stok: 6,
    stok_minimum: 12,
    kategori: "Personal Care",
    gambar_url: null,
    accent: "from-emerald-100 via-teal-200 to-stone-500",
  },
  {
    id: "p5",
    nama: "Dark Roast Espresso",
    harga: 4250,
    stok: 4,
    stok_minimum: 18,
    kategori: "Drinks",
    gambar_url: null,
    accent: "from-slate-950 via-amber-950 to-stone-400",
  },
  {
    id: "p6",
    nama: "Sea Salt Dark Choco",
    harga: 6000,
    stok: 36,
    stok_minimum: 12,
    kategori: "Snacks",
    gambar_url: null,
    accent: "from-stone-100 via-slate-400 to-slate-900",
  },
  {
    id: "p7",
    nama: "Pro Grip Yoga Mat",
    harga: 65000,
    stok: 5,
    stok_minimum: 9,
    kategori: "Sports",
    gambar_url: null,
    accent: "from-slate-100 via-stone-300 to-slate-700",
  },
  {
    id: "p8",
    nama: "Berry Granola Bowl",
    harga: 12500,
    stok: 28,
    stok_minimum: 8,
    kategori: "Food",
    gambar_url: null,
    accent: "from-cyan-100 via-rose-100 to-white",
  },
];

export const transactions = [
  { id: "t1", total: 486000, metode_bayar: "tunai", created_at: new Date().toISOString() },
  { id: "t2", total: 323000, metode_bayar: "qris", created_at: new Date().toISOString() },
  { id: "t3", total: 214000, metode_bayar: "transfer", created_at: new Date(Date.now() - 86400000).toISOString() }, // Yesterday
];

export const bestSellers = [
  { nama: "Artisan Sourdough", qty: 38, total: 5168000 },
  { nama: "Sea Salt Dark Choco", qty: 31, total: 2790000 },
  { nama: "Berry Granola Bowl", qty: 24, total: 4500000 },
];

export const salesChart = [
  { tanggal: "Sen", omset: 2200000 },
  { tanggal: "Sel", omset: 3140000 },
  { tanggal: "Rab", omset: 2860000 },
  { tanggal: "Kam", omset: 4860000 },
  { tanggal: "Jum", omset: 4020000 },
  { tanggal: "Sab", omset: 5300000 },
  { tanggal: "Min", omset: 3710000 },
];

export const formatRupiah = (value) =>
  new Intl.NumberFormat("id-ID", {
    style: "currency",
    currency: "IDR",
    maximumFractionDigits: 0,
  }).format(value);
