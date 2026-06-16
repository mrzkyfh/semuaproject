const products = [
  {
    id: 1,
    name: "Artisan Sourdough",
    category: "Food",
    section: "Bakery Section",
    price: 8.5,
    stock: 42,
    minStock: 12,
    art: "linear-gradient(160deg, rgba(255,255,255,.08), rgba(5,12,26,.2)), radial-gradient(circle at 20% 22%, #f8d25a 0 14%, transparent 15%), radial-gradient(circle at 54% 28%, #ef4444 0 11%, transparent 12%), radial-gradient(circle at 74% 45%, #84cc16 0 17%, transparent 18%), linear-gradient(135deg, #0d2818, #c2e89a 58%, #182137)",
  },
  {
    id: 2,
    name: "Insulated Flask 500ml",
    category: "Accessories",
    section: "Accessories",
    price: 24,
    stock: 18,
    minStock: 10,
    art: "radial-gradient(ellipse at center, rgba(255,255,255,.8) 0 8%, transparent 9%), linear-gradient(90deg, transparent 42%, #e5e7eb 43% 57%, transparent 58%), radial-gradient(circle at 50% 50%, #d1d5db, #111827 58%, #0a0f18)",
  },
  {
    id: 3,
    name: "Wireless Studio Headset",
    category: "Electronics",
    section: "Electronics",
    price: 189.99,
    stock: 9,
    minStock: 8,
    art: "radial-gradient(circle at 52% 56%, transparent 0 16%, #111827 17% 24%, transparent 25%), radial-gradient(circle at 70% 58%, #172033 0 17%, transparent 18%), radial-gradient(circle at 35% 58%, #172033 0 17%, transparent 18%), linear-gradient(135deg, #07121d, #245069 56%, #060b11)",
  },
  {
    id: 4,
    name: "Organic Face Serum",
    category: "Personal Care",
    section: "Personal Care",
    price: 42,
    stock: 6,
    minStock: 12,
    art: "linear-gradient(90deg, transparent 24%, #1f2937 25% 32%, transparent 33%), linear-gradient(90deg, transparent 54%, #d1fae5 55% 66%, transparent 67%), radial-gradient(circle at 26% 70%, #8b5e34 0 8%, transparent 9%), linear-gradient(135deg, #e8f1e9, #4d6b58)",
  },
  {
    id: 5,
    name: "Dark Roast Espresso",
    category: "Drinks",
    section: "Drinks",
    price: 4.25,
    stock: 4,
    minStock: 18,
    art: "radial-gradient(ellipse at 52% 70%, #f8fafc 0 18%, #cbd5e1 19% 24%, transparent 25%), linear-gradient(115deg, transparent 0 35%, #6b3418 36% 40%, transparent 41%), radial-gradient(circle at 46% 38%, rgba(255,255,255,.18), transparent 16%), linear-gradient(135deg, #030712, #123d3a 50%, #5b2f16)",
  },
  {
    id: 6,
    name: "Sea Salt Dark Choco",
    category: "Snacks",
    section: "Snacks",
    price: 6,
    stock: 36,
    minStock: 12,
    art: "linear-gradient(150deg, transparent 32%, #1f2937 33% 68%, transparent 69%), linear-gradient(135deg, #f7f3e8, #64748b)",
  },
  {
    id: 7,
    name: "Pro Grip Yoga Mat",
    category: "Sports",
    section: "Sports",
    price: 65,
    stock: 5,
    minStock: 9,
    art: "radial-gradient(ellipse at 54% 66%, #1f2937 0 22%, #334155 23% 28%, transparent 29%), linear-gradient(120deg, rgba(255,255,255,.65), transparent 28%), linear-gradient(135deg, #f8fafc, #bdc7bd)",
  },
  {
    id: 8,
    name: "Berry Granola Bowl",
    category: "Food",
    section: "Food",
    price: 12.5,
    stock: 28,
    minStock: 8,
    art: "radial-gradient(circle at 62% 44%, #ef4444 0 7%, transparent 8%), radial-gradient(circle at 48% 48%, #111827 0 6%, transparent 7%), radial-gradient(ellipse at 50% 62%, #fff7ed 0 24%, transparent 25%), linear-gradient(135deg, #d5f7f2, #f4fbff)",
  },
];

