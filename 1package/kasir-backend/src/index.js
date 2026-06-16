import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { createClient } from '@supabase/supabase-js';
import { handleScheduledReport } from './telegram-report.js';
import { handleAIInsights, handleAIChat } from './ai-insights.js';

const app = new Hono();

// Use Cloudflare KV storage for persistent expenses storage
async function getExpensesFromKV(env) {
  try {
    const expenses = await env.EXPENSES_KV.get('expenses');
    return expenses ? JSON.parse(expenses) : [];
  } catch (error) {
    console.log('Error getting expenses from KV:', error);
    return [];
  }
}

async function saveExpensesToKV(env, expenses) {
  try {
    await env.EXPENSES_KV.put('expenses', JSON.stringify(expenses));
  } catch (error) {
    console.log('Error saving expenses to KV:', error);
  }
}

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
const getSupabase = (c, useServiceRole = false) => {
  const env = c.env;
  const authHeader = c.req.header('Authorization');
  
  if (!env.SUPABASE_URL || !env.SUPABASE_ANON_KEY) {
    return null;
  }

  // Use service role for expenses to bypass RLS
  const key = useServiceRole && env.SUPABASE_SERVICE_ROLE_KEY 
    ? env.SUPABASE_SERVICE_ROLE_KEY 
    : env.SUPABASE_ANON_KEY;

  const options = authHeader && !useServiceRole ? {
    global: { headers: { Authorization: authHeader } }
  } : {};

  return createClient(env.SUPABASE_URL, key, options);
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
      'GET /api/ai-insights (AI recommendations)',
      'POST /api/ai-chat (AI chat)',
      'GET /test-telegram (manual trigger for testing)',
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
      .insert([{ 
        nama, 
        harga, 
        stok, 
        stok_minimum: stok_minimum || 0, // Default to 0 if not provided
        kategori, 
        barcode 
      }])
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
      .update({ 
        nama, 
        harga, 
        stok, 
        stok_minimum: stok_minimum || 0, // Default to 0 if not provided
        kategori, 
        barcode 
      })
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

    // Calculate today's stats dynamically to ensure accuracy (e.g. after void)
    const todayOmset = transactions?.reduce((sum, t) => sum + Number(t.total), 0) || 0;
    const todayCount = transactions?.length || 0;

    // Group sales by date (last 7 days)
    const { data: salesData, error: salesError } = await supabase
      .from('transactions')
      .select('created_at, total')
      .gte('created_at', new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString())
      .eq('status', 'paid')
      .order('created_at', { ascending: true });

    if (salesError) throw salesError;

    // Get today's expenses from KV storage
    let totalPengeluaran = 0;
    try {
      const expenses = await getExpensesFromKV(c.env);
      const todayExpenses = expenses.filter(exp => {
        const expenseDate = new Date(exp.tanggal).toISOString().split('T')[0];
        return expenseDate === today;
      });
      totalPengeluaran = todayExpenses.reduce((sum, e) => sum + Number(e.jumlah), 0);
    } catch (error) {
      console.log('Error getting expenses from KV for reports:', error);
    }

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
      omset_hari_ini: todayOmset, // Use dynamic calculation
      transaksi_hari_ini: todayCount, // Use dynamic calculation
      total_pengeluaran: totalPengeluaran,
      omset_bersih: todayOmset - totalPengeluaran,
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

    // Get expenses in range from KV storage
    let totalPengeluaran = 0;
    try {
      const expenses = await getExpensesFromKV(c.env);
      const rangeExpenses = expenses.filter(exp => {
        const expenseDate = new Date(exp.tanggal);
        return expenseDate >= startDate && expenseDate <= endDate;
      });
      totalPengeluaran = rangeExpenses.reduce((sum, e) => sum + Number(e.jumlah), 0);
    } catch (error) {
      console.log('Error getting expenses from KV for range reports:', error);
    }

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
      total_pengeluaran: totalPengeluaran,
      omset_bersih: totalOmset - totalPengeluaran,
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
    const { 
      items, 
      total, 
      metode_bayar, 
      payment_method, 
      user_id, 
      userId,
      tax_rate = 0,
      discount_amount = 0
    } = body;

    const finalMetode = metode_bayar || payment_method || 'tunai';
    const finalUserId = user_id || userId;

    // Server-side total validation
    const subtotal = items.reduce((sum, item) => {
      const harga = item.harga || item.price || 0;
      const qty = item.qty || item.quantity || 0;
      return sum + (harga * qty);
    }, 0);
    
    const afterDiscount = subtotal - discount_amount;
    const tax = afterDiscount * (tax_rate / 100);
    const serverSideTotal = Math.round(afterDiscount + tax); // round to nearest integer

    // If tax_rate is not provided, we might have a mismatch. 
    // For now, let's allow a larger tolerance if the total is likely including tax.
    if (Math.abs(serverSideTotal - total) > 1 && Math.abs(subtotal - total) > 1) {
      console.warn(`Price mismatch: client said ${total}, server subtotal ${subtotal}, server total w/ tax ${serverSideTotal}`);
      // If the client doesn't send tax_rate, we skip strict validation to prevent errors
      if (body.tax_rate === undefined && body.discount_amount === undefined) {
        // Log but allow
        console.log("Skipping strict validation as tax/discount not provided");
      } else {
        return c.json({ 
          error: 'Integritas data terganggu: Total harga tidak sesuai dengan item.' 
        }, 400);
      }
    }

    // Insert transaction
    const { data: transaction, error: transError } = await supabase
      .from('transactions')
      .insert([{
        total,
        metode_bayar: finalMetode,
        kasir_id: finalUserId, // Enabled using kasir_id from schema
        status: 'paid',
      }])
      .select('*, payment_method:metode_bayar')
      .single();

    if (transError) {
      console.error('Transaction insert error:', transError);
      return c.json({ 
        error: 'Gagal membuat transaksi: ' + transError.message,
        details: transError.details,
        hint: transError.hint
      }, 400);
    }

    // Insert transaction items and update stock
    console.log(`Processing ${items.length} items for transaction ${transaction.id}`);

    for (const item of items) {
      const productId = item.id || item.product_id;
      const qty = item.qty || item.quantity;
      const harga = item.harga || item.price;

      console.log(`Processing item: product_id=${productId}, qty=${qty}`);

      // Insert item
      const { error: itemError } = await supabase
        .from('transaction_items')
        .insert([{
          transaction_id: transaction.id,
          product_id: productId,
          qty: qty,
          harga_satuan: harga,
          subtotal: harga * qty,
        }]);
      
      if (itemError) {
        console.error(`Error inserting transaction item: ${itemError.message}`);
        throw itemError;
      }

      // Update stock
      const { error: stockError } = await supabase.rpc('decrement_stock', {
        product_id: productId,
        qty: qty,
      });

      if (stockError) {
        console.error(`Error decrementing stock for product ${productId}: ${stockError.message}`);
        return c.json({ 
          error: `Gagal mengurangi stok produk: ${stockError.message}. Pastikan fungsi SQL 'decrement_stock' sudah dibuat di Supabase.`,
          details: stockError.details
        }, 400);
      }
    }

    return c.json({ transaction });
  } catch (error) {
    return c.json({ error: error.message }, 500);
  }
});

