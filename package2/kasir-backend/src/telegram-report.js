import { createClient } from '@supabase/supabase-js';

/**
 * Scheduled Worker untuk kirim laporan harian ke Telegram
 * Trigger: Setiap hari jam 06:00 WIB
 * 
 * Setup:
 * 1. Buat bot di Telegram: chat @BotFather, ketik /newbot
 * 2. Dapatkan token bot
 * 3. Start chat dengan bot kamu
 * 4. Dapatkan chat_id: https://api.telegram.org/bot<TOKEN>/getUpdates
 * 5. Set secrets di Cloudflare Workers:
 *    - wrangler secret put TELEGRAM_BOT_TOKEN
 *    - wrangler secret put TELEGRAM_CHAT_ID
 */

// Format Rupiah
const formatRupiah = (value) => {
  return new Intl.NumberFormat('id-ID', {
    style: 'currency',
    currency: 'IDR',
    maximumFractionDigits: 0,
  }).format(value);
};

// Generate laporan harian
async function generateDailyReport(supabase) {
  const today = new Date().toISOString().split('T')[0];
  
  // Get today's transactions
  const { data: transactions, error: transError } = await supabase
    .from('transactions')
    .select('*')
    .gte('created_at', `${today}T00:00:00`)
    .lte('created_at', `${today}T23:59:59`)
    .eq('status', 'paid');

  if (transError) throw transError;

  const totalOmset = transactions.reduce((sum, t) => sum + Number(t.total), 0);
  const totalTransaksi = transactions.length;
  const rataRata = totalTransaksi > 0 ? totalOmset / totalTransaksi : 0;

  // Get payment method counts
  const metodeCounts = {};
  transactions.forEach((t) => {
    metodeCounts[t.metode_bayar] = (metodeCounts[t.metode_bayar] || 0) + 1;
  });
  const metodeTerbanyak = Object.entries(metodeCounts)
    .sort((a, b) => b[1] - a[1])[0]?.[0] || 'tunai';

  // Get best sellers
  const { data: transactionIds } = await supabase
    .from('transactions')
    .select('id')
    .gte('created_at', `${today}T00:00:00`)
    .lte('created_at', `${today}T23:59:59`)
    .eq('status', 'paid');

  const ids = transactionIds.map(t => t.id);

  let produkTerlaris = [];
  if (ids.length > 0) {
    const { data: bestSellers } = await supabase
      .from('transaction_items')
      .select(`qty, subtotal, product_id, products (nama)`)
      .in('transaction_id', ids);

    const productStats = {};
    bestSellers?.forEach((item) => {
      const productName = item.products?.nama || 'Unknown';
      if (!productStats[productName]) {
        productStats[productName] = { nama: productName, qty: 0, total: 0 };
      }
      productStats[productName].qty += item.qty;
      productStats[productName].total += Number(item.subtotal);
    });

    produkTerlaris = Object.values(productStats)
      .sort((a, b) => b.qty - a.qty)
      .slice(0, 5);
  }

  // Get low stock products
  const { data: lowStock } = await supabase
    .from('products')
    .select('nama, stok, stok_minimum')
    .lte('stok', 'stok_minimum')
    .limit(5);

  return {
    tanggal: new Date().toLocaleDateString('id-ID', { 
      weekday: 'long', 
      year: 'numeric', 
      month: 'long', 
      day: 'numeric' 
    }),
    totalOmset,
    totalTransaksi,
    rataRata,
    metodeTerbanyak,
    produkTerlaris,
    lowStock: lowStock || [],
  };
}

// Format pesan Telegram (support Markdown)
function formatTelegramMessage(report) {
  let message = `📊 *LAPORAN HARIAN OMZETAI*\n`;
  message += `📅 ${report.tanggal}\n`;
  message += `━━━━━━━━━━━━━━━━━━━━\n\n`;
  
  message += `💰 *RINGKASAN PENJUALAN*\n`;
  message += `• Total Omset: \`${formatRupiah(report.totalOmset)}\`\n`;
  message += `• Total Transaksi: *${report.totalTransaksi}x*\n`;
  message += `• Rata-rata: \`${formatRupiah(report.rataRata)}\`\n`;
  message += `• Metode Terbanyak: *${report.metodeTerbanyak.toUpperCase()}*\n\n`;
  
  if (report.produkTerlaris.length > 0) {
    message += `🔥 *PRODUK TERLARIS*\n`;
    report.produkTerlaris.forEach((p, i) => {
      message += `${i + 1}\\. ${p.nama} \\- ${p.qty}x \\(${formatRupiah(p.total)}\\)\n`;
    });
    message += `\n`;
  }
  
  if (report.lowStock.length > 0) {
    message += `⚠️ *STOK RENDAH*\n`;
    report.lowStock.forEach((p) => {
      message += `• ${p.nama}: *${p.stok}* unit \\(min: ${p.stok_minimum}\\)\n`;
    });
    message += `\n`;
  }
  
  message += `━━━━━━━━━━━━━━━━━━━━\n`;
  message += `🤖 Laporan otomatis dari OmzetAi\n`;
  message += `🌐 [Buka Dashboard](https://kasirpos.pages.dev)`;
  
  return message;
}

// Kirim ke Telegram
async function sendToTelegram(message, botToken, chatId) {
  const url = `https://api.telegram.org/bot${botToken}/sendMessage`;
  
  const response = await fetch(url, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      chat_id: chatId,
      text: message,
      parse_mode: 'MarkdownV2',
      disable_web_page_preview: false,
    }),
  });

  return response.json();
}

// Main scheduled handler
export async function handleScheduledReport(env) {
  try {
    console.log('Starting daily report generation...');
    
    // Initialize Supabase
    const supabase = createClient(env.SUPABASE_URL, env.SUPABASE_ANON_KEY);
    
    // Generate report
    const report = await generateDailyReport(supabase);
    
    // Format message
    const message = formatTelegramMessage(report);
    
    // Send to Telegram
    const result = await sendToTelegram(
      message,
      env.TELEGRAM_BOT_TOKEN,
      env.TELEGRAM_CHAT_ID
    );
    
    console.log('Report sent successfully:', result);
    
    return { success: true, result };
  } catch (error) {
    console.error('Error sending daily report:', error);
    throw error;
  }
}