const roadmap = [
  {
    number: 1,
    color: "#dfeeff",
    title: "Setup project & database",
    duration: "~1-2 hari",
    sections: [
      {
        title: "Install & Konfigurasi",
        tasks: [
          ["Buat project Next.js: npx create-next-app@latest pos-app", "terminal"],
          ["Install dependencies: npm i @supabase/supabase-js openai zustand react-hot-toast", "terminal"],
          ["Buat project di Supabase (supabase.com) → copy URL & anon key ke .env.local", "database"],
          ["Buat file lib/supabase.js untuk inisialisasi Supabase client", "code"],
        ],
      },
      {
        title: "Buat Tabel di Supabase SQL Editor",
        tasks: [
          ["Tabel products: id, nama, harga, stok, kategori, gambar_url, created_at", "database"],
          ["Tabel transactions: id, kasir_id, total, metode_bayar, status, created_at", "database"],
          ["Tabel transaction_items: id, transaction_id, product_id, qty, harga_satuan, subtotal", "database"],
          ["Tabel categories: id, nama, warna", "database"],
          ["Aktifkan Row Level Security (RLS) di semua tabel", "database"],
        ],
      },
    ],
  },
  {
    number: 2,
    color: "#d9f7ee",
    title: "Autentikasi & layout dasar",
    duration: "~1-2 hari",
    sections: [
      {
        title: "Auth Supabase",
        tasks: [
          ["Halaman login (/login) dengan email + password via Supabase Auth", "UI"],
          ["Buat middleware.js di root untuk protect semua route selain /login", "code"],
          ["Auth context/hook: useUser() untuk akses data user di semua halaman", "code"],
        ],
      },
      {
        title: "Layout & Navigasi",
        tasks: [
          ["Buat layout utama dengan sidebar navigasi: Kasir, Produk, Laporan, AI Assistant", "UI"],
          ["Halaman dashboard (/) dengan 4 metric card: omset hari ini, transaksi, produk terjual, stok rendah", "UI"],
        ],
      },
    ],
  },
  {
    number: 3,
    color: "#fff0d7",
    title: "Fitur kasir (core POS)",
    duration: "~3-5 hari",
    sections: [
      {
        title: "Halaman Kasir (/kasir)",
        tasks: [
          ["Grid produk dengan gambar, nama, harga — klik untuk tambah ke keranjang", "UI"],
          ["Search produk realtime (filter by nama atau scan barcode)", "UI"],
          ["Filter produk by kategori (tab/chip di atas grid)", "UI"],
          ["Keranjang belanja: qty +/-, hapus item, subtotal per item", "UI"],
          ["State keranjang di Zustand store (persist di session)", "code"],
        ],
      },
      {
        title: "Proses Pembayaran",
        tasks: [
          ["Modal checkout: total, pilih metode bayar (tunai/QRIS/transfer), input uang diterima", "UI"],
          ["Hitung kembalian otomatis untuk pembayaran tunai", "code"],
          ["Simpan transaksi + detail item ke Supabase dalam 1 database transaction", "database"],
          ["Kurangi stok produk otomatis setelah transaksi berhasil (Supabase function/trigger)", "database"],
          ["Tampilkan struk digital setelah bayar (bisa print atau share)", "UI"],
        ],
      },
      {
        title: "Manajemen Produk (/produk)",
        tasks: [
          ["CRUD produk: tambah, edit, hapus — form dengan validasi", "code"],
          ["Upload foto produk ke Supabase Storage", "database"],
          ["Alert stok rendah (highlight merah kalau stok ≤ batas minimum)", "UI"],
        ],
      },
    ],
  },
  {
    number: 4,
    color: "#ece9ff",
    title: "Laporan & analitik",
    duration: "~2-3 hari",
    sections: [
      {
        title: "Halaman Laporan (/laporan)",
        tasks: [
          ["Pilih range tanggal (hari ini / minggu ini / bulan ini / custom)", "UI"],
          ["Grafik omset harian pakai Recharts (line chart)", "UI"],
          ["Tabel produk terlaris (qty terjual + total omset per produk)", "UI"],
          ["Ringkasan: total omset, total transaksi, rata-rata per transaksi, metode bayar terbanyak", "UI"],
          ["Query Supabase dengan aggregate functions (SUM, COUNT, GROUP BY)", "database"],
          ["Export laporan ke CSV (pakai papaparse)", "code"],
        ],
      },
    ],
  },
  {
    number: 5,
    color: "#edf9df",
    title: "Integrasi AI (Cerebras)",
    duration: "~2-3 hari",
    sections: [
      {
        title: "Backend AI",
        tasks: [
          ["Daftar Cerebras API key gratis di cloud.cerebras.ai", "AI"],
          ["Buat API route /api/ai-chat — query ringkasan dari Supabase, kirim ke Cerebras", "AI"],
          ["Buat Supabase database function/view untuk ringkasan bisnis (omset, stok, terlaris)", "database"],
          ["Rate limiting sederhana di API route (max 20 req/menit per user)", "code"],
        ],
      },
      {
        title: "UI Chat AI (/ai-assistant)",
        tasks: [
          ["Komponen chat bubble (user + AI, typing indicator)", "UI"],
          ["Tombol pertanyaan cepat: omset hari ini, stok mau habis, produk terlaris", "UI"],
          ["Simpan riwayat chat di localStorage (max 20 pesan terakhir)", "code"],
        ],
      },
    ],
  },
];

