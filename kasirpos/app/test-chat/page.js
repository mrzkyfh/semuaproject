"use client";

import { useState } from "react";

export default function TestChatPage() {
  const [message, setMessage] = useState("");
  const [response, setResponse] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const API_URL = process.env.NEXT_PUBLIC_API_URL || 'https://omzetai-backend.mrzkyfh.workers.dev';

  const testChat = async () => {
    setLoading(true);
    setError(null);
    setResponse(null);

    try {
      console.log('API URL:', API_URL);
      console.log('Sending message:', message);

      const res = await fetch(`${API_URL}/api/ai-chat`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ message }),
      });

      console.log('Response status:', res.status);
      console.log('Response headers:', Object.fromEntries(res.headers.entries()));

      const text = await res.text();
      console.log('Response text:', text);

      const data = JSON.parse(text);
      console.log('Parsed data:', data);

      setResponse(data);
    } catch (err) {
      console.error('Error:', err);
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ padding: '2rem', maxWidth: '800px', margin: '0 auto' }}>
      <h1>🧪 Test AI Chat</h1>
      
      <div style={{ marginBottom: '1rem' }}>
        <strong>API URL:</strong> {API_URL}
      </div>

      <div style={{ marginBottom: '1rem' }}>
        <input
          type="text"
          value={message}
          onChange={(e) => setMessage(e.target.value)}
          placeholder="Ketik pertanyaan..."
          style={{ width: '100%', padding: '0.5rem', marginBottom: '0.5rem' }}
        />
        <button 
          onClick={testChat} 
          disabled={loading || !message}
          style={{ padding: '0.5rem 1rem' }}
        >
          {loading ? 'Loading...' : 'Test Chat'}
        </button>
      </div>

      {error && (
        <div style={{ padding: '1rem', background: '#fee', border: '1px solid #fcc', borderRadius: '0.5rem', marginBottom: '1rem' }}>
          <strong>Error:</strong> {error}
        </div>
      )}

      {response && (
        <div style={{ padding: '1rem', background: '#efe', border: '1px solid #cfc', borderRadius: '0.5rem' }}>
          <h3>Response:</h3>
          <pre style={{ whiteSpace: 'pre-wrap', fontSize: '0.875rem' }}>
            {JSON.stringify(response, null, 2)}
          </pre>
        </div>
      )}

      <div style={{ marginTop: '2rem', padding: '1rem', background: '#f5f5f5', borderRadius: '0.5rem' }}>
        <h3>Quick Tests:</h3>
        <button onClick={() => { setMessage('Bagaimana performa penjualan saya?'); }} style={{ margin: '0.25rem' }}>
          Test 1
        </button>
        <button onClick={() => { setMessage('Produk apa yang paling laris?'); }} style={{ margin: '0.25rem' }}>
          Test 2
        </button>
        <button onClick={() => { setMessage('Stok apa yang perlu saya perhatikan?'); }} style={{ margin: '0.25rem' }}>
          Test 3
        </button>
      </div>

      <div style={{ marginTop: '2rem', fontSize: '0.875rem', color: '#666' }}>
        <p>Buka Console (F12) untuk melihat detail logging.</p>
      </div>
    </div>
  );
}
