"use client";

import { useEffect, useState } from "react";
import toast from "react-hot-toast";
import { Send, Sparkles, TrendingUp, Package, Lightbulb, RefreshCw, Trash2 } from "lucide-react";
import { AppShell } from "@/components/app-shell";
import { apiFetch } from "@/lib/api";
import { MessageFormatter } from "@/components/message-formatter";

const starterMessages = [
  { role: "assistant", content: "Halo! Saya OmzetAi, asisten bisnis cerdas dan teman diskusi kamu. Saya siap membantu menganalisis data toko kamu atau sekadar berdiskusi tentang strategi bisnis dan topik lainnya. Apa yang ingin kamu bahas hari ini? 🚀" },
];

export default function AiAssistantPage() {
  const [messages, setMessages] = useState(starterMessages);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);
  const [insights, setInsights] = useState(null);
  const [loadingInsights, setLoadingInsights] = useState(false);

  useEffect(() => {
    const saved = localStorage.getItem("kasirpos-ai-chat");
    if (saved) setMessages(JSON.parse(saved));
  }, []);

  useEffect(() => {
    localStorage.setItem("kasirpos-ai-chat", JSON.stringify(messages.slice(-20)));
    
    // Auto scroll to bottom when new message
    const chatWindow = document.querySelector('.chat-window');
    if (chatWindow) {
      setTimeout(() => {
        chatWindow.scrollTop = chatWindow.scrollHeight;
      }, 100);
    }
  }, [messages]);

  // Load AI insights on mount
  useEffect(() => {
    loadInsights();
  }, []);

  const loadInsights = async () => {
    setLoadingInsights(true);
    try {
      const { data, error } = await apiFetch("/api/ai-insights");
      if (error) throw new Error(error);
      setInsights(data);
    } catch (error) {
      console.error("Failed to load insights:", error);
      toast.error("Gagal memuat rekomendasi AI");
    } finally {
      setLoadingInsights(false);
    }
  };

  const clearChat = () => {
    if (confirm("Hapus semua riwayat percakapan?")) {
      setMessages(starterMessages);
      localStorage.removeItem("kasirpos-ai-chat");
      toast.success("Riwayat percakapan dihapus");
    }
  };

  const ask = async (prompt) => {
    const question = prompt.trim();
    if (!question) return;

    setInput("");
    setLoading(true);
    setMessages((items) => [...items, { role: "user", content: question }]);

    try {
      console.log("Sending message to AI:", question);
      const response = await apiFetch("/api/ai-chat", {
        method: "POST",
        body: JSON.stringify({ message: question }),
      });
      
      console.log("AI response:", response);
      
      if (response.error) {
        console.error("API error:", response.error);
        throw new Error(response.error);
      }
      
      const data = response.data;
      console.log("AI full response data:", data);
      
      if (data && data.answer) {
        console.log("Adding AI answer to chat:", data.answer);
        setMessages((items) => [...items, { role: "assistant", content: data.answer }]);
      } else {
        console.error("Invalid response format - missing answer:", data);
        throw new Error("Format respon AI tidak valid");
      }
    } catch (error) {
      console.error("Chat error:", error);
      toast.error("Gagal mendapatkan jawaban AI");
      setMessages((items) => [
        ...items,
        {
          role: "assistant",
          content: "Maaf, saya sedang mengalami kendala. Silakan coba lagi atau refresh halaman untuk melihat rekomendasi bisnis.",
        },
      ]);
    } finally {
      setLoading(false);
    }
  };

  const submit = (event) => {
    event.preventDefault();
    ask(input);
  };

  const formatRupiah = (value) => {
    return new Intl.NumberFormat('id-ID', {
      style: 'currency',
      currency: 'IDR',
      maximumFractionDigits: 0,
    }).format(value);
  };

  return (
    <AppShell>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 400px', gap: '1rem', height: '100%' }}>
        {/* Chat Section */}
        <section className="panel-card" style={{ display: 'flex', flexDirection: 'column', height: '100%', overflow: 'hidden' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '1rem', borderBottom: '1px solid var(--line)' }}>
            <h2 style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', margin: 0 }}>
              <Sparkles size={20} />
              OmzetAi Assistant
            </h2>
            <button 
              onClick={clearChat}
              style={{ 
                padding: '0.5rem', 
                background: 'transparent', 
                border: '1px solid var(--border)', 
                borderRadius: '0.5rem',
                cursor: 'pointer',
                display: 'flex',
                alignItems: 'center',
                gap: '0.25rem'
              }}
              title="Hapus percakapan"
            >
              <Trash2 size={16} />
            </button>
          </div>
          <div className="chat-window" style={{ flex: 1, overflowY: 'auto', padding: '1rem' }}>
            {messages.map((message, index) => (
              <div className={`message ${message.role === "user" ? "user" : "ai"}`} key={`${message.role}-${index}`}>
                {message.role === "user" ? (
                  message.content
                ) : (
                  <MessageFormatter content={message.content} />
                )}
              </div>
            ))}
            {loading ? (
              <div className="message ai">
                <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                  <Sparkles size={16} className="spinning" />
                  <span>Sedang menganalisis data...</span>
                </div>
              </div>
            ) : null}
          </div>
          
          {/* Fixed bottom section */}
          <div style={{ 
            borderTop: '1px solid var(--line)', 
            padding: '1rem',
            background: '#fff',
            flexShrink: 0
          }}>
            <div className="quick-prompts" style={{ marginBottom: '0.75rem' }}>
              <button onClick={() => ask("Bagaimana performa penjualan saya?")} type="button">
                📊 Performa Penjualan
              </button>
              <button onClick={() => ask("Produk apa yang harus saya promosikan?")} type="button">
                🔥 Produk untuk Promo
              </button>
              <button onClick={() => ask("Bagaimana cara meningkatkan omset?")} type="button">
                💰 Tingkatkan Omset
              </button>
              <button onClick={() => ask("Stok apa yang perlu saya perhatikan?")} type="button">
                📦 Cek Stok
              </button>
            </div>
            <form className="chat-form" onSubmit={submit}>
              <input
                onChange={(event) => setInput(event.target.value)}
                placeholder="Tanya data bisnis atau diskon topik apa saja..."
                value={input}
                disabled={loading}
              />
              <button className="primary" type="submit" disabled={loading}>
                <Send size={16} /> Kirim
              </button>
            </form>
          </div>
        </section>

        {/* Insights Panel */}
        <section className="panel-card" style={{ display: 'flex', flexDirection: 'column', height: '100%', overflow: 'hidden' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '1rem' }}>
            <h2 style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', margin: 0 }}>
              <Sparkles size={20} />
              Rekomendasi AI
            </h2>
            <button 
              onClick={loadInsights} 
              disabled={loadingInsights}
              style={{ 
                padding: '0.5rem', 
                background: 'transparent', 
                border: '1px solid var(--border)', 
                borderRadius: '0.5rem',
                cursor: 'pointer',
                display: 'flex',
                alignItems: 'center',
                gap: '0.25rem'
              }}
              title="Refresh rekomendasi"
            >
              <RefreshCw size={16} className={loadingInsights ? 'spinning' : ''} />
            </button>
          </div>

          {loadingInsights ? (
            <div style={{ textAlign: 'center', padding: '2rem', color: 'var(--text-secondary)' }}>
              <Sparkles size={32} style={{ animation: 'pulse 2s infinite' }} />
              <p>Menganalisis data bisnis...</p>
            </div>
          ) : insights ? (
            <div style={{ flex: 1, overflowY: 'auto' }}>
              {/* Business Metrics */}
              <div style={{ marginBottom: '1.5rem', padding: '1rem', background: 'var(--bg-secondary)', borderRadius: '0.5rem' }}>
                <h3 style={{ fontSize: '0.875rem', color: 'var(--text-secondary)', marginBottom: '0.75rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                  <TrendingUp size={16} />
                  Performa Bisnis
                </h3>
                <div style={{ display: 'grid', gap: '0.5rem', fontSize: '0.875rem' }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                    <span>Omset Hari Ini:</span>
                    <strong>{formatRupiah(insights.data.omset.today)}</strong>
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                    <span>Omset 7 Hari:</span>
                    <strong>{formatRupiah(insights.data.omset.last7days)}</strong>
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                    <span>Omset 30 Hari:</span>
                    <strong>{formatRupiah(insights.data.omset.last30days)}</strong>
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', paddingTop: '0.5rem', borderTop: '1px solid var(--border)' }}>
                    <span>Trend:</span>
                    <strong style={{ color: insights.data.trend.direction === 'naik' ? 'var(--success)' : insights.data.trend.direction === 'turun' ? 'var(--danger)' : 'var(--text)' }}>
                      {insights.data.trend.direction === 'naik' ? '📈' : insights.data.trend.direction === 'turun' ? '📉' : '➡️'} {insights.data.trend.direction.toUpperCase()} {Math.abs(insights.data.trend.percentage)}%
                    </strong>
                  </div>
                </div>
              </div>

              {/* Top Products */}
              {insights.data.products.topSellers.length > 0 && (
                <div style={{ marginBottom: '1.5rem', padding: '1rem', background: 'var(--bg-secondary)', borderRadius: '0.5rem' }}>
                  <h3 style={{ fontSize: '0.875rem', color: 'var(--text-secondary)', marginBottom: '0.75rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                    🔥 Produk Terlaris
                  </h3>
                  <div style={{ display: 'grid', gap: '0.5rem', fontSize: '0.875rem' }}>
                    {insights.data.products.topSellers.slice(0, 5).map((product, index) => (
                      <div key={product.id} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                        <span>
                          <strong>{index + 1}.</strong> {product.nama}
                        </span>
                        <span style={{ color: 'var(--text-secondary)' }}>
                          {product.qty}x
                        </span>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              {/* Alerts */}
              {(insights.data.products.lowStock.length > 0 || insights.data.products.slowMoving.length > 0) && (
                <div style={{ marginBottom: '1.5rem', padding: '1rem', background: 'var(--warning-bg)', border: '1px solid var(--warning)', borderRadius: '0.5rem' }}>
                  <h3 style={{ fontSize: '0.875rem', color: 'var(--warning)', marginBottom: '0.75rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                    <Package size={16} />
                    Perhatian Stok
                  </h3>
                  {insights.data.products.lowStock.length > 0 && (
                    <div style={{ marginBottom: '0.75rem' }}>
                      <p style={{ fontSize: '0.75rem', fontWeight: 'bold', marginBottom: '0.25rem' }}>⚠️ Stok Rendah:</p>
                      <ul style={{ fontSize: '0.75rem', margin: 0, paddingLeft: '1.25rem' }}>
                        {insights.data.products.lowStock.slice(0, 3).map(product => (
                          <li key={product.id}>{product.nama} ({product.stok} unit)</li>
                        ))}
                      </ul>
                    </div>
                  )}
                  {insights.data.products.slowMoving.length > 0 && (
                    <div>
                      <p style={{ fontSize: '0.75rem', fontWeight: 'bold', marginBottom: '0.25rem' }}>🐌 Slow Moving:</p>
                      <ul style={{ fontSize: '0.75rem', margin: 0, paddingLeft: '1.25rem' }}>
                        {insights.data.products.slowMoving.slice(0, 3).map(product => (
                          <li key={product.id}>{product.nama}</li>
                        ))}
                      </ul>
                    </div>
                  )}
                </div>
              )}

              {/* AI Recommendations */}
              <div style={{ padding: '1rem', background: 'var(--bg-secondary)', borderRadius: '0.5rem' }}>
                <h3 style={{ fontSize: '0.875rem', color: 'var(--text-secondary)', marginBottom: '0.75rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                  <Lightbulb size={16} />
                  Rekomendasi
                </h3>
                <div style={{ fontSize: '0.875rem', whiteSpace: 'pre-wrap', lineHeight: '1.6' }}>
                  {insights.recommendations}
                </div>
              </div>
            </div>
          ) : (
            <div style={{ textAlign: 'center', padding: '2rem', color: 'var(--text-secondary)' }}>
              <p>Gagal memuat rekomendasi</p>
              <button onClick={loadInsights} style={{ marginTop: '1rem' }}>
                Coba Lagi
              </button>
            </div>
          )}
        </section>
      </div>

      <style jsx>{`
        .spinning {
          animation: spin 1s linear infinite;
        }

        @keyframes spin {
          from {
            transform: rotate(0deg);
          }
          to {
            transform: rotate(360deg);
          }
        }

        @keyframes pulse {
          0%, 100% {
            opacity: 1;
          }
          50% {
            opacity: 0.5;
          }
        }
        
        /* Smooth scroll for chat window */
        .chat-window {
          scroll-behavior: smooth;
        }
      `}</style>
    </AppShell>
  );
}