const cart = new Map([
  [1, 2],
  [2, 1],
  [6, 3],
]);

let selectedCategory = "All Products";

const money = (value) => `$${value.toFixed(2)}`;

const productGrid = document.querySelector("#product-grid");
const categoryRow = document.querySelector("#category-row");
const cartList = document.querySelector("#cart-list");
const searchInput = document.querySelector("#product-search");
const inventoryTable = document.querySelector("#inventory-table");
const roadmapNode = document.querySelector("#roadmap");
const viewTitle = document.querySelector("#view-title");

function renderCategories() {
  const categories = ["All Products", ...new Set(products.map((product) => product.category))];
  categoryRow.innerHTML = categories
    .map((category) => `<button class="${category === selectedCategory ? "active" : ""}" data-category="${category}" type="button">${category}</button>`)
    .join("");
}

function renderProducts() {
  const query = searchInput.value.trim().toLowerCase();
  const filtered = products.filter((product) => {
    const matchesCategory = selectedCategory === "All Products" || product.category === selectedCategory;
    const matchesSearch = `${product.name} ${product.category} ${product.section}`.toLowerCase().includes(query);
    return matchesCategory && matchesSearch;
  });

  productGrid.innerHTML = filtered
    .map(
      (product) => `
        <article class="product-card">
          <div class="product-art" style="--art: ${product.art}"></div>
          <div>
            <h3 title="${product.name}">${product.name}</h3>
            <p>${product.section}</p>
          </div>
          <div class="product-bottom">
            <span class="price">${money(product.price)}</span>
            <button class="add-button" data-add="${product.id}" type="button" aria-label="Tambah ${product.name}">+</button>
          </div>
        </article>
      `
    )
    .join("");
}

function renderCart() {
  const items = [...cart.entries()].map(([id, qty]) => {
    const product = products.find((item) => item.id === id);
    return { ...product, qty, subtotal: product.price * qty };
  });

  if (!items.length) {
    cartList.innerHTML = `<div class="cart-item"><span class="muted">Keranjang masih kosong.</span></div>`;
  } else {
    cartList.innerHTML = items
      .map(
        (item) => `
          <article class="cart-item">
            <div>
              <h3>${item.name}</h3>
              <div class="qty-row">
                <button data-dec="${item.id}" type="button">−</button>
                <strong>${item.qty}</strong>
                <button data-inc="${item.id}" type="button">+</button>
              </div>
            </div>
            <strong>${money(item.subtotal)}</strong>
          </article>
        `
      )
      .join("");
  }

  const subtotal = items.reduce((sum, item) => sum + item.subtotal, 0);
  const tax = subtotal * 0.08;
  document.querySelector("#subtotal").textContent = money(subtotal);
  document.querySelector("#tax").textContent = money(tax);
  document.querySelector("#total").textContent = money(subtotal + tax);
}

function renderInventory() {
  inventoryTable.innerHTML = products
    .map(
      (product) => `
        <tr>
          <td><strong>${product.name}</strong></td>
          <td>${product.category}</td>
          <td>${money(product.price)}</td>
          <td>${product.stock}</td>
          <td><span class="status ${product.stock <= product.minStock ? "low" : ""}">${product.stock <= product.minStock ? "Stok rendah" : "Aktif"}</span></td>
        </tr>
      `
    )
    .join("");
}