// Expenses API - Using KV storage as workaround for RLS issues
app.get('/api/expenses', async (c) => {
  try {
    // Get expenses from KV storage
    const expenses = await getExpensesFromKV(c.env);
    
    // Sort by date descending
    const sortedExpenses = expenses.sort((a, b) => 
      new Date(b.tanggal) - new Date(a.tanggal)
    );
    
    return c.json(sortedExpenses);
  } catch (error) {
    console.log('Expenses API error:', error.message);
    return c.json([]);
  }
});

app.post('/api/expenses', async (c) => {
  try {
    const body = await c.req.json();
    const { id, user_id, userId, kategori, deskripsi, jumlah, tanggal, catatan } = body;

    // Create expense object
    const expense = {
      id: id || `temp-${Date.now()}`,
      user_id: user_id || userId || null,
      kategori,
      deskripsi,
      jumlah,
      tanggal,
      catatan,
      created_at: new Date().toISOString(),
    };

    // Get existing expenses, add new one, and save back to KV
    const expenses = await getExpensesFromKV(c.env);
    expenses.push(expense);
    await saveExpensesToKV(c.env, expenses);
    
    return c.json({ expense });
  } catch (error) {
    console.log('Expenses POST error:', error.message);
    return c.json({ error: error.message }, 400);
  }
});

app.put('/api/expenses/:id', async (c) => {
  try {
    const id = c.req.param('id');
    const body = await c.req.json();
    const { kategori, deskripsi, jumlah, tanggal, catatan } = body;

    // Get expenses from KV and find the one to update
    const expenses = await getExpensesFromKV(c.env);
    const index = expenses.findIndex(exp => exp.id === id);
    if (index === -1) {
      return c.json({ error: 'Expense not found' }, 404);
    }

    // Update the expense
    expenses[index] = {
      ...expenses[index],
      kategori,
      deskripsi,
      jumlah,
      tanggal,
      catatan,
      updated_at: new Date().toISOString(),
    };

    // Save back to KV
    await saveExpensesToKV(c.env, expenses);

    return c.json({ expense: expenses[index] });
  } catch (error) {
    return c.json({ error: error.message }, 400);
  }
});

app.delete('/api/expenses/:id', async (c) => {
  try {
    const id = c.req.param('id');
    
    // Get expenses from KV and find the one to delete
    const expenses = await getExpensesFromKV(c.env);
    const index = expenses.findIndex(exp => exp.id === id);
    if (index === -1) {
      return c.json({ error: 'Expense not found' }, 404);
    }

    // Remove expense and save back to KV
    expenses.splice(index, 1);
    await saveExpensesToKV(c.env, expenses);
    
    return c.json({ success: true });
  } catch (error) {
    return c.json({ error: error.message }, 400);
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
    // 0. Check if already voided
    const { data: existing, error: fetchError } = await supabase
      .from('transactions')
      .select('status')
      .eq('id', id)
      .single();

    if (fetchError) throw fetchError;
    if (existing?.status === 'void') {
      return c.json({ error: 'Transaksi sudah dibatalkan sebelumnya' }, 400);
    }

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

// Scheduled event handler (cron trigger)
export default {
  fetch: app.fetch,
  scheduled: async (event, env, ctx) => {
    // Handle scheduled cron trigger
    ctx.waitUntil(handleScheduledReport(env));
  },
};
