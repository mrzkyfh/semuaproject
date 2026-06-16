"use client";

import { useState, useEffect } from "react";
import toast from "react-hot-toast";
import { AppShell } from "@/components/app-shell";
import { products as initialProducts } from "@/lib/demo-data";
import { isSupabaseConfigured } from "@/lib/supabase";
import { Currency } from "@/components/currency";
import { Trash2, Edit2, Plus, Package } from "lucide-react";
import { apiFetch } from "@/lib/api";

export default function ProdukPage() {
  const [products, setProducts] = useState(initialProducts);
  const [categories, setCategories] = useState([
    "Food", "Drinks", "Snacks", "Electronics", "Personal Care", "Sports"
  ]);
  const [form, setForm] = useState({
    nama: "",
    harga: "",
    stok: "",
    stok_minimum: "5",
    kategori: "Food",
    barcode: "",
  });
  const [loading, setLoading] = useState(false);
  const [editingId, setEditingId] = useState(null);

  // Load products dari API jika Supabase configured
  useEffect(() => {
    if (isSupabaseConfigured) {
      loadProducts();
    }
    
    // Load categories from localStorage
    const savedCategories = localStorage.getItem("categories");
    if (savedCategories) {
      const cats = JSON.parse(savedCategories);
      setCategories(cats.map(c => c.name));
      if (cats.length > 0 && !form.kategori) {
        setForm(prev => ({ ...prev, kategori: cats[0].name }));
      }
    }
  }, []);

  const loadProducts = async () => {
    try {
      const { data, error } = await apiFetch("/api/products");
      if (!error && data) {
        setProducts(data.products);
      }
    } catch (error) {
      console.error("Error loading products:", error);
    }
  };

  // Format number dengan titik ribuan
  const formatNumber = (value) => {
    if (!value) return "";
    return value.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ".");
  };

  // Parse number dari format dengan titik
  const parseNumber = (value) => {
    return value.replace(/\./g, "");
  };

  // Handle input harga dengan format
  const handleHargaChange = (event) => {
    const value = event.target.value.replace(/\./g, ""); // Hapus titik
    if (value === "" || /^\d+$/.test(value)) {
      setForm((prev) => ({ ...prev, harga: value }));
    }
  };

  const addProduct = async (event) => {
    event.preventDefault();
    
    if (!form.nama || Number(form.harga) < 1) {
      toast.error("Nama dan harga wajib valid.");
      return;
    }

    setLoading(true);

    try {
      if (isSupabaseConfigured) {
        // Simpan ke database via API
        const { data, error } = await apiFetch("/api/products", {
          method: editingId ? "PUT" : "POST",
          body: JSON.stringify({
            ...(editingId && { id: editingId }),
            nama: form.nama,
            harga: Number(form.harga),
            stok: Number(form.stok || 0),
            stok_minimum: Number(form.stok_minimum || 5),
            kategori: form.kategori,
            barcode: form.barcode || null,
          }),
        });

        if (error) {
          throw new Error(error);
        }

        toast.success(editingId ? "Produk berhasil diupdate!" : "Produk berhasil ditambahkan!");
        await loadProducts();
        setEditingId(null);
      } else {
        // Mode demo - simpan ke state lokal
        if (editingId) {
          setProducts((items) =>
            items.map((item) =>
              item.id === editingId
                ? {
                    ...item,
                    nama: form.nama,
                    harga: Number(form.harga),
                    stok: Number(form.stok || 0),
                    stok_minimum: Number(form.stok_minimum || 5),
                    kategori: form.kategori,
                  }
                : item
            )
          );
          toast.success("Produk diupdate (mode demo)");
          setEditingId(null);
        } else {
          setProducts((items) => [
            {
              id: crypto.randomUUID(),
              nama: form.nama,
              harga: Number(form.harga),
              stok: Number(form.stok || 0),
              stok_minimum: Number(form.stok_minimum || 5),
              kategori: form.kategori,
            },
            ...items,
          ]);
          toast.success("Produk ditambahkan (mode demo)");
        }
      }

      setForm({ nama: "", harga: "", stok: "", stok_minimum: "5", kategori: "Food", barcode: "" });
    } catch (error) {
      toast.error(error.message);
    } finally {
      setLoading(false);
    }
  };

  const editProduct = (product) => {
    setForm({
      nama: product.nama,
      harga: product.harga.toString(),
      stok: product.stok.toString(),
      stok_minimum: product.stok_minimum?.toString() || "5",
      kategori: product.kategori,
      barcode: product.barcode || "",
    });
    setEditingId(product.id);
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  const deleteProduct = async (id) => {
    if (!confirm("Yakin ingin menghapus produk ini?")) return;

    try {
      if (isSupabaseConfigured) {
        const { data, error } = await apiFetch(`/api/products?id=${id}`, {
          method: "DELETE",
        });

        if (error) {
          throw new Error(error);
        }

        toast.success("Produk berhasil dihapus!");
        await loadProducts();
      } else {
        setProducts((items) => items.filter((item) => item.id !== id));
        toast.success("Produk dihapus (mode demo)");
      }
    } catch (error) {
      toast.error(error.message);
    }
  };

  const cancelEdit = () => {
    setEditingId(null);
    setForm({ nama: "", harga: "", stok: "", stok_minimum: "5", kategori: "Food", barcode: "" });
  };

  const lowStockProducts = products.filter((p) => p.stok <= (p.stok_minimum || 5));

  return (
    <AppShell>
      <div className="section-header">
        <div>
          <h2>Manajemen Produk</h2>
          <p>Kelola produk, stok, dan kategori dengan mudah</p>
        </div>
        {!isSupabaseConfigured && (
          <div className="notice" style={{ marginTop: "1rem" }}>
            ⚠️ Mode Demo - Konfigurasi Supabase untuk menyimpan data permanen
          </div>
        )}
      </div>

      {/* Alert Stok Rendah */}
      {lowStockProducts.length > 0 && (
        <div className="notice" style={{ background: "#fef3c7", borderColor: "#f59e0b", marginBottom: "1.5rem" }}>
          <Package size={20} style={{ marginRight: "0.5rem" }} />
          <strong>Peringatan Stok Rendah:</strong> {lowStockProducts.length} produk perlu direstock
        </div>
      )}

      {/* Form Tambah/Edit Produk */}
      <section className="dashboard-band" style={{ gridTemplateColumns: "1fr", maxWidth: "800px", margin: "1.5rem auto" }}>
        <form className="form-grid" onSubmit={addProduct} style={{ width: "100%" }}>
          <div style={{ marginBottom: "1.5rem" }}>
            <h2 style={{ display: "flex", alignItems: "center", gap: "0.5rem", margin: "0 0 0.5rem 0" }}>
              {editingId ? <Edit2 size={20} /> : <Plus size={20} />}
              {editingId ? "Edit Produk" : "Tambah Produk Baru"}
            </h2>
            <p style={{ margin: 0, color: "#6b7280", fontSize: "0.875rem" }}>
              Isi form di bawah untuk {editingId ? "mengupdate" : "menambahkan"} produk
            </p>
          </div>
          
          <div style={{ display: "grid", gap: "1rem" }}>
            <div>
              <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                Nama Produk *
              </label>
              <input
                onChange={(event) => setForm((value) => ({ ...value, nama: event.target.value }))}
                placeholder="Contoh: Kopi Susu Gula Aren"
                value={form.nama}
                required
                style={{ width: "100%", fontSize: "1rem", padding: "0.75rem" }}
              />
            </div>
            
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "1rem" }}>
              <div>
                <label style={{ 
                  display: "block", 
                  marginBottom: "0.5rem", 
                  fontWeight: "600", 
                  fontSize: "0.875rem" 
                }}>
                  Harga *
                </label>
                <input
                  onChange={handleHargaChange}
                  placeholder="15.000"
                  type="text"
                  value={formatNumber(form.harga)}
                  required
                  style={{ width: "100%", fontSize: "1rem", padding: "0.75rem" }}
                />
                {form.harga && (
                  <div style={{ fontSize: "0.75rem", color: "#6b7280", marginTop: "0.375rem" }}>
                    Rp {formatNumber(form.harga)}
                  </div>
                )}
              </div>
              <div>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                  Kategori *
                </label>
                <select
                  onChange={(event) => setForm((value) => ({ ...value, kategori: event.target.value }))}
                  value={form.kategori}
                  style={{ width: "100%", fontSize: "1rem", padding: "0.75rem" }}
                >
                  {categories.map((cat) => (
                    <option key={cat} value={cat}>
                      {cat}
                    </option>
                  ))}
                </select>
                <div style={{ fontSize: "0.75rem", color: "#6b7280", marginTop: "0.375rem" }}>
                  Kelola kategori di menu Pengaturan
                </div>
              </div>
            </div>

            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "1rem" }}>
              <div>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                  Stok Awal
                </label>
                <input
                  min="0"
                  onChange={(event) => setForm((value) => ({ ...value, stok: event.target.value }))}
                  placeholder="100"
                  type="number"
                  value={form.stok}
                  style={{ width: "100%", fontSize: "1rem", padding: "0.75rem" }}
                />
              </div>
              <div>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                  Stok Minimum
                </label>
                <input
                  min="0"
                  onChange={(event) => setForm((value) => ({ ...value, stok_minimum: event.target.value }))}
                  placeholder="5"
                  type="number"
                  value={form.stok_minimum}
                  style={{ width: "100%", fontSize: "1rem", padding: "0.75rem" }}
                />
              </div>
            </div>

            <div>
              <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                Barcode (Opsional)
              </label>
              <input
                onChange={(event) => setForm((value) => ({ ...value, barcode: event.target.value }))}
                placeholder="1234567890123"
                value={form.barcode}
                style={{ width: "100%", fontSize: "1rem", padding: "0.75rem" }}
              />
            </div>
          </div>

          <div style={{ display: "flex", gap: "0.75rem", marginTop: "1.5rem" }}>
            <button 
              className="primary" 
              type="submit" 
              disabled={loading}
              style={{ flex: 1, padding: "0.875rem", fontSize: "1rem", minHeight: "48px" }}
            >
              {loading ? "Menyimpan..." : editingId ? "💾 Update Produk" : "➕ Tambah Produk"}
            </button>
            {editingId && (
              <button
                type="button"
                onClick={cancelEdit}
                className="outline"
                style={{ padding: "0.875rem 1.5rem", fontSize: "1rem", minHeight: "48px" }}
              >
                Batal
              </button>
            )}
          </div>
        </form>
      </section>

      {/* Tabel Produk */}
      <div style={{ marginTop: "2rem" }}>
        <div className="table-wrap">
          <div style={{ padding: "1.5rem 1.5rem 1rem", borderBottom: "1px solid #e5e7eb" }}>
            <h3 style={{ margin: 0, fontSize: "1.25rem", fontWeight: "700" }}>
              Daftar Produk ({products.length})
            </h3>
            <p style={{ margin: "0.25rem 0 0", color: "#6b7280", fontSize: "0.875rem" }}>
              Kelola semua produk yang tersedia di toko
            </p>
          </div>
          <div style={{ overflowX: "auto" }}>
            <table>
              <thead>
                <tr>
                  <th style={{ minWidth: "200px" }}>Produk</th>
                  <th style={{ minWidth: "120px" }}>Kategori</th>
                  <th style={{ minWidth: "120px", textAlign: "right" }}>Harga</th>
                  <th style={{ minWidth: "80px", textAlign: "center" }}>Stok</th>
                  <th style={{ minWidth: "100px", textAlign: "center" }}>Min. Stok</th>
                  <th style={{ minWidth: "140px", textAlign: "center" }}>Status</th>
                  <th style={{ minWidth: "120px", textAlign: "center" }}>Aksi</th>
                </tr>
              </thead>
              <tbody>
                {products.length === 0 ? (
                  <tr>
                    <td colSpan="7" style={{ textAlign: "center", padding: "3rem", color: "#6b7280" }}>
                      <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: "1rem" }}>
                        <Package size={48} style={{ opacity: 0.3 }} />
                        <div>
                          <p style={{ margin: 0, fontWeight: "600", fontSize: "1.125rem" }}>Belum ada produk</p>
                          <p style={{ margin: "0.5rem 0 0", fontSize: "0.875rem" }}>Tambahkan produk pertama Anda menggunakan form di atas</p>
                        </div>
                      </div>
                    </td>
                  </tr>
                ) : (
                  products.map((product) => (
                    <tr key={product.id}>
                      <td>
                        <div>
                          <strong style={{ fontSize: "0.9375rem" }}>{product.nama}</strong>
                          {product.barcode && (
                            <div style={{ fontSize: "0.8125rem", color: "#6b7280", marginTop: "0.25rem", fontFamily: "monospace" }}>
                              📦 {product.barcode}
                            </div>
                          )}
                        </div>
                      </td>
                      <td>
                        <span style={{ 
                          display: "inline-block",
                          padding: "0.375rem 0.75rem", 
                          background: "#f3f4f6", 
                          borderRadius: "0.5rem",
                          fontSize: "0.8125rem",
                          fontWeight: "600"
                        }}>
                          {product.kategori}
                        </span>
                      </td>
                      <td style={{ textAlign: "right" }}>
                        <strong style={{ fontSize: "0.9375rem" }}><Currency value={product.harga} /></strong>
                      </td>
                      <td style={{ textAlign: "center" }}>
                        <span style={{ 
                          fontWeight: product.stok <= (product.stok_minimum || 5) ? "bold" : "600",
                          color: product.stok <= (product.stok_minimum || 5) ? "#dc2626" : "#059669",
                          fontSize: "0.9375rem"
                        }}>
                          {product.stok}
                        </span>
                      </td>
                      <td style={{ textAlign: "center", color: "#6b7280", fontSize: "0.9375rem" }}>
                        {product.stok_minimum || 5}
                      </td>
                      <td style={{ textAlign: "center" }}>
                        <span className={`status ${product.stok <= (product.stok_minimum || 5) ? "low" : ""}`} style={{ fontSize: "0.8125rem" }}>
                          {product.stok <= (product.stok_minimum || 5) ? "⚠️ Stok Rendah" : "✓ Tersedia"}
                        </span>
                      </td>
                      <td>
                        <div style={{ display: "flex", gap: "0.5rem", justifyContent: "center" }}>
                          <button
                            onClick={() => editProduct(product)}
                            style={{
                              padding: "0.5rem 0.75rem",
                              background: "#3b82f6",
                              color: "white",
                              border: "none",
                              borderRadius: "0.5rem",
                              cursor: "pointer",
                              display: "flex",
                              alignItems: "center",
                              gap: "0.375rem",
                              fontSize: "0.875rem",
                              fontWeight: "600",
                              transition: "all 0.2s"
                            }}
                            title="Edit produk"
                          >
                            <Edit2 size={14} />
                          </button>
                          <button
                            onClick={() => deleteProduct(product.id)}
                            style={{
                              padding: "0.5rem 0.75rem",
                              background: "#ef4444",
                              color: "white",
                              border: "none",
                              borderRadius: "0.5rem",
                              cursor: "pointer",
                              display: "flex",
                              alignItems: "center",
                              gap: "0.375rem",
                              fontSize: "0.875rem",
                              fontWeight: "600",
                              transition: "all 0.2s"
                            }}
                            title="Hapus produk"
                          >
                            <Trash2 size={14} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </AppShell>
  );
}
