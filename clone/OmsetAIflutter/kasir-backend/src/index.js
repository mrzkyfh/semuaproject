import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { createClient } from '@supabase/supabase-js';
import { handleScheduledReport } from './telegram-report.js';
import { handleAIInsights, handleAIChat } from './ai-insights.js';

const app = new Hono();

// CORS middleware - Allow all localhost for development
// CORS middleware - Permissive for development
app.use('/*', cors({
  origin: (origin) => origin, // Mirror origin for credentials
  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
  allowHeaders: ['Content-Type', 'Authorization'],
  credentials: true,
}));

// Initialize Supabase client
// Initialize Supabase client with auth context
const getSupabase = (c) => {
  const env = c.env;
  const authHeader = c.req.header('Authorization');
  
  if (!env.SUPABASE_URL || !env.SUPABASE_ANON_KEY) {
    return null;
  }

  const options = authHeader ? {
    global: { headers: { Authorization: authHeader } }
  } : {};

  return createClient(env.SUPABASE_URL, env.SUPABASE_ANON_KEY, options);
};

// Health check
app.get('/', (c) => {
  return c.json({
    status: 'ok',
    message: 'OmzetAi Backend API',
    version: '1.0.0',
    endpoints: [
      'GET /api/products',
      'POST /api/products',
      'PUT /api/products',
      'DELETE /api/products',
      'GET /api/dashboard',
      'GET /api/reports',
      'GET /api/transactions',
      'POST /api/checkout',
      'PATCH /api/transactions/:id/void',
      'GET /api/expenses',
      'POST /api/expenses',
      'PUT /api/expenses/:id',
      'DELETE /api/expenses/:id',
      'GET /api/ai-insights',
      'POST /api/ai-chat',
    ]
  });
});

// AI Insights - Generate business recommendations
app.get('/api/ai-insights', async (c) => {
  try {
    const supabase = getSupabase(c);
    const result = await handleAIInsights(c.env, supabase);
    return c.json(result);
  } catch (error) {
    return c.json({ 
      success: false, 
      error: error.message 
    }, 500);
  }
});

// AI Chat - Answer specific questions
app.post('/api/ai-chat', async (c) => {
  try {
    const body = await c.req.json();
    const { message } = body;

    if (!message) {
      return c.json({ error: 'Message is required' }, 400);
    }

    const supabase = getSupabase(c);
    const result = await handleAIChat(c.env, message, supabase);
    return c.json(result);
  } catch (error) {
    return c.json({ 
      success: false, 
      error: error.message 
    }, 500);
  }
});

// Test endpoint untuk trigger laporan manual
app.get('/test-telegram', async (c) => {
  try {
    const result = await handleScheduledReport(c.env);
    return c.json({ 
      success: true, 
      message: 'Laporan berhasil dikirim ke Telegram',
      result 
    });
  } catch (error) {
    return c.json({ 
      success: false, 
      error: error.message 
    }, 500);
  }
});