function renderRoadmap() {
  roadmapNode.innerHTML = roadmap
    .map(
      (phase) => `
        <article class="roadmap-card">
          <header class="roadmap-head">
            <span class="roadmap-num" style="background:${phase.color}">${phase.number}</span>
            <h2>${phase.title}</h2>
            <span class="duration">${phase.duration}</span>
            <span class="caret">▲</span>
          </header>
          <div class="roadmap-body">
            ${phase.sections
              .map(
                (section) => `
                  <section class="roadmap-section">
                    <h3>${section.title}</h3>
                    ${section.tasks
                      .map(
                        ([text, tag]) => `
                          <label class="task-row">
                            <input type="checkbox" />
                            <span>${text}</span>
                            <span class="tag ${tag.toLowerCase()}">${tag}</span>
                          </label>
                        `
                      )
                      .join("")}
                  </section>
                `
              )
              .join("")}
          </div>
        </article>
      `
    )
    .join("");
}

function updateCheckout() {
  const subtotal = [...cart.entries()].reduce((sum, [id, qty]) => {
    const product = products.find((item) => item.id === id);
    return sum + product.price * qty;
  }, 0);
  const total = subtotal * 1.08;
  const received = Number(document.querySelector("#cash-received").value || 0);
  const method = document.querySelector("#payment-method").value;
  const change = method === "Tunai" ? Math.max(0, received - total) : 0;

  document.querySelector("#receipt-box").innerHTML = `
    <div><span>Total</span><strong>${money(total)}</strong></div>
    <div><span>Metode</span><strong>${method}</strong></div>
    <div><span>Kembalian</span><strong>${money(change)}</strong></div>
  `;
}

document.addEventListener("click", (event) => {
  const navButton = event.target.closest("[data-view]");
  const categoryButton = event.target.closest("[data-category]");
  const addButton = event.target.closest("[data-add]");
  const incButton = event.target.closest("[data-inc]");
  const decButton = event.target.closest("[data-dec]");
  const promptButton = event.target.closest("[data-prompt]");

  if (navButton) {
    document.querySelectorAll(".nav-item").forEach((button) => button.classList.remove("active"));
    navButton.classList.add("active");
    document.querySelectorAll(".view").forEach((view) => view.classList.remove("active"));
    document.querySelector(`#${navButton.dataset.view}-view`).classList.add("active");
    viewTitle.textContent = navButton.querySelector("span:last-child").textContent;
  }

  if (categoryButton) {
    selectedCategory = categoryButton.dataset.category;
    renderCategories();
    renderProducts();
  }

  if (addButton) {
    const id = Number(addButton.dataset.add);
    cart.set(id, (cart.get(id) || 0) + 1);
    renderCart();
  }

  if (incButton) {
    const id = Number(incButton.dataset.inc);
    cart.set(id, (cart.get(id) || 0) + 1);
    renderCart();
  }

  if (decButton) {
    const id = Number(decButton.dataset.dec);
    const nextQty = (cart.get(id) || 0) - 1;
    if (nextQty <= 0) cart.delete(id);
    else cart.set(id, nextQty);
    renderCart();
  }

  if (promptButton) {
    document.querySelector("#chat-input").value = promptButton.dataset.prompt;
    document.querySelector("#chat-form").requestSubmit();
  }
});

searchInput.addEventListener("input", renderProducts);

document.querySelector("#pay-button").addEventListener("click", () => {
  updateCheckout();
  document.querySelector("#checkout-dialog").showModal();
});

document.querySelector("#cash-received").addEventListener("input", updateCheckout);
document.querySelector("#payment-method").addEventListener("change", updateCheckout);

document.querySelector("#chat-form").addEventListener("submit", (event) => {
  event.preventDefault();
  const input = document.querySelector("#chat-input");
  const value = input.value.trim();
  if (!value) return;

  const chat = document.querySelector("#chat-window");
  chat.insertAdjacentHTML("beforeend", `<div class="message user">${value}</div>`);
  chat.insertAdjacentHTML("beforeend", `<div class="message ai">Ringkasan siap: omset hari ini Rp 4.860.000, produk terlaris Artisan Sourdough, dan 7 stok perlu perhatian.</div>`);
  input.value = "";
  chat.scrollTop = chat.scrollHeight;
});

renderCategories();
renderProducts();
renderCart();
renderInventory();
renderRoadmap();
