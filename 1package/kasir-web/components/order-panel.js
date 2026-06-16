"use client";

import { useMemo, useRef, useState, useEffect } from "react";
import toast from "react-hot-toast";
import { CreditCard, Minus, Plus, Receipt, UserPlus, Tag } from "lucide-react";
import { formatRupiah } from "@/lib/demo-data";
import { isSupabaseConfigured } from "@/lib/supabase";
import { useCartStore } from "@/stores/cart-store";
import { Currency } from "@/components/currency";
import { apiFetch } from "@/lib/api";

export function OrderPanel() {
  const dialogRef = useRef(null);
  const [method, setMethod] = useState("tunai");
  const [received, setReceived] = useState("");
  const [loading, setLoading] = useState(false);
  const [orderId, setOrderId] = useState("");
  const [mounted, setMounted] = useState(false);
  const [taxRate, setTaxRate] = useState(8); // Default 8%
  const { items, increment, decrement, clear, subtotal } = useCartStore();
  const subtotalValue = subtotal();
  const tax = Math.round(subtotalValue * (taxRate / 100));
  const total = subtotalValue + tax;
  const change = Math.max(0, Number(received.replace(/\./g, "") || 0) - total);

  // Generate order ID on client side only
  useEffect(() => {
    setMounted(true);
    setOrderId(`TRX-${Date.now().toString().slice(-6)}`);
    
    // Load tax rate from localStorage
    const savedTax = localStorage.getItem("taxRate");
    if (savedTax) {
      setTaxRate(Number(savedTax));
    }
  }, []);

  const receiptItems = useMemo(
    () =>
      items.map((item) => ({
        id: item.id,
        qty: item.qty,
        harga: item.harga,
      })),
    [items]
  );

  // Format number dengan titik ribuan
  const formatNumber = (value) => {
    if (!value) return "";
    return value.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ".");
  };

  // Handle input uang diterima dengan format
  const handleReceivedChange = (event) => {
    const value = event.target.value.replace(/\./g, ""); // Hapus titik
    if (value === "" || /^\d+$/.test(value)) {
      setReceived(value);
    }
  };

  const handlePay = () => {
    if (!items.length) {
      toast.error("Keranjang masih kosong.");
      return;
    }
    setReceived(total.toString());
    dialogRef.current?.showModal();
  };

  const handleClear = () => {
    if (items.length && confirm("Apakah Anda yakin ingin mengosongkan keranjang?")) {
      clear();
    }
  };

  const completeTransaction = async (event) => {
    event.preventDefault();

    const receivedAmount = Number(received.replace(/\./g, "") || 0);

    if (method === "tunai" && receivedAmount < total) {
      toast.error("Uang yang diterima kurang dari total.");
      return;
    }

    setLoading(true);

    try {
      if (isSupabaseConfigured) {
        // Checkout via API
        const { data, error } = await apiFetch("/api/checkout", {
          method: "POST",
          body: JSON.stringify({
            items: receiptItems,
            total: total,
            metode_bayar: method,
          }),
        });

        if (error) {
          throw new Error(error);
        }

        toast.success("Transaksi berhasil disimpan!");
      } else {
        // Mode demo
        toast.success("Transaksi berhasil (mode demo)");
      }

      clear();
      dialogRef.current?.close();
      setReceived("");
      setMethod("tunai");
      // Generate new order ID for next transaction
      setOrderId(`TRX-${Date.now().toString().slice(-6)}`);
    } catch (error) {
      toast.error(error.message);
    } finally {
      setLoading(false);
    }
  };

  // Generate quick amount suggestions
  const getQuickAmounts = () => {
    const amounts = [];
    
    // Exact amount
    amounts.push(total);
    
    // Round up to nearest 1000, 5000, 10000, 50000, 100000
    const roundings = [1000, 5000, 10000, 50000, 100000];
    
    for (const rounding of roundings) {
      const rounded = Math.ceil(total / rounding) * rounding;
      if (rounded > total && !amounts.includes(rounded)) {
        amounts.push(rounded);
      }
      if (amounts.length >= 6) break;
    }
    
    return amounts.slice(0, 6);
  };

  const quickAmounts = getQuickAmounts();

  return (
    <aside className="order-panel">
      <div className="order-head">
        <div>
          <h2>Current Order</h2>
          <span className="muted">Terminal #01</span>
        </div>
        <div style={{ display: "flex", alignItems: "center", gap: "0.75rem" }}>
          <span className="order-id">#{orderId || "..."}</span>
          <button 
            onClick={handleClear} 
            type="button" 
            className="text-button" 
            style={{ fontSize: "0.75rem", color: "#ef4444" }}
            disabled={!items.length}
          >
            Clear
          </button>
        </div>
      </div>
      <div className="order-actions">
        <button type="button">
          <UserPlus size={16} /> Add Customer
        </button>
        <button type="button">
          <Tag size={16} /> Apply Promo
        </button>
      </div>
      <div className="order-labels">
        <span>Item</span>
        <span>Price</span>
      </div>
      <div className="cart-list">
        {items.length ? (
          items.map((item) => (
            <article className="cart-item" key={item.id}>
              <div>
                <h3>{item.nama}</h3>
                <div className="qty-row">
                  <button onClick={() => decrement(item.id)} type="button" aria-label={`Kurangi ${item.nama}`}>
                    <Minus size={15} />
                  </button>
                  <strong>{item.qty}</strong>
                  <button 
                    onClick={() => increment(item.id)} 
                    type="button" 
                    aria-label={`Tambah ${item.nama}`}
                    disabled={item.qty >= (item.stok || 999)}
                    title={item.qty >= (item.stok || 999) ? "Maksimum stok tercapai" : "Tambah qty"}
                  >
                    <Plus size={15} />
                  </button>
                </div>
              </div>
              <strong><Currency value={item.harga * item.qty} /></strong>
            </article>
          ))
        ) : (
          <article className="cart-item">
            <span className="muted">Keranjang masih kosong.</span>
          </article>
        )}
      </div>
      <div className="totals">
        <div>
          <span>Subtotal</span>
          <strong><Currency value={subtotalValue} /></strong>
        </div>
        <div>
          <span>Tax ({taxRate}%)</span>
          <strong><Currency value={tax} /></strong>
        </div>
        <div className="grand-total">
          <span>Total</span>
          <strong><Currency value={total} /></strong>
        </div>
      </div>
      <div className="payment-row">
        <button 
          className={`payment ${method === "tunai" ? "active" : ""}`}
          onClick={() => setMethod("tunai")}
          type="button"
        >
          <Receipt size={18} /> Cash
        </button>
        <button 
          className={`payment ${method === "qris" ? "active" : ""}`}
          onClick={() => setMethod("qris")}
          type="button"
        >
          <CreditCard size={18} /> QRIS
        </button>
      </div>
      <button className="primary pay" onClick={handlePay} type="button" disabled={!items.length}>
        Pay Now
      </button>

      <dialog ref={dialogRef}>
        <form className="checkout-card" onSubmit={completeTransaction}>
          <div className="section-header">
            <div>
              <h2>Checkout</h2>
              <p>Total: <strong>{mounted ? <Currency value={total} /> : "Rp ..."}</strong></p>
            </div>
            <button 
              className="icon-button" 
              onClick={() => dialogRef.current?.close()} 
              type="button"
              disabled={loading}
            >
              ×
            </button>
          </div>
          <label className="form-grid">
            Metode bayar
            <select value={method} onChange={(event) => setMethod(event.target.value)} disabled={loading}>
              <option value="tunai">Tunai</option>
              <option value="qris">QRIS</option>
              <option value="transfer">Transfer</option>
            </select>
          </label>
          {method === "tunai" && (
            <>
              <label className="form-grid">
                Uang diterima
                <input
                  onChange={handleReceivedChange}
                  type="text"
                  value={formatNumber(received)}
                  required
                  disabled={loading}
                  placeholder="100.000"
                />
                {received && (
                  <div style={{ fontSize: "0.75rem", color: "#6b7280", marginTop: "0.375rem" }}>
                    Rp {formatNumber(received)}
                  </div>
                )}
              </label>
              
              {/* Quick Amount Buttons */}
              <div style={{ marginTop: "0.5rem" }}>
                <p style={{ 
                  margin: "0 0 0.625rem 0", 
                  fontSize: "0.8125rem", 
                  fontWeight: "600",
                  color: "#6b7280"
                }}>
                  Nominal Cepat:
                </p>
                <div style={{ 
                  display: "grid", 
                  gridTemplateColumns: "repeat(3, 1fr)", 
                  gap: "0.5rem" 
                }}>
                  {quickAmounts.map((amount, index) => (
                    <button
                      key={index}
                      type="button"
                      onClick={() => setReceived(amount.toString())}
                      disabled={loading}
                      style={{
                        padding: "0.625rem 0.75rem",
                        border: received === amount.toString() ? "2px solid #087f5b" : "1px solid #d1d5db",
                        borderRadius: "0.5rem",
                        background: received === amount.toString() ? "#d9f4ea" : "#fff",
                        color: received === amount.toString() ? "#087f5b" : "#374151",
                        fontSize: "0.8125rem",
                        fontWeight: "600",
                        cursor: "pointer",
                        transition: "all 0.2s",
                      }}
                    >
                      {index === 0 ? "Pas" : formatNumber(amount)}
                    </button>
                  ))}
                </div>
              </div>
            </>
          )}
          {method === "tunai" && received && mounted && (
            <div className="panel-card">
              <p>Kembalian: <strong style={{ color: change >= 0 ? "#087f5b" : "#dc2626" }}><Currency value={change} /></strong></p>
            </div>
          )}
          {!isSupabaseConfigured && (
            <div className="notice">
              Mode demo: Konfigurasi Supabase untuk menyimpan transaksi
            </div>
          )}
          <button className="primary" type="submit" disabled={loading}>
            {loading ? "Memproses..." : "Selesaikan Transaksi"}
          </button>
        </form>
      </dialog>
    </aside>
  );
}
