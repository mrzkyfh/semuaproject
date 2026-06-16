"use client";

import { useEffect, useState } from "react";
import { AppShell } from "@/components/app-shell";
import { formatRupiah, transactions as demoTransactions } from "@/lib/demo-data";
import { isSupabaseConfigured } from "@/lib/supabase";
import { Currency } from "@/components/currency";
import { Receipt, Search, RefreshCw, Eye } from "lucide-react";
import { apiFetch } from "@/lib/api";

export default function RiwayatPage() {
  const [transactions, setTransactions] = useState(demoTransactions);
  const [loading, setLoading] = useState(true);
  const [searchQuery, setSearchQuery] = useState("");
  const [filterStatus, setFilterStatus] = useState("all");
  const [filterMetode, setFilterMetode] = useState("all");
  const [lastUpdate, setLastUpdate] = useState(null);
  const [selectedTransaction, setSelectedTransaction] = useState(null);

  useEffect(() => {
    loadTransactions();
    
    // Auto-refresh setiap 30 detik jika Supabase configured
    if (isSupabaseConfigured) {
      const interval = setInterval(() => {
        loadTransactions(true);
      }, 30000);
      
      return () => clearInterval(interval);
    }
  }, []);

  const loadTransactions = async (silent = false) => {
    if (!silent) setLoading(true);
    
    try {
      if (isSupabaseConfigured) {
        const { data, error } = await apiFetch("/api/transactions");
        if (!error && data) {
          setTransactions(data.transactions || []);
        }
      } else {
        // Mode demo - generate more demo data
        const demoData = Array.from({ length: 20 }, (_, i) => ({
          id: `t${i + 1}`,
          total: Math.floor(Math.random() * 500000) + 50000,
          metode_bayar: ["tunai", "qris", "transfer"][Math.floor(Math.random() * 3)],
          status: ["paid", "void"][Math.floor(Math.random() * 10) > 8 ? 1 : 0],
          created_at: new Date(Date.now() - Math.random() * 7 * 24 * 60 * 60 * 1000).toISOString(),
          kasir_id: null,
        }));
        setTransactions(demoData);
      }
      setLastUpdate(new Date());
    } catch (error) {
      console.error("Error loading transactions:", error);
    } finally {
      if (!silent) setLoading(false);
    }
  };

  const handleRefresh = () => {
    loadTransactions();
  };

  const filteredTransactions = transactions.filter((t) => {
    const matchSearch = t.id.toLowerCase().includes(searchQuery.toLowerCase());
    const matchStatus = filterStatus === "all" || t.status === filterStatus;
    const matchMetode = filterMetode === "all" || t.metode_bayar === filterMetode;
    return matchSearch && matchStatus && matchMetode;
  });

  const formatDate = (dateString) => {
    const date = new Date(dateString);
    return date.toLocaleDateString("id-ID", {
      day: "2-digit",
      month: "short",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  const getStatusBadge = (status) => {
    const styles = {
      paid: { bg: "#d9f4ea", color: "#075e48", text: "✓ Lunas" },
      void: { bg: "#ffe4e6", color: "#991b1b", text: "✗ Batal" },
      draft: { bg: "#fef3c7", color: "#854d0e", text: "⏳ Draft" },
    };
    const style = styles[status] || styles.paid;
    return (
      <span style={{
        padding: "0.375rem 0.75rem",
        borderRadius: "999px",
        background: style.bg,
        color: style.color,
        fontSize: "0.8125rem",
        fontWeight: "700",
      }}>
        {style.text}
      </span>
    );
  };

  const getMetodeBadge = (metode) => {
    const styles = {
      tunai: { bg: "#e0f2fe", color: "#075985", icon: "💵" },
      qris: { bg: "#f3e8ff", color: "#6b21a8", icon: "📱" },
      transfer: { bg: "#dbeafe", color: "#1e40af", icon: "🏦" },
    };
    const style = styles[metode] || styles.tunai;
    return (
      <span style={{
        padding: "0.375rem 0.75rem",
        borderRadius: "0.5rem",
        background: style.bg,
        color: style.color,
        fontSize: "0.8125rem",
        fontWeight: "600",
        display: "inline-flex",
        alignItems: "center",
        gap: "0.375rem",
      }}>
        <span>{style.icon}</span>
        <span>{metode.toUpperCase()}</span>
      </span>
    );
  };

  return (
    <AppShell>
      <div className="section-header" style={{ marginBottom: "2rem" }}>
        <div>
          <h2 style={{ marginBottom: "0.5rem" }}>Riwayat Pesanan</h2>
          <p style={{ margin: 0 }}>Lihat semua transaksi yang telah dilakukan</p>
        </div>
        {!isSupabaseConfigured && (
          <div className="notice" style={{ marginTop: "1rem" }}>
            ⚠️ Mode Demo - Konfigurasi Supabase untuk data real-time
          </div>
        )}
      </div>

      {/* Filters */}
      <div style={{ 
        display: "flex", 
        gap: "1rem", 
        marginBottom: "2rem",
        flexWrap: "wrap",
        alignItems: "center"
      }}>
        <div style={{ flex: "1", minWidth: "250px" }}>
          <label className="search-box" style={{ width: "100%" }}>
            <Search size={20} />
            <input
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Cari ID transaksi..."
              type="search"
              value={searchQuery}
            />
          </label>
        </div>

        <select
          value={filterStatus}
          onChange={(e) => setFilterStatus(e.target.value)}
          style={{ 
            padding: "0.75rem 1rem",
            borderRadius: "0.5rem",
            border: "1px solid #d1d5db",
            fontSize: "0.9375rem"
          }}
        >
          <option value="all">Semua Status</option>
          <option value="paid">Lunas</option>
          <option value="void">Batal</option>
          <option value="draft">Draft</option>
        </select>

        <select
          value={filterMetode}
          onChange={(e) => setFilterMetode(e.target.value)}
          style={{ 
            padding: "0.75rem 1rem",
            borderRadius: "0.5rem",
            border: "1px solid #d1d5db",
            fontSize: "0.9375rem"
          }}
        >
          <option value="all">Semua Metode</option>
          <option value="tunai">Tunai</option>
          <option value="qris">QRIS</option>
          <option value="transfer">Transfer</option>
        </select>

        <div style={{ display: "flex", gap: "0.75rem", alignItems: "center" }}>
          {lastUpdate && (
            <span style={{ fontSize: "0.8125rem", color: "#6b7280", whiteSpace: "nowrap" }}>
              Update: {lastUpdate.toLocaleTimeString("id-ID")}
            </span>
          )}
          <button 
            className="outline" 
            onClick={handleRefresh} 
            disabled={loading}
            style={{ 
              display: "flex", 
              alignItems: "center", 
              gap: "0.5rem",
              whiteSpace: "nowrap"
            }}
          >
            <RefreshCw size={16} className={loading ? "spinning" : ""} />
            Refresh
          </button>
        </div>
      </div>

      {/* Summary Cards */}
      <div className="metrics-grid" style={{ marginBottom: "2rem" }}>
        <article className="metric-card">
          <span>Total Transaksi</span>
          <strong>{filteredTransactions.length}</strong>
          <em>Dari {transactions.length} total</em>
        </article>
        <article className="metric-card">
          <span>Total Omset</span>
          <strong>
            <Currency value={filteredTransactions.reduce((sum, t) => sum + (t.status === "paid" ? t.total : 0), 0)} />
          </strong>
          <em>Transaksi lunas</em>
        </article>
        <article className="metric-card">
          <span>Rata-rata</span>
          <strong>
            <Currency value={Math.round(filteredTransactions.reduce((sum, t) => sum + t.total, 0) / (filteredTransactions.length || 1))} />
          </strong>
          <em>Per transaksi</em>
        </article>
        <article className="metric-card">
          <span>Hari Ini</span>
          <strong>
            {filteredTransactions.filter(t => {
              const today = new Date().toDateString();
              const transDate = new Date(t.created_at).toDateString();
              return today === transDate;
            }).length}
          </strong>
          <em>Transaksi baru</em>
        </article>
      </div>

      {/* Transactions Table */}
      <div className="table-wrap">
        <div style={{ padding: "1.75rem 2rem 1.25rem", borderBottom: "1px solid #e5e7eb" }}>
          <h3 style={{ margin: "0 0 0.5rem 0", fontSize: "1.375rem", fontWeight: "700" }}>
            Daftar Transaksi ({filteredTransactions.length})
          </h3>
          <p style={{ margin: 0, color: "#6b7280", fontSize: "0.9375rem", lineHeight: "1.5" }}>
            Riwayat lengkap semua transaksi
          </p>
        </div>
        
        <div style={{ overflowX: "auto" }}>
          <table>
            <thead>
              <tr>
                <th style={{ minWidth: "140px", padding: "1rem 1.5rem" }}>ID Transaksi</th>
                <th style={{ minWidth: "180px", padding: "1rem 1.5rem" }}>Tanggal & Waktu</th>
                <th style={{ minWidth: "140px", textAlign: "right", padding: "1rem 1.5rem" }}>Total</th>
                <th style={{ minWidth: "130px", textAlign: "center", padding: "1rem 1.5rem" }}>Metode</th>
                <th style={{ minWidth: "120px", textAlign: "center", padding: "1rem 1.5rem" }}>Status</th>
                <th style={{ minWidth: "100px", textAlign: "center", padding: "1rem 1.5rem" }}>Aksi</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan="6" style={{ textAlign: "center", padding: "3rem" }}>
                    <div style={{ color: "#6b7280" }}>Loading...</div>
                  </td>
                </tr>
              ) : filteredTransactions.length === 0 ? (
                <tr>
                  <td colSpan="6" style={{ textAlign: "center", padding: "4rem 2rem" }}>
                    <div style={{ display: "flex", flexDirection: "column", alignItems: "center", gap: "1.25rem" }}>
                      <Receipt size={56} style={{ opacity: 0.3 }} />
                      <div>
                        <p style={{ margin: 0, fontWeight: "600", fontSize: "1.25rem", color: "#374151" }}>
                          Tidak ada transaksi
                        </p>
                        <p style={{ margin: "0.75rem 0 0", fontSize: "0.9375rem", color: "#6b7280", lineHeight: "1.5" }}>
                          {searchQuery || filterStatus !== "all" || filterMetode !== "all" 
                            ? "Coba ubah filter pencarian"
                            : "Belum ada transaksi yang dilakukan"}
                        </p>
                      </div>
                    </div>
                  </td>
                </tr>
              ) : (
                filteredTransactions.map((transaction) => (
                  <tr key={transaction.id}>
                    <td style={{ padding: "1.25rem 1.5rem" }}>
                      <strong style={{ 
                        fontFamily: "monospace", 
                        fontSize: "0.9375rem",
                        color: "#374151"
                      }}>
                        #{transaction.id.toUpperCase()}
                      </strong>
                    </td>
                    <td style={{ padding: "1.25rem 1.5rem", color: "#6b7280", fontSize: "0.9375rem" }}>
                      {formatDate(transaction.created_at)}
                    </td>
                    <td style={{ textAlign: "right", padding: "1.25rem 1.5rem" }}>
                      <strong style={{ fontSize: "1rem" }}>
                        <Currency value={transaction.total} />
                      </strong>
                    </td>
                    <td style={{ textAlign: "center", padding: "1.25rem 1.5rem" }}>
                      {getMetodeBadge(transaction.metode_bayar)}
                    </td>
                    <td style={{ textAlign: "center", padding: "1.25rem 1.5rem" }}>
                      {getStatusBadge(transaction.status)}
                    </td>
                    <td style={{ textAlign: "center", padding: "1.25rem 1.5rem" }}>
                      <button
                        onClick={() => setSelectedTransaction(transaction)}
                        style={{
                          padding: "0.5rem 0.75rem",
                          background: "#f3f4f6",
                          color: "#374151",
                          border: "1px solid #d1d5db",
                          borderRadius: "0.5rem",
                          cursor: "pointer",
                          display: "inline-flex",
                          alignItems: "center",
                          gap: "0.375rem",
                          fontSize: "0.875rem",
                          fontWeight: "600",
                        }}
                        title="Lihat detail"
                      >
                        <Eye size={14} />
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Detail Modal */}
      {selectedTransaction && (
        <div 
          style={{
            position: "fixed",
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            background: "rgba(0, 0, 0, 0.5)",
            display: "flex",
            alignItems: "center",
            justifyContent: "center",
            zIndex: 1000,
            padding: "1rem"
          }}
          onClick={() => setSelectedTransaction(null)}
        >
          <div 
            style={{
              background: "white",
              borderRadius: "1rem",
              padding: "2rem",
              maxWidth: "500px",
              width: "100%",
              boxShadow: "0 20px 60px rgba(0, 0, 0, 0.3)"
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <h2 style={{ margin: "0 0 1.5rem 0", fontSize: "1.5rem" }}>Detail Transaksi</h2>
            
            <div style={{ display: "grid", gap: "1rem" }}>
              <div>
                <p style={{ margin: "0 0 0.25rem 0", fontSize: "0.875rem", color: "#6b7280" }}>ID Transaksi</p>
                <p style={{ margin: 0, fontFamily: "monospace", fontWeight: "600" }}>
                  #{selectedTransaction.id.toUpperCase()}
                </p>
              </div>
              
              <div>
                <p style={{ margin: "0 0 0.25rem 0", fontSize: "0.875rem", color: "#6b7280" }}>Tanggal & Waktu</p>
                <p style={{ margin: 0, fontWeight: "600" }}>{formatDate(selectedTransaction.created_at)}</p>
              </div>
              
              <div>
                <p style={{ margin: "0 0 0.25rem 0", fontSize: "0.875rem", color: "#6b7280" }}>Total</p>
                <p style={{ margin: 0, fontSize: "1.5rem", fontWeight: "700", color: "#087f5b" }}>
                  <Currency value={selectedTransaction.total} />
                </p>
              </div>
              
              <div>
                <p style={{ margin: "0 0 0.5rem 0", fontSize: "0.875rem", color: "#6b7280" }}>Metode Pembayaran</p>
                {getMetodeBadge(selectedTransaction.metode_bayar)}
              </div>
              
              <div>
                <p style={{ margin: "0 0 0.5rem 0", fontSize: "0.875rem", color: "#6b7280" }}>Status</p>
                {getStatusBadge(selectedTransaction.status)}
              </div>
            </div>
            
            <button
              onClick={() => setSelectedTransaction(null)}
              className="primary"
              style={{ width: "100%", marginTop: "2rem", padding: "1rem" }}
            >
              Tutup
            </button>
          </div>
        </div>
      )}
    </AppShell>
  );
}
