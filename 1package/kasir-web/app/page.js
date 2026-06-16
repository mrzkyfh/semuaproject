"use client";

import { useEffect, useState } from "react";
import { AppShell } from "@/components/app-shell";
import { bestSellers, formatRupiah, products, salesChart, transactions } from "@/lib/demo-data";
import { isSupabaseConfigured } from "@/lib/supabase";
import { Currency } from "@/components/currency";
import { apiFetch } from "@/lib/api";

export default function DashboardPage() {
  const [data, setData] = useState({
    omset_hari_ini: 0,
    transaksi_hari_ini: 0,
    rata_rata_transaksi: 0,
    stok_rendah: [],
    produk_terlaris: [],
    salesChart: [],
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (isSupabaseConfigured) {
      loadDashboardData();
    } else {
      // Mode demo
      const today = new Date().toISOString().split("T")[0];
      const todayTransactions = transactions.filter(t => t.created_at.startsWith(today));
      const revenue = todayTransactions.reduce((sum, transaction) => sum + transaction.total, 0);
      
      setData({
        omset_hari_ini: revenue,
        transaksi_hari_ini: todayTransactions.length,
        rata_rata_transaksi: todayTransactions.length > 0 ? Math.round(revenue / todayTransactions.length) : 0,
        stok_rendah: products.filter((p) => p.stok <= p.stok_minimum),
        produk_terlaris: bestSellers,
        salesChart: salesChart,
      });
      setLoading(false);
    }
  }, []);

  const loadDashboardData = async () => {
    try {
      const { data: result, error } = await apiFetch("/api/dashboard");
      if (!error && result) {
        setData({
          omset_hari_ini: result.omset_hari_ini || 0,
          transaksi_hari_ini: result.transaksi_hari_ini || 0,
          rata_rata_transaksi: result.rata_rata_transaksi || 0,
          stok_rendah: result.stok_rendah || [],
          produk_terlaris: result.produk_terlaris || [],
          salesChart: result.salesChart || [],
        });
      }
    } catch (error) {
      console.error("Error loading dashboard:", error);
    } finally {
      setLoading(false);
    }
  };

  const lowStockCount = data.stok_rendah.length;

  return (
    <AppShell>
      {!isSupabaseConfigured && (
        <div className="notice" style={{ marginBottom: "1.5rem" }}>
          ⚠️ Mode Demo - Konfigurasi Supabase untuk data real-time
        </div>
      )}

      <div className="section-header">
        <div>
          <h2>Dashboard</h2>
          <p>Ringkasan performa toko dan metrik penjualan hari ini</p>
        </div>
      </div>

      <section className="metrics-grid">
        <article className="metric-card">
          <span>Omset Hari Ini</span>
          <strong>{loading ? "..." : <Currency value={data.omset_hari_ini} />}</strong>
          <em>Total penjualan hari ini</em>
        </article>
        <article className="metric-card">
          <span>Transaksi</span>
          <strong>{loading ? "..." : data.transaksi_hari_ini}</strong>
          <em>Rata-rata <Currency value={Math.round(data.rata_rata_transaksi)} /></em>
        </article>
        <article className="metric-card">
          <span>Produk Terjual</span>
          <strong>{loading ? "..." : data.produk_terlaris.reduce((sum, p) => sum + (p.qty_terjual || p.qty || 0), 0)}</strong>
          <em>{products.length} produk aktif</em>
        </article>
        <article className="metric-card warn">
          <span>Stok Rendah</span>
          <strong>{loading ? "..." : lowStockCount}</strong>
          <em>Perlu restock</em>
        </article>
      </section>

      <section className="dashboard-band">
        <div>
          <h2>Ringkasan penjualan</h2>
          <p className="muted">Monitor performa toko, tren omset, dan item prioritas dalam satu tampilan ringkas.</p>
        </div>
        <div className="chart-bars" aria-label="Grafik omset harian">
          {data.salesChart.map((item, idx) => (
            <span key={idx} style={{ height: `${Math.max(24, item.omset / 60000)}%` }} />
          ))}
        </div>
      </section>

      <section className="dashboard-band">
        <div>
          <h2>Produk terlaris</h2>
          <p className="muted">Top 10 produk dengan penjualan tertinggi</p>
        </div>
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Produk</th>
                <th>Qty</th>
                <th>Omset</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan="3" style={{ textAlign: "center", padding: "2rem" }}>
                    Loading...
                  </td>
                </tr>
              ) : data.produk_terlaris.length === 0 ? (
                <tr>
                  <td colSpan="3" style={{ textAlign: "center", padding: "2rem", color: "#6b7280" }}>
                    Belum ada data penjualan
                  </td>
                </tr>
              ) : (
                data.produk_terlaris.map((item, idx) => (
                  <tr key={idx}>
                    <td>{item.nama}</td>
                    <td>{item.qty_terjual || item.qty}</td>
                    <td><Currency value={item.total_omset || item.total} /></td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </section>
    </AppShell>
  );
}
