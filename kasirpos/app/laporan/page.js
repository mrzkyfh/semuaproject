"use client";

import { useEffect, useState } from "react";
import { Download, RefreshCw, FileText } from "lucide-react";
import {
  CartesianGrid,
  Line,
  LineChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { AppShell } from "@/components/app-shell";
import { bestSellers, formatRupiah, salesChart, transactions } from "@/lib/demo-data";
import { isSupabaseConfigured } from "@/lib/supabase";
import { Currency } from "@/components/currency";
import { apiFetch } from "@/lib/api";

export default function LaporanPage() {
  const [range, setRange] = useState("today");
  const [loading, setLoading] = useState(true);
  const [lastUpdate, setLastUpdate] = useState(null);
  const [data, setData] = useState({
    total_omset: 0,
    total_transaksi: 0,
    rata_rata: 0,
    metode_terbanyak: "tunai",
    produk_terlaris: [],
    sales_chart: [],
  });

  useEffect(() => {
    if (isSupabaseConfigured) {
      loadReports();
      
      // Auto-refresh setiap 30 detik
      const interval = setInterval(() => {
        loadReports(true); // silent refresh
      }, 30000);
      
      return () => clearInterval(interval);
    } else {
      // Mode demo
      const revenue = transactions.reduce((sum, item) => sum + item.total, 0);
      setData({
        total_omset: revenue,
        total_transaksi: transactions.length,
        rata_rata: Math.round(revenue / transactions.length),
        metode_terbanyak: "QRIS",
        produk_terlaris: bestSellers,
        sales_chart: salesChart,
      });
      setLoading(false);
      setLastUpdate(new Date());
    }
  }, [range]);

  const loadReports = async (silent = false) => {
    if (!silent) setLoading(true);
    try {
      const { data: result, error } = await apiFetch(`/api/reports?range=${range}`);
      
      console.log("Reports API Response:", result); // Debug log
      
      if (!error && result) {
        setData({
          total_omset: result.total_omset || 0,
          total_transaksi: result.total_transaksi || 0,
          rata_rata: result.rata_rata || 0,
          metode_terbanyak: result.metode_terbanyak || "tunai",
          produk_terlaris: result.produk_terlaris || [],
          sales_chart: result.sales_chart || [],
        });
        setLastUpdate(new Date());
      } else {
        console.error("API Error:", error);
      }
    } catch (error) {
      console.error("Error loading reports:", error);
    } finally {
      if (!silent) setLoading(false);
    }
  };

  const handleRefresh = () => {
    loadReports();
  };

  const exportPdf = () => {
    const rangeLabel = range === "today" ? "Hari Ini" : range === "week" ? "Minggu Ini" : "Bulan Ini";
    const now = new Date().toLocaleDateString("id-ID", { day: "2-digit", month: "long", year: "numeric" });

    const rows = data.produk_terlaris.map((item, idx) => `
      <tr>
        <td>${idx + 1}</td>
        <td>${item.nama}</td>
        <td style="text-align:center">${item.qty}</td>
        <td style="text-align:right">${formatRupiah(item.total)}</td>
      </tr>
    `).join("");

    const html = `
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="utf-8" />
        <title>Laporan Penjualan - ${rangeLabel}</title>
        <style>
          * { box-sizing: border-box; margin: 0; padding: 0; }
          body { font-family: 'Segoe UI', Arial, sans-serif; color: #0f1b2d; padding: 40px; font-size: 13px; }
          
          /* Header */
          .header { display: flex; justify-content: space-between; align-items: flex-start; padding-bottom: 16px; border-bottom: 2px solid #0f1b2d; margin-bottom: 24px; }
          .brand { font-size: 22px; font-weight: 800; color: #0f1b2d; }
          .brand span { display: inline-block; background: #0f1b2d; color: white; padding: 4px 10px; border-radius: 6px; margin-right: 8px; font-size: 18px; }
          .meta { text-align: right; color: #64748b; font-size: 12px; }
          .meta strong { display: block; font-size: 16px; color: #0f1b2d; font-weight: 700; margin-bottom: 4px; }
          
          /* Summary cards */
          .cards { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 24px; }
          .card { border: 1px solid #d9e2ef; border-radius: 8px; padding: 14px; background: #fff; }
          .card .label { font-size: 11px; color: #64748b; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 6px; }
          .card .value { font-size: 20px; font-weight: 800; color: #0f1b2d; }
          .card .sub { font-size: 11px; color: #64748b; margin-top: 4px; }
          
          /* Section title */
          .section-title { font-size: 15px; font-weight: 700; margin-bottom: 12px; color: #0f1b2d; display: flex; align-items: center; gap: 8px; }
          .section-title::before { content: ''; display: inline-block; width: 4px; height: 16px; background: #0b8a5b; border-radius: 2px; }
          
          /* Table */
          table { width: 100%; border-collapse: collapse; margin-bottom: 24px; }
          thead tr { background: #f5f8fc; }
          th { padding: 10px 12px; text-align: left; font-size: 11px; font-weight: 700; color: #64748b; text-transform: uppercase; letter-spacing: 0.5px; border-bottom: 2px solid #d9e2ef; }
          td { padding: 10px 12px; border-bottom: 1px solid #edf2f7; font-size: 13px; }
          tr:last-child td { border-bottom: none; }
          tr:nth-child(even) { background: #f8fafc; }
          .no-data { text-align: center; padding: 32px; color: #64748b; }
          
          /* Footer */
          .footer { margin-top: 32px; padding-top: 12px; border-top: 1px solid #d9e2ef; display: flex; justify-content: space-between; color: #64748b; font-size: 11px; }
          
          @media print {
            body { padding: 20px; }
            @page { margin: 1cm; size: A4; }
          }
        </style>
      </head>
      <body>
        <div class="header">
          <div>
            <div class="brand"><span>O</span>OmzetAI</div>
            <div style="color:#64748b;font-size:12px;margin-top:4px">Smart POS System</div>
          </div>
          <div class="meta">
            <strong>Laporan Penjualan</strong>
            Periode: ${rangeLabel}<br/>
            Dicetak: ${now}
          </div>
        </div>

        <div class="cards">
          <div class="card">
            <div class="label">Total Omset</div>
            <div class="value">${formatRupiah(data.total_omset)}</div>
            <div class="sub">Periode ${rangeLabel.toLowerCase()}</div>
          </div>
          <div class="card">
            <div class="label">Total Transaksi</div>
            <div class="value">${data.total_transaksi}</div>
            <div class="sub">Semua metode bayar</div>
          </div>
          <div class="card">
            <div class="label">Rata-rata</div>
            <div class="value">${formatRupiah(Math.round(data.rata_rata))}</div>
            <div class="sub">Per transaksi</div>
          </div>
          <div class="card">
            <div class="label">Metode Terbanyak</div>
            <div class="value" style="font-size:16px">${data.metode_terbanyak.toUpperCase()}</div>
            <div class="sub">Paling sering digunakan</div>
          </div>
        </div>

        <div class="section-title">Produk Terlaris</div>
        <table>
          <thead>
            <tr>
              <th style="width:40px">#</th>
              <th>Nama Produk</th>
              <th style="text-align:center;width:80px">Qty Terjual</th>
              <th style="text-align:right;width:140px">Total Omset</th>
            </tr>
          </thead>
          <tbody>
            ${rows || `<tr><td colspan="4" class="no-data">Belum ada data penjualan</td></tr>`}
          </tbody>
        </table>

        <div class="footer">
          <span>OmzetAI – Smart POS System</span>
          <span>Laporan dibuat otomatis oleh sistem</span>
        </div>
      </body>
      </html>
    `;

    const win = window.open("", "_blank");
    win.document.write(html);
    win.document.close();
    win.focus();
    setTimeout(() => {
      win.print();
    }, 500);
  };

  return (
    <AppShell>
      <div className="section-header">
        <div>
          <h2>Laporan Penjualan</h2>
          <p>Analisis performa penjualan dan produk terlaris</p>
        </div>
      </div>

      {!isSupabaseConfigured && (
        <div className="notice" style={{ marginBottom: "1.5rem" }}>
          ⚠️ Mode Demo - Konfigurasi Supabase untuk data real-time
        </div>
      )}

      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "1.5rem", flexWrap: "wrap", gap: "1rem" }}>
        <div className="toolbar">
          <button 
            className={`chip ${range === "today" ? "active" : ""}`}
            onClick={() => setRange("today")}
            type="button"
          >
            Hari ini
          </button>
          <button 
            className={`chip ${range === "week" ? "active" : ""}`}
            onClick={() => setRange("week")}
            type="button"
          >
            Minggu ini
          </button>
          <button 
            className={`chip ${range === "month" ? "active" : ""}`}
            onClick={() => setRange("month")}
            type="button"
          >
            Bulan ini
          </button>
        </div>
        
        <div style={{ display: "flex", gap: "0.75rem", alignItems: "center" }}>
          {lastUpdate && (
            <span style={{ fontSize: "0.8125rem", color: "#6b7280" }}>
              Update: {lastUpdate.toLocaleTimeString("id-ID")}
            </span>
          )}
          <button 
            className="outline" 
            onClick={handleRefresh} 
            type="button" 
            disabled={loading}
            style={{ display: "flex", alignItems: "center", gap: "0.5rem" }}
          >
            <RefreshCw size={16} className={loading ? "spinning" : ""} /> Refresh
          </button>
          <button 
            className="outline" 
            onClick={exportPdf} 
            type="button" 
            disabled={loading}
            style={{ display: "flex", alignItems: "center", gap: "0.5rem" }}
          >
            <FileText size={16} /> Export PDF
          </button>
        </div>
      </div>

      <section className="metrics-grid">
        <article className="metric-card">
          <span>Total Omset</span>
          <strong>{loading ? "..." : <Currency value={data.total_omset} />}</strong>
          <em>Range: {range === "today" ? "hari ini" : range === "week" ? "7 hari" : "30 hari"}</em>
        </article>
        <article className="metric-card">
          <span>Total Transaksi</span>
          <strong>{loading ? "..." : data.total_transaksi}</strong>
          <em>Semua metode bayar</em>
        </article>
        <article className="metric-card">
          <span>Rata-rata</span>
          <strong>{loading ? "..." : <Currency value={Math.round(data.rata_rata)} />}</strong>
          <em>Per transaksi</em>
        </article>
        <article className="metric-card">
          <span>Metode Terbanyak</span>
          <strong>{loading ? "..." : data.metode_terbanyak.toUpperCase()}</strong>
          <em>Paling sering digunakan</em>
        </article>
      </section>

      <section className="reports-layout">
        <div className="panel-card">
          <h2>Grafik Omset</h2>
          <div className="chart-frame">
            {loading ? (
              <div style={{ display: "flex", alignItems: "center", justifyContent: "center", height: "260px" }}>
                Loading...
              </div>
            ) : data.sales_chart.length === 0 ? (
              <div style={{ display: "flex", alignItems: "center", justifyContent: "center", height: "260px", color: "#6b7280" }}>
                Belum ada data penjualan
              </div>
            ) : (
              <ResponsiveContainer width="100%" height={260}>
                <LineChart data={data.sales_chart} margin={{ top: 16, right: 22, bottom: 8, left: 0 }}>
                  <CartesianGrid stroke="#e2e8f0" strokeDasharray="4 4" />
                  <XAxis dataKey="tanggal" stroke="#64748b" />
                  <YAxis stroke="#64748b" tickFormatter={(value) => `${value / 1000000}jt`} />
                  <Tooltip formatter={(value) => formatRupiah(value)} />
                  <Line
                    dataKey="omset"
                    dot={{ r: 4, strokeWidth: 2 }}
                    stroke="#087f5b"
                    strokeWidth={3}
                    type="monotone"
                  />
                </LineChart>
              </ResponsiveContainer>
            )}
          </div>
        </div>
        <div className="table-wrap">
          <div style={{ padding: "1.5rem 1.5rem 1rem", borderBottom: "1px solid #e5e7eb" }}>
            <h3 style={{ margin: 0, fontSize: "1.125rem", fontWeight: "700" }}>Produk Terlaris</h3>
            <p style={{ margin: "0.25rem 0 0", color: "#6b7280", fontSize: "0.875rem" }}>
              Top produk dengan penjualan tertinggi
            </p>
          </div>
          <div style={{ overflowX: "auto" }}>
            <table>
            <thead>
              <tr>
                <th>Produk</th>
                <th>Qty</th>
                <th>Total Omset</th>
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
                    <td>{item.qty}</td>
                    <td><Currency value={item.total} /></td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
        </div>
      </section>
    </AppShell>
  );
}
