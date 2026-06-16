import { createClient } from '@supabase/supabase-js';

/**
 * Scheduled Worker untuk kirim laporan harian ke WhatsApp
 * Trigger: Setiap hari jam 06:00 WIB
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

// Format pesan WhatsApp
function formatWhatsAppMessage(report) {
  let message = `📊 *LAPORAN HARIAN OMZETAI*\n`;
  message += `📅 ${report.tanggal}\n`;
  message += `━━━━━━━━━━━━━━━━━━━━\n\n`;
  
  message += `💰 *RINGKASAN PENJUALAN*\n`;
  message += `• Total Omset: ${formatRupiah(report.totalOmset)}\n`;
  message += `• Total Transaksi: ${report.totalTransaksi}x\n`;
  message += `• Rata-rata: ${formatRupiah(report.rataRata)}\n`;
  message += `• Metode Terbanyak: ${report.metodeTerbanyak.toUpperCase()}\n\n`;
  
  if (report.produkTerlaris.length > 0) {
    message += `🔥 *PRODUK TERLARIS*\n`;
    report.produkTerlaris.forEach((p, i) => {
      message += `${i + 1}. ${p.nama} - ${p.qty}x (${formatRupiah(p.total)})\n`;
    });
    message += `\n`;
  }
  
  if (report.lowStock.length > 0) {
    message += `⚠️ *STOK RENDAH*\n`;
    report.lowStock.forEach((p) => {
      message += `• ${p.nama}: ${p.stok} unit (min: ${p.stok_minimum})\n`;
    });
    message += `\n`;
  }
  
  message += `━━━━━━━━━━━━━━━━━━━━\n`;
  message += `🤖 Laporan otomatis dari OmzetAi\n`;
  message += `🌐 https://kasirpos.pages.dev`;
  
  return message;
}

// Kirim ke WhatsApp via Fonnte
async function sendToWhatsApp(message, phoneNumber, apiKey) {
  const response = await fetch('https://api.fonnte.com/send', {
    method: 'POST',
    headers: {
      'Authorization': apiKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      target: phoneNumber,
      message: message,
      countryCode: '62', // Indonesia
    }),
  });

  return response.json();
}

// Main scheduled handler
export default {
  async scheduled(event, env, ctx) {
    try {
      console.log('Starting daily report generation...');
      
      // Initialize Supabase
      const supabase = createClient(env.SUPABASE_URL, env.SUPABASE_ANON_KEY);
      
      // Generate report
      const report = await generateDailyReport(supabase);
      
      // Format message
      const message = formatWhatsAppMessage(report);
      
      // Send to WhatsApp
      const result = await sendToWhatsApp(
        message,
        env.WHATSAPP_NUMBER, // e.g., "6281234567890"
        env.FONNTE_API_KEY
      );
      
      console.log('Report sent successfully:', result);
      
      return new Response('Daily report sent', { status: 200 });
    } catch (error) {
      console.error('Error sending daily report:', error);
      return new Response('Error: ' + error.message, { status: 500 });
    }
  },
};
