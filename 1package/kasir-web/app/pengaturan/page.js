"use client";

import { useState, useEffect } from "react";
import toast from "react-hot-toast";
import { AppShell } from "@/components/app-shell";
import { Settings, Percent, Tag, Plus, Edit2, Trash2 } from "lucide-react";

export default function PengaturanPage() {
  const [taxRate, setTaxRate] = useState(8);
  const [categories, setCategories] = useState([
    { id: "1", name: "Food", color: "#fef3c7" },
    { id: "2", name: "Drinks", color: "#dbeafe" },
    { id: "3", name: "Snacks", color: "#fce7f3" },
    { id: "4", name: "Electronics", color: "#e0e7ff" },
    { id: "5", name: "Personal Care", color: "#d9f4ea" },
    { id: "6", name: "Sports", color: "#ffe4e6" },
  ]);
  const [newCategory, setNewCategory] = useState({ name: "", color: "#dbeafe" });
  const [editingCategory, setEditingCategory] = useState(null);

  // Load settings dari localStorage
  useEffect(() => {
    const savedTax = localStorage.getItem("taxRate");
    const savedCategories = localStorage.getItem("categories");
    
    if (savedTax) {
      setTaxRate(Number(savedTax));
    }
    
    if (savedCategories) {
      setCategories(JSON.parse(savedCategories));
    }
  }, []);

  const saveTaxRate = () => {
    if (taxRate < 0 || taxRate > 100) {
      toast.error("Tax rate harus antara 0-100%");
      return;
    }
    
    localStorage.setItem("taxRate", taxRate.toString());
    toast.success("Tax rate berhasil disimpan!");
  };

  const addCategory = () => {
    if (!newCategory.name.trim()) {
      toast.error("Nama kategori tidak boleh kosong");
      return;
    }

    const category = {
      id: Date.now().toString(),
      name: newCategory.name.trim(),
      color: newCategory.color,
    };

    const updatedCategories = [...categories, category];
    setCategories(updatedCategories);
    localStorage.setItem("categories", JSON.stringify(updatedCategories));
    setNewCategory({ name: "", color: "#dbeafe" });
    toast.success("Kategori berhasil ditambahkan!");
  };

  const updateCategory = () => {
    if (!editingCategory.name.trim()) {
      toast.error("Nama kategori tidak boleh kosong");
      return;
    }

    const updatedCategories = categories.map((cat) =>
      cat.id === editingCategory.id ? editingCategory : cat
    );
    setCategories(updatedCategories);
    localStorage.setItem("categories", JSON.stringify(updatedCategories));
    setEditingCategory(null);
    toast.success("Kategori berhasil diupdate!");
  };

  const deleteCategory = (id) => {
    if (!confirm("Yakin ingin menghapus kategori ini?")) return;

    const updatedCategories = categories.filter((cat) => cat.id !== id);
    setCategories(updatedCategories);
    localStorage.setItem("categories", JSON.stringify(updatedCategories));
    toast.success("Kategori berhasil dihapus!");
  };

  const colorOptions = [
    { name: "Kuning", value: "#fef3c7" },
    { name: "Biru", value: "#dbeafe" },
    { name: "Pink", value: "#fce7f3" },
    { name: "Ungu", value: "#e0e7ff" },
    { name: "Hijau", value: "#d9f4ea" },
    { name: "Merah", value: "#ffe4e6" },
    { name: "Abu", value: "#f3f4f6" },
  ];

  return (
    <AppShell>
      <div className="section-header">
        <div>
          <h2 style={{ display: "flex", alignItems: "center", gap: "0.75rem" }}>
            <Settings size={28} />
            Pengaturan
          </h2>
          <p>Kelola pengaturan aplikasi, tax, dan kategori produk</p>
        </div>
      </div>

      {/* Tax Settings */}
      <section className="dashboard-band" style={{ gridTemplateColumns: "1fr", maxWidth: "800px", margin: "0 auto 2rem" }}>
        <div>
          <h2 style={{ display: "flex", alignItems: "center", gap: "0.5rem", margin: "0 0 0.5rem 0" }}>
            <Percent size={20} />
            Pengaturan Pajak (Tax)
          </h2>
          <p style={{ margin: "0 0 1.5rem 0", color: "#6b7280", fontSize: "0.875rem" }}>
            Atur persentase pajak yang akan ditambahkan pada setiap transaksi
          </p>

          <div style={{ display: "flex", gap: "1rem", alignItems: "flex-end" }}>
            <div style={{ flex: 1 }}>
              <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                Tax Rate (%)
              </label>
              <input
                type="number"
                min="0"
                max="100"
                step="0.1"
                value={taxRate}
                onChange={(e) => setTaxRate(Number(e.target.value))}
                style={{ 
                  width: "100%", 
                  fontSize: "1.5rem", 
                  padding: "0.875rem",
                  fontWeight: "700",
                  textAlign: "center"
                }}
              />
              <div style={{ fontSize: "0.75rem", color: "#6b7280", marginTop: "0.5rem" }}>
                Contoh: Jika harga Rp 100.000, tax {taxRate}% = Rp {(100000 * taxRate / 100).toLocaleString("id-ID")}
              </div>
            </div>
            <button 
              className="primary" 
              onClick={saveTaxRate}
              style={{ padding: "0.875rem 2rem", fontSize: "1rem", minHeight: "56px" }}
            >
              💾 Simpan
            </button>
          </div>
        </div>
      </section>

      {/* Category Management */}
      <section style={{ maxWidth: "1000px", margin: "0 auto" }}>
        <div style={{ marginBottom: "1.5rem" }}>
          <h2 style={{ display: "flex", alignItems: "center", gap: "0.5rem", margin: "0 0 0.5rem 0" }}>
            <Tag size={20} />
            Manajemen Kategori
          </h2>
          <p style={{ margin: 0, color: "#6b7280", fontSize: "0.875rem" }}>
            Tambah, edit, atau hapus kategori produk
          </p>
        </div>

        {/* Add New Category Form */}
        <div className="dashboard-band" style={{ gridTemplateColumns: "1fr", marginBottom: "2rem" }}>
          <div>
            <h3 style={{ margin: "0 0 1rem 0", fontSize: "1.125rem", fontWeight: "700" }}>
              {editingCategory ? "Edit Kategori" : "Tambah Kategori Baru"}
            </h3>
            
            <div style={{ display: "grid", gridTemplateColumns: "1fr 200px auto", gap: "1rem", alignItems: "flex-end" }}>
              <div>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                  Nama Kategori
                </label>
                <input
                  type="text"
                  placeholder="Contoh: Makanan Ringan"
                  value={editingCategory ? editingCategory.name : newCategory.name}
                  onChange={(e) => {
                    if (editingCategory) {
                      setEditingCategory({ ...editingCategory, name: e.target.value });
                    } else {
                      setNewCategory({ ...newCategory, name: e.target.value });
                    }
                  }}
                  style={{ width: "100%", fontSize: "1rem", padding: "0.75rem" }}
                />
              </div>

              <div>
                <label style={{ display: "block", marginBottom: "0.5rem", fontWeight: "600", fontSize: "0.875rem" }}>
                  Warna
                </label>
                <select
                  value={editingCategory ? editingCategory.color : newCategory.color}
                  onChange={(e) => {
                    if (editingCategory) {
                      setEditingCategory({ ...editingCategory, color: e.target.value });
                    } else {
                      setNewCategory({ ...newCategory, color: e.target.value });
                    }
                  }}
                  style={{ 
                    width: "100%", 
                    fontSize: "1rem", 
                    padding: "0.75rem",
                    background: editingCategory ? editingCategory.color : newCategory.color
                  }}
                >
                  {colorOptions.map((color) => (
                    <option key={color.value} value={color.value}>
                      {color.name}
                    </option>
                  ))}
                </select>
              </div>

              {editingCategory ? (
                <div style={{ display: "flex", gap: "0.5rem" }}>
                  <button 
                    className="primary" 
                    onClick={updateCategory}
                    style={{ padding: "0.75rem 1.5rem", minHeight: "48px" }}
                  >
                    💾 Update
                  </button>
                  <button 
                    className="outline" 
                    onClick={() => setEditingCategory(null)}
                    style={{ padding: "0.75rem 1rem", minHeight: "48px" }}
                  >
                    Batal
                  </button>
                </div>
              ) : (
                <button 
                  className="primary" 
                  onClick={addCategory}
                  style={{ padding: "0.75rem 1.5rem", minHeight: "48px", display: "flex", alignItems: "center", gap: "0.5rem" }}
                >
                  <Plus size={18} /> Tambah
                </button>
              )}
            </div>
          </div>
        </div>

        {/* Categories List */}
        <div className="table-wrap">
          <div style={{ padding: "1.5rem 1.5rem 1rem", borderBottom: "1px solid #e5e7eb" }}>
            <h3 style={{ margin: 0, fontSize: "1.125rem", fontWeight: "700" }}>
              Daftar Kategori ({categories.length})
            </h3>
            <p style={{ margin: "0.25rem 0 0", color: "#6b7280", fontSize: "0.875rem" }}>
              Kelola semua kategori produk yang tersedia
            </p>
          </div>
          
          <div style={{ overflowX: "auto" }}>
            <table>
              <thead>
                <tr>
                  <th style={{ width: "60px" }}>Preview</th>
                  <th>Nama Kategori</th>
                  <th style={{ width: "150px" }}>Warna</th>
                  <th style={{ width: "150px", textAlign: "center" }}>Aksi</th>
                </tr>
              </thead>
              <tbody>
                {categories.map((category) => (
                  <tr key={category.id}>
                    <td>
                      <div style={{
                        width: "40px",
                        height: "40px",
                        borderRadius: "8px",
                        background: category.color,
                        border: "2px solid #e5e7eb"
                      }} />
                    </td>
                    <td>
                      <strong style={{ fontSize: "1rem" }}>{category.name}</strong>
                    </td>
                    <td>
                      <code style={{ 
                        fontSize: "0.875rem", 
                        background: "#f3f4f6", 
                        padding: "0.25rem 0.5rem",
                        borderRadius: "4px"
                      }}>
                        {category.color}
                      </code>
                    </td>
                    <td>
                      <div style={{ display: "flex", gap: "0.5rem", justifyContent: "center" }}>
                        <button
                          onClick={() => setEditingCategory(category)}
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
                          }}
                          title="Edit kategori"
                        >
                          <Edit2 size={14} />
                        </button>
                        <button
                          onClick={() => deleteCategory(category.id)}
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
                          }}
                          title="Hapus kategori"
                        >
                          <Trash2 size={14} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </section>
    </AppShell>
  );
}
