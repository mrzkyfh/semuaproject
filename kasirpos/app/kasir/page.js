"use client";

import { Search } from "lucide-react";
import { useEffect, useMemo, useState, useRef } from "react";
import { AppShell } from "@/components/app-shell";
import { OrderPanel } from "@/components/order-panel";
import { ProductArt } from "@/components/product-art";
import { Currency } from "@/components/currency";
import { categories, products as demoProducts } from "@/lib/demo-data";
import { useCartStore } from "@/stores/cart-store";
import { isSupabaseConfigured } from "@/lib/supabase";
import { apiFetch } from "@/lib/api";

export default function KasirPage() {
  const [query, setQuery] = useState("");
  const [category, setCategory] = useState("All Products");
  const [products, setProducts] = useState(demoProducts);
  const [loading, setLoading] = useState(true);
  const [categoryList, setCategoryList] = useState([
    { id: "all", name: "All Products" }
  ]);
  const addItem = useCartStore((state) => state.addItem);

  useEffect(() => {
    if (isSupabaseConfigured) {
      loadProducts();
    } else {
      setProducts(demoProducts);
      setLoading(false);
    }
    
    // Load categories from localStorage
    const savedCategories = localStorage.getItem("categories");
    if (savedCategories) {
      const cats = JSON.parse(savedCategories);
      setCategoryList([
        { id: "all", name: "All Products" },
        ...cats.map(c => ({ id: c.id, name: c.name }))
      ]);
    } else {
      // Use default categories if no saved categories
      setCategoryList([
        { id: "all", name: "All Products" },
        ...categories.map(c => ({ id: c.id, name: c.name }))
      ]);
    }
  }, []);

  const loadProducts = async () => {
    try {
      const { data, error } = await apiFetch("/api/products");
      if (!error && data) {
        setProducts(data.products);
      } else {
        setProducts(demoProducts);
      }
    } catch (error) {
      console.error("Error loading products:", error);
      setProducts(demoProducts);
    } finally {
      setLoading(false);
    }
  };

  const filteredProducts = useMemo(
    () =>
      products.filter((product) => {
        const matchCategory = category === "All Products" || product.kategori === category;
        const haystack = `${product.nama} ${product.kategori}`.toLowerCase();
        return matchCategory && haystack.includes(query.toLowerCase());
      }),
    [category, query, products]
  );

  const searchInputRef = useRef(null);

  useEffect(() => {
    const handleKeyDown = (e) => {
      if (e.key === "F3") {
        e.preventDefault();
        searchInputRef.current?.focus();
      }
    };

    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, []);

  const search = (
    <label className="search-box">
      <Search size={20} />
      <input
        ref={searchInputRef}
        onChange={(event) => setQuery(event.target.value)}
        placeholder="Search products (F3)..."
        type="search"
        value={query}
      />
    </label>
  );

  return (
    <AppShell rightPanel={<OrderPanel />} search={search}>
      <div className="section-header">
        <div>
          <h2>Kasir</h2>
          <p>Pilih produk dan proses transaksi dengan cepat</p>
        </div>
      </div>

      {!isSupabaseConfigured && (
        <div className="notice" style={{ marginBottom: "1.5rem" }}>
          ⚠️ Mode Demo - Konfigurasi Supabase untuk data real-time
        </div>
      )}
      
      <div className="category-row" style={{ marginBottom: "1.5rem" }}>
        {categoryList.map((item) => (
          <button
            className={`chip ${category === item.name ? "active" : ""}`}
            key={item.id}
            onClick={() => setCategory(item.name)}
            type="button"
          >
            {item.name}
          </button>
        ))}
      </div>
      
      <section className="product-grid">
        {loading ? (
          <div style={{ gridColumn: "1 / -1", textAlign: "center", padding: "3rem", color: "#6b7280" }}>
            Loading products...
          </div>
        ) : filteredProducts.length === 0 ? (
          <div style={{ gridColumn: "1 / -1", textAlign: "center", padding: "3rem", color: "#6b7280" }}>
            Tidak ada produk ditemukan
          </div>
        ) : (
          filteredProducts.map((product) => (
            <article className="product-card" key={product.id}>
              <ProductArt category={product.kategori} />
              <div>
                <h3 title={product.nama}>{product.nama}</h3>
                <p>{product.kategori}</p>
              </div>
              <div className="product-bottom">
                <span className="price"><Currency value={product.harga} /></span>
                <button 
                  className="add-button" 
                  onClick={() => addItem(product)} 
                  type="button"
                  disabled={product.stok <= 0}
                  title={product.stok <= 0 ? "Stok habis" : "Tambah ke keranjang"}
                >
                  +
                </button>
              </div>
              {product.stok <= 0 && (
                <div style={{ 
                  fontSize: "0.75rem", 
                  color: "#dc2626", 
                  fontWeight: "bold",
                  textAlign: "center" 
                }}>
                  Stok Habis
                </div>
              )}
            </article>
          ))
        )}
      </section>
    </AppShell>
  );
}