// Products API
app.get('/api/products', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    const { data, error } = await supabase
      .from('products')
      .select('*')
      .order('created_at', { ascending: false });

    if (error) throw error;

    return c.json({ products: data || [] });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

app.post('/api/products', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    const body = await c.req.json();
    const { nama, harga, stok, stok_minimum, kategori, barcode } = body;

    const { data, error } = await supabase
      .from('products')
      .insert([{ nama, harga, stok, stok_minimum, kategori, barcode }])
      .select()
      .single();

    if (error) throw error;

    return c.json({ product: data });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

app.put('/api/products', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    const body = await c.req.json();
    const { id, nama, harga, stok, stok_minimum, kategori, barcode } = body;

    const { data, error } = await supabase
      .from('products')
      .update({ nama, harga, stok, stok_minimum, kategori, barcode })
      .eq('id', id)
      .select()
      .single();

    if (error) throw error;

    return c.json({ product: data });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

app.delete('/api/products', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    const url = new URL(c.req.url);
    const id = url.searchParams.get('id');

    const { error } = await supabase
      .from('products')
      .delete()
      .eq('id', id);

    if (error) throw error;

    return c.json({ success: true });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// Dashboard API
app.get('/api/dashboard', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    console.log('Dashboard request received');
    // Get business summary - handle gracefully if missing
    const { data: summary, error: summaryError } = await supabase
      .from('business_summary')
      .select('*')
      .maybeSingle();

    if (summaryError && summaryError.code !== 'PGRST116') {
      console.error('Summary error:', summaryError);
    }

    // Default values if summary is missing
    const stats = {
      omset_hari_ini: summary?.omset_hari_ini || 0,
      transaksi_hari_ini: summary?.transaksi_hari_ini || 0,
      rata_rata_transaksi: summary?.rata_rata_transaksi || 0,
      metode_bayar_terbanyak: summary?.metode_bayar_terbanyak || 'tunai',
      stok_rendah: summary?.stok_rendah || [],
      produk_terlaris: summary?.produk_terlaris || [],
    };

    // Get today's transactions
    const today = new Date().toISOString().split('T')[0];
    const { data: transactions, error: transError } = await supabase
      .from('transactions')
      .select('*, payment_method:metode_bayar')
      .gte('created_at', `${today}T00:00:00`)
      .lte('created_at', `${today}T23:59:59`)
      .eq('status', 'paid');

    if (transError) throw transError;

    // Get sales chart (last 7 days)
    const { data: salesData, error: salesError } = await supabase
      .from('transactions')
      .select('created_at, total')
      .gte('created_at', new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString())
      .eq('status', 'paid')
      .order('created_at', { ascending: true });

    if (salesError) throw salesError;

    // Group sales by date
    const salesByDate = {};
    salesData.forEach((sale) => {
      const date = new Date(sale.created_at).toLocaleDateString('id-ID', { weekday: 'short' });
      if (!salesByDate[date]) {
        salesByDate[date] = 0;
      }
      salesByDate[date] += Number(sale.total);
    });

    const salesChart = Object.entries(salesByDate).map(([tanggal, omset]) => ({
      tanggal,
      omset,
    }));

    return c.json({
      ...stats,
      transactions: transactions || [],
      salesChart: salesChart || [],
    });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// Reports API
app.get('/api/reports', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    const url = new URL(c.req.url);
    const range = url.searchParams.get('range') || 'today';

    let startDate, endDate;
    const now = new Date();

    switch (range) {
      case 'today':
        startDate = new Date(now.setHours(0, 0, 0, 0));
        endDate = new Date(now.setHours(23, 59, 59, 999));
        break;
      case 'week':
        startDate = new Date(now.setDate(now.getDate() - 7));
        endDate = new Date();
        break;
      case 'month':
        startDate = new Date(now.setDate(now.getDate() - 30));
        endDate = new Date();
        break;
      default:
        startDate = new Date(now.setHours(0, 0, 0, 0));
        endDate = new Date(now.setHours(23, 59, 59, 999));
    }

    // Get transactions in range
    const { data: transactions, error: transError } = await supabase
      .from('transactions')
      .select('*, payment_method:metode_bayar')
      .gte('created_at', startDate.toISOString())
      .lte('created_at', endDate.toISOString())
      .eq('status', 'paid');

    if (transError) throw transError;

    const totalOmset = transactions.reduce((sum, t) => sum + Number(t.total), 0);
    const rataRata = transactions.length > 0 ? totalOmset / transactions.length : 0;

    // Get payment method counts
    const metodeCounts = {};
    transactions.forEach((t) => {
      metodeCounts[t.metode_bayar] = (metodeCounts[t.metode_bayar] || 0) + 1;
    });
    const metodeTerbanyak = Object.entries(metodeCounts).sort((a, b) => b[1] - a[1])[0]?.[0] || 'tunai';

    // Get best sellers
    const { data: transactionIds } = await supabase
      .from('transactions')
      .select('id')
      .gte('created_at', startDate.toISOString())
      .lte('created_at', endDate.toISOString())
      .eq('status', 'paid');

    const ids = transactionIds.map(t => t.id);

    let produkTerlaris = [];
    if (ids.length > 0) {
      const { data: bestSellers } = await supabase
        .from('transaction_items')
        .select(`qty, subtotal, product_id, products (nama)`)
        .in('transaction_id', ids);

      const productStats = {};
      bestSellers.forEach((item) => {
        const productName = item.products?.nama || 'Unknown';
        if (!productStats[productName]) {
          productStats[productName] = { nama: productName, qty: 0, total: 0 };
        }
        productStats[productName].qty += item.qty;
        productStats[productName].total += Number(item.subtotal);
      });

      produkTerlaris = Object.values(productStats)
        .sort((a, b) => b.qty - a.qty)
        .slice(0, 10);
    }

    // Sales chart
    const salesByDate = {};
    transactions.forEach((t) => {
      const date = new Date(t.created_at).toLocaleDateString('id-ID', { weekday: 'short' });
      if (!salesByDate[date]) {
        salesByDate[date] = 0;
      }
      salesByDate[date] += Number(t.total);
    });

    const salesChart = Object.entries(salesByDate).map(([tanggal, omset]) => ({
      tanggal,
      omset,
    }));

    return c.json({
      total_omset: totalOmset,
      total_transaksi: transactions.length,
      rata_rata: rataRata,
      metode_terbanyak: metodeTerbanyak,
      produk_terlaris: produkTerlaris,
      sales_chart: salesChart,
      range,
    });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// Transactions API
app.get('/api/transactions', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    const { data, error } = await supabase
      .from('transactions')
      .select('*, payment_method:metode_bayar')
      .order('created_at', { ascending: false })
      .limit(100);

    if (error) throw error;

    return c.json({ transactions: data || [] });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// Checkout API
app.post('/api/checkout', async (c) => {
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    const body = await c.req.json();
    const { items, total, metode_bayar, payment_method, user_id, userId } = body;

    const finalMetode = metode_bayar || payment_method || 'tunai';
    const finalUserId = user_id || userId;

    // Insert transaction
    const { data: transaction, error: transError } = await supabase
      .from('transactions')
      .insert([{
        total,
        metode_bayar: finalMetode,
        // user_id: finalUserId, // Temporarily disabled to check schema
        status: 'paid',
      }])
      .select('*, payment_method:metode_bayar')
      .single();

    if (transError) throw transError;

    // Insert transaction items and update stock
    for (const item of items) {
      const productId = item.id || item.product_id;
      const qty = item.qty || item.quantity;
      const harga = item.harga || item.price;

      // Insert item
      await supabase
        .from('transaction_items')
        .insert([{
          transaction_id: transaction.id,
          product_id: productId,
          qty: qty,
          harga_satuan: harga,
          subtotal: harga * qty,
        }]);

      // Update stock
      await supabase.rpc('decrement_stock', {
        product_id: productId,
        qty: qty,
      });
    }

    return c.json({ transaction });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// Void Transaction API
app.patch('/api/transactions/:id/void', async (c) => {
  const id = c.req.param('id');
  console.log(`Void request for transaction: ${id}`);
  const supabase = getSupabase(c);
  
  if (!supabase) {
    return c.json({ error: 'Supabase not configured' }, 503);
  }

  try {
    // 1. Get transaction items to restore stock
    const { data: items, error: itemsError } = await supabase
      .from('transaction_items')
      .select('product_id, qty')
      .eq('transaction_id', id);

    if (itemsError) throw itemsError;

    // 2. Update transaction status to void
    const { error: transError } = await supabase
      .from('transactions')
      .update({ status: 'void' })
      .eq('id', id);

    if (transError) throw transError;

    // 3. Restore stock for each item
    if (items && items.length > 0) {
      for (const item of items) {
        // Use decrement_stock with negative qty to increase stock
        // This is safer as we know decrement_stock exists from checkout logic
        try {
          await supabase.rpc('decrement_stock', {
            product_id: item.product_id,
            qty: -item.qty,
          });
        } catch (rpcError) {
          console.error('RPC Error restoring stock:', rpcError);
        }
      }
    }

    return c.json({ success: true, message: 'Transaction voided and stock restored' });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// ── Expenses API ──────────────────────────────────────────────────────────────

app.get('/api/expenses', async (c) => {
  const supabase = getSupabase(c);
  if (!supabase) return c.json({ error: 'Supabase not configured' }, 503);

  try {
    const { data, error } = await supabase
      .from('expenses')
      .select('*')
      .order('tanggal', { ascending: false });

    if (error) throw error;
    return c.json({ expenses: data || [] });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

app.post('/api/expenses', async (c) => {
  const supabase = getSupabase(c);
  if (!supabase) return c.json({ error: 'Supabase not configured' }, 503);

  try {
    const body = await c.req.json();
    const { kategori, deskripsi, jumlah, tanggal, catatan, user_id } = body;

    if (!kategori || !deskripsi || !jumlah || !tanggal) {
      return c.json({ error: 'kategori, deskripsi, jumlah, tanggal wajib diisi' }, 400);
    }

    const { data, error } = await supabase
      .from('expenses')
      .insert([{ kategori, deskripsi, jumlah, tanggal, catatan, user_id }])
      .select()
      .single();

    if (error) throw error;
    return c.json({ expense: data }, 201);
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

app.put('/api/expenses/:id', async (c) => {
  const id = c.req.param('id');
  const supabase = getSupabase(c);
  if (!supabase) return c.json({ error: 'Supabase not configured' }, 503);

  try {
    const body = await c.req.json();
    const { kategori, deskripsi, jumlah, tanggal, catatan } = body;

    const { data, error } = await supabase
      .from('expenses')
      .update({ kategori, deskripsi, jumlah, tanggal, catatan })
      .eq('id', id)
      .select()
      .single();

    if (error) throw error;
    return c.json({ expense: data });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

app.delete('/api/expenses/:id', async (c) => {
  const id = c.req.param('id');
  const supabase = getSupabase(c);
  if (!supabase) return c.json({ error: 'Supabase not configured' }, 503);

  try {
    const { error } = await supabase
      .from('expenses')
      .delete()
      .eq('id', id);

    if (error) throw error;
    return c.json({ success: true });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// ── Scheduled event handler (cron trigger) ────────────────────────────────────
export default {
  fetch: app.fetch,
  scheduled: async (event, env, ctx) => {
    // Handle scheduled cron trigger
    ctx.waitUntil(handleScheduledReport(env));
  },
};
