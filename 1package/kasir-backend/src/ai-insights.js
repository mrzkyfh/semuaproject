import { createClient } from '@supabase/supabase-js';

/**
 * AI Insights Module
 * Menganalisis data penjualan dan memberikan rekomendasi bisnis
 */

// Format Rupiah
const formatRupiah = (value) => {
  return new Intl.NumberFormat('id-ID', {
    style: 'currency',
    currency: 'IDR',
    maximumFractionDigits: 0,
  }).format(value);
};

// Analisis data penjualan
async function analyzeBusinessData(supabase) {
  const today = new Date();
  const last7Days = new Date(today.getTime() - 7 * 24 * 60 * 60 * 1000);
  const last30Days = new Date(today.getTime() - 30 * 24 * 60 * 60 * 1000);

  // Get transactions last 30 days
  const { data: transactions30d } = await supabase
    .from('transactions')
    .select('*')
    .gte('created_at', last30Days.toISOString())
    .eq('status', 'paid');

  // Get transactions last 7 days
  const { data: transactions7d } = await supabase
    .from('transactions')
    .select('*')
    .gte('created_at', last7Days.toISOString())
    .eq('status', 'paid');

  // Get today's transactions
  const todayStart = new Date(today.setHours(0, 0, 0, 0));
  const { data: transactionsToday } = await supabase
    .from('transactions')
    .select('*')
    .gte('created_at', todayStart.toISOString())
    .eq('status', 'paid');

  // Calculate metrics
  const omset30d = transactions30d?.reduce((sum, t) => sum + Number(t.total), 0) || 0;
  const omset7d = transactions7d?.reduce((sum, t) => sum + Number(t.total), 0) || 0;
  const omsetToday = transactionsToday?.reduce((sum, t) => sum + Number(t.total), 0) || 0;

  const avgDaily30d = omset30d / 30;
  const avgDaily7d = omset7d / 7;

  // Trend analysis
  const trend = avgDaily7d > avgDaily30d ? 'naik' : avgDaily7d < avgDaily30d ? 'turun' : 'stabil';
  const trendPercentage = avgDaily30d > 0 ? ((avgDaily7d - avgDaily30d) / avgDaily30d * 100).toFixed(1) : 0;

  // Get product sales data
  const transactionIds30d = transactions30d?.map(t => t.id) || [];
  let productSales = [];
  
  if (transactionIds30d.length > 0) {
    const { data: items } = await supabase
      .from('transaction_items')
      .select(`qty, subtotal, harga_satuan, product_id, products (nama, harga, kategori)`)
      .in('transaction_id', transactionIds30d);

    const productStats = {};
    items?.forEach((item) => {
      const productName = item.products?.nama || 'Unknown';
      const productId = item.product_id;
      if (!productStats[productId]) {
        productStats[productId] = {
          id: productId,
          nama: productName,
          kategori: item.products?.kategori || 'Lainnya',
          harga: item.products?.harga || 0,
          qty: 0,
          total: 0,
          transactions: 0,
        };
      }
      productStats[productId].qty += item.qty;
      productStats[productId].total += Number(item.subtotal);
      productStats[productId].transactions += 1;
    });

    productSales = Object.values(productStats).sort((a, b) => b.total - a.total);
  }

  // Get all products for stock analysis
  const { data: allProducts } = await supabase
    .from('products')
    .select('*');

  // Low stock products
  const lowStock = allProducts?.filter(p => p.stok <= p.stok_minimum) || [];

  // Slow moving products (tidak laku dalam 30 hari)
  const soldProductIds = new Set(productSales.map(p => p.id));
  const slowMoving = allProducts?.filter(p => !soldProductIds.has(p.id)) || [];

  // Payment method analysis
  const paymentMethods = {};
  transactions30d?.forEach(t => {
    paymentMethods[t.metode_bayar] = (paymentMethods[t.metode_bayar] || 0) + 1;
  });

  // Peak hours analysis
  const hourlyData = {};
  transactions30d?.forEach(t => {
    const hour = new Date(t.created_at).getHours();
    hourlyData[hour] = (hourlyData[hour] || 0) + 1;
  });
  const peakHour = Object.entries(hourlyData).sort((a, b) => b[1] - a[1])[0];

  return {
    omset: {
      today: omsetToday,
      last7days: omset7d,
      last30days: omset30d,
      avgDaily30d,
      avgDaily7d,
    },
    trend: {
      direction: trend,
      percentage: trendPercentage,
    },
    transactions: {
      today: transactionsToday?.length || 0,
      last7days: transactions7d?.length || 0,
      last30days: transactions30d?.length || 0,
    },
    products: {
      topSellers: productSales.slice(0, 10),
      lowStock,
      slowMoving: slowMoving.slice(0, 10),
      totalProducts: allProducts?.length || 0,
    },
    paymentMethods,
    peakHour: peakHour ? { hour: peakHour[0], count: peakHour[1] } : null,
  };
}

// Generate AI recommendations using Cerebras
async function generateAIRecommendations(businessData, cerebrasApiKey, cerebrasModel) {
  const prompt = `Kamu adalah konsultan bisnis untuk toko/warung. Analisis data berikut dan berikan rekomendasi konkret:

DATA BISNIS:
- Omset 30 hari: ${formatRupiah(businessData.omset.last30days)}
- Omset 7 hari terakhir: ${formatRupiah(businessData.omset.last7days)}
- Omset hari ini: ${formatRupiah(businessData.omset.today)}
- Rata-rata harian (30 hari): ${formatRupiah(businessData.omset.avgDaily30d)}
- Rata-rata harian (7 hari): ${formatRupiah(businessData.omset.avgDaily7d)}
- Trend: ${businessData.trend.direction} ${businessData.trend.percentage}%
- Total transaksi 30 hari: ${businessData.transactions.last30days}x

PRODUK TERLARIS (Top 5):
${businessData.products.topSellers.slice(0, 5).map((p, i) => 
  `${i + 1}. ${p.nama} - ${p.qty}x terjual (${formatRupiah(p.total)}) - Kategori: ${p.kategori}`
).join('\n')}

PRODUK SLOW MOVING (tidak laku 30 hari):
${businessData.products.slowMoving.length > 0 
  ? businessData.products.slowMoving.slice(0, 5).map(p => `- ${p.nama} (Stok: ${p.stok})`).join('\n')
  : '- Tidak ada'}

STOK RENDAH:
${businessData.products.lowStock.length > 0
  ? businessData.products.lowStock.map(p => `- ${p.nama}: ${p.stok} unit (min: ${p.stok_minimum})`).join('\n')
  : '- Tidak ada'}

METODE PEMBAYARAN:
${Object.entries(businessData.paymentMethods).map(([method, count]) => `- ${method}: ${count}x`).join('\n')}

JAM RAMAI:
${businessData.peakHour ? `Jam ${businessData.peakHour.hour}:00 (${businessData.peakHour.count} transaksi)` : 'Data tidak cukup'}

TUGAS:
Berikan rekomendasi dalam format berikut (gunakan bahasa Indonesia yang natural dan praktis):

1. REKOMENDASI PROMO (3-4 ide promo konkret yang bisa langsung diterapkan)
2. STRATEGI PENINGKATAN PENJUALAN (3-4 strategi praktis)
3. OPTIMASI STOK (saran untuk produk slow moving dan stok rendah)
4. INSIGHT TAMBAHAN (1-2 insight menarik dari data)

Berikan jawaban yang PRAKTIS, ACTIONABLE, dan SPESIFIK untuk toko ini. Jangan terlalu formal, gunakan bahasa yang friendly tapi profesional.`;

  try {
    const response = await fetch('https://api.cerebras.ai/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${cerebrasApiKey}`,
      },
      body: JSON.stringify({
        model: cerebrasModel || 'llama3.1-70b',
        messages: [
          {
            role: 'system',
            content: 'Kamu adalah konsultan bisnis yang ahli dalam retail dan F&B. Berikan rekomendasi yang praktis dan mudah diterapkan.',
          },
          {
            role: 'user',
            content: prompt,
          },
        ],
        temperature: 0.7,
        max_tokens: 2000,
      }),
    });

    if (!response.ok) {
      const errorText = await response.text();
      console.error('Cerebras API error:', response.status, errorText);
      throw new Error(`Cerebras API error: ${response.status} - ${errorText}`);
    }

    const data = await response.json();
    return data.choices[0].message.content;
  } catch (error) {
    console.error('AI generation error:', error);
    throw error;
  }
}

// Generate fallback recommendations (jika AI tidak tersedia)
function generateFallbackRecommendations(businessData) {
  let recommendations = '📊 ANALISIS BISNIS\n\n';

  // Trend analysis
  if (businessData.trend.direction === 'naik') {
    recommendations += `✅ Penjualan sedang NAIK ${businessData.trend.percentage}%! Pertahankan momentum ini.\n\n`;
  } else if (businessData.trend.direction === 'turun') {
    recommendations += `⚠️ Penjualan turun ${businessData.trend.percentage}%. Perlu strategi untuk meningkatkan.\n\n`;
  } else {
    recommendations += `📈 Penjualan stabil. Ada peluang untuk meningkatkan lebih lanjut.\n\n`;
  }

  // Promo recommendations
  recommendations += '💡 REKOMENDASI PROMO:\n\n';
  
  if (businessData.products.topSellers.length > 0) {
    const top1 = businessData.products.topSellers[0];
    recommendations += `1. PAKET HEMAT: Bundle "${top1.nama}" (produk terlaris) dengan produk lain, diskon 10-15%\n`;
  }

  if (businessData.products.slowMoving.length > 0) {
    recommendations += `2. FLASH SALE: Diskon 20-30% untuk produk slow moving (${businessData.products.slowMoving.slice(0, 3).map(p => p.nama).join(', ')})\n`;
  }

  if (businessData.peakHour) {
    const offPeakHour = parseInt(businessData.peakHour.hour) + 3;
    recommendations += `3. HAPPY HOUR: Diskon 10% di jam sepi (sekitar jam ${offPeakHour}:00) untuk meratakan traffic\n`;
  }

  recommendations += `4. LOYALTY PROGRAM: Beli 5 gratis 1 untuk produk pilihan\n\n`;

  // Stock optimization
  recommendations += '📦 OPTIMASI STOK:\n\n';
  
  if (businessData.products.lowStock.length > 0) {
    recommendations += `⚠️ SEGERA RESTOCK: ${businessData.products.lowStock.map(p => p.nama).join(', ')}\n`;
  }

  if (businessData.products.slowMoving.length > 0) {
    recommendations += `🔄 KURANGI STOK: ${businessData.products.slowMoving.slice(0, 3).map(p => p.nama).join(', ')} - tidak laku 30 hari\n`;
  }

  recommendations += '\n📈 STRATEGI PENINGKATAN:\n\n';
  recommendations += `1. Fokus promosi produk terlaris (${businessData.products.topSellers[0]?.nama})\n`;
  recommendations += `2. Cross-selling: Tawarkan produk komplementer saat checkout\n`;
  recommendations += `3. Tingkatkan promosi di media sosial\n`;
  recommendations += `4. Pertimbangkan program membership/kartu langganan\n`;

  return recommendations;
}

// Main handler untuk AI insights
export async function handleAIInsights(env, supabaseClient = null) {
  try {
    // Use provided supabase client (authenticated) or create a new one
    const supabase = supabaseClient || createClient(env.SUPABASE_URL, env.SUPABASE_ANON_KEY);
    
    // Analyze business data
    const businessData = await analyzeBusinessData(supabase);
    
    // Generate recommendations
    let recommendations;
    
    if (env.CEREBRAS_API_KEY) {
      try {
        recommendations = await generateAIRecommendations(
          businessData,
          env.CEREBRAS_API_KEY,
          env.CEREBRAS_MODEL
        );
      } catch (aiError) {
        console.error('AI generation failed, using fallback:', aiError);
        recommendations = generateFallbackRecommendations(businessData);
      }
    } else {
      recommendations = generateFallbackRecommendations(businessData);
    }

    return {
      success: true,
      data: businessData,
      recommendations,
      timestamp: new Date().toISOString(),
    };
  } catch (error) {
    console.error('Error generating AI insights:', error);
    throw error;
  }
}

// Handler untuk chat AI (pertanyaan spesifik)
export async function handleAIChat(env, userMessage, supabaseClient = null) {
  try {
    const supabase = supabaseClient || createClient(env.SUPABASE_URL, env.SUPABASE_ANON_KEY);
    const businessData = await analyzeBusinessData(supabase);

    // Build comprehensive context for AI with ALL business data
    const context = buildComprehensiveContext(businessData);

    // Try AI first if API key available
    if (env.CEREBRAS_API_KEY) {
      try {
        // Call Cerebras AI with correct model name
        const response = await fetch('https://api.cerebras.ai/v1/chat/completions', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Authorization': `Bearer ${env.CEREBRAS_API_KEY}`,
          },
          body: JSON.stringify({
            model: env.CEREBRAS_MODEL || 'llama3.1-8b',
            messages: [
              {
                role: 'system',
                content: `Kamu adalah OmzetAi, asisten bisnis cerdas dan teman diskusi yang handal untuk pemilik toko/warung. 
                
Kamu memiliki akses ke data bisnis untuk membantu memberikan insight, namun kamu juga bisa diajak berdiskusi tentang topik apa saja, memberikan saran umum, atau sekadar berbincang ramah.

ATURAN:
1. Jadilah teman diskusi yang menyenangkan, suportif, dan solutif.
2. Jika ditanya tentang bisnis/toko, gunakan data yang tersedia untuk memberikan jawaban yang AKURAT dan SPESIFIK.
3. Jika ditanya di luar topik bisnis, jawablah dengan pengetahuan umum kamu dengan tetap menjaga gaya bahasa yang friendly dan profesional.
4. Gunakan bahasa Indonesia yang natural, santai tapi tetap sopan (seperti rekan kerja atau partner bisnis).
5. Berikan rekomendasi yang PRAKTIS dan bisa langsung diterapkan jika relevan.
6. Format jawaban dengan rapi menggunakan markdown (**, •, numbered list).

${context}`,
              },
              {
                role: 'user',
                content: userMessage,
              },
            ],
            temperature: 0.3, // Lower temperature for more accurate responses
            max_tokens: 1500,
          }),
        });

        if (response.ok) {
          const data = await response.json();
          return {
            success: true,
            answer: data.choices[0].message.content,
            data: businessData,
            mode: 'ai',
          };
        } else {
          const errorText = await response.text();
          console.error('Cerebras API error:', response.status, errorText);
          // Fall through to fallback
        }
      } catch (aiError) {
        console.error('AI request failed:', aiError);
        // Fall through to fallback
      }
    }
    
    // Fallback mode - always works
    return {
      success: true,
      answer: generateSmartAnswer(userMessage, businessData, context),
      data: businessData,
      mode: 'fallback',
    };
  } catch (error) {
    console.error('Error in AI chat:', error);
    throw error;
  }
}

// Build comprehensive context with ALL business data
function buildComprehensiveContext(businessData) {
  let context = `=== DATA BISNIS LENGKAP ===\n\n`;
  
  // OMSET & REVENUE
  context += `📊 OMSET & REVENUE:\n`;
  context += `- Omset hari ini: ${formatRupiah(businessData.omset.today)}\n`;
  context += `- Omset 7 hari terakhir: ${formatRupiah(businessData.omset.last7days)}\n`;
  context += `- Omset 30 hari terakhir: ${formatRupiah(businessData.omset.last30days)}\n`;
  context += `- Rata-rata omset per hari (30 hari): ${formatRupiah(businessData.omset.avgDaily30d)}\n`;
  context += `- Rata-rata omset per hari (7 hari): ${formatRupiah(businessData.omset.avgDaily7d)}\n`;
  context += `- Trend penjualan: ${businessData.trend.direction.toUpperCase()} ${Math.abs(businessData.trend.percentage)}%\n\n`;
  
  // TRANSAKSI
  context += `💳 TRANSAKSI:\n`;
  context += `- Transaksi hari ini: ${businessData.transactions.today}x\n`;
  context += `- Transaksi 7 hari: ${businessData.transactions.last7days}x\n`;
  context += `- Transaksi 30 hari: ${businessData.transactions.last30days}x\n`;
  if (businessData.transactions.last30days > 0) {
    const avgTransValue = businessData.omset.last30days / businessData.transactions.last30days;
    context += `- Rata-rata nilai per transaksi: ${formatRupiah(avgTransValue)}\n`;
  }
  context += `\n`;
  
  // PRODUK TERLARIS (Top 10)
  context += `🔥 PRODUK TERLARIS (30 hari terakhir):\n`;
  businessData.products.topSellers.forEach((p, i) => {
    context += `${i + 1}. ${p.nama}\n`;
    context += `   - Kategori: ${p.kategori}\n`;
    context += `   - Harga: ${formatRupiah(p.harga)}\n`;
    context += `   - Terjual: ${p.qty}x\n`;
    context += `   - Total revenue: ${formatRupiah(p.total)}\n`;
    context += `   - Frekuensi transaksi: ${p.transactions}x\n`;
  });
  context += `\n`;
  
  // STOK RENDAH
  if (businessData.products.lowStock.length > 0) {
    context += `⚠️ PRODUK STOK RENDAH:\n`;
    businessData.products.lowStock.forEach(p => {
      context += `- ${p.nama}: ${p.stok} unit (minimum: ${p.stok_minimum}, harga: ${formatRupiah(p.harga)})\n`;
    });
    context += `\n`;
  } else {
    context += `✅ STOK: Semua produk stok aman\n\n`;
  }
  
  // SLOW MOVING
  if (businessData.products.slowMoving.length > 0) {
    context += `🐌 PRODUK SLOW MOVING (tidak laku 30 hari):\n`;
    businessData.products.slowMoving.forEach(p => {
      context += `- ${p.nama}: Stok ${p.stok} unit, Harga ${formatRupiah(p.harga)}, Kategori ${p.kategori}\n`;
    });
    context += `\n`;
  }
  
  // METODE PEMBAYARAN
  context += `💰 METODE PEMBAYARAN (30 hari):\n`;
  const totalPayments = Object.values(businessData.paymentMethods).reduce((sum, count) => sum + count, 0);
  Object.entries(businessData.paymentMethods).forEach(([method, count]) => {
    const percentage = ((count / totalPayments) * 100).toFixed(1);
    context += `- ${method.toUpperCase()}: ${count}x (${percentage}%)\n`;
  });
  context += `\n`;
  
  // JAM RAMAI
  if (businessData.peakHour) {
    context += `⏰ JAM RAMAI:\n`;
    context += `- Jam tersibuk: ${businessData.peakHour.hour}:00 (${businessData.peakHour.count} transaksi)\n`;
    context += `\n`;
  }
  
  // TOTAL PRODUK
  context += `📦 INVENTORY:\n`;
  context += `- Total produk: ${businessData.products.totalProducts} item\n`;
  context += `- Produk terlaris: ${businessData.products.topSellers.length} item\n`;
  context += `- Produk stok rendah: ${businessData.products.lowStock.length} item\n`;
  context += `- Produk slow moving: ${businessData.products.slowMoving.length} item\n`;
  
  return context;
}

// Generate smart answer for fallback mode
function generateSmartAnswer(question, businessData, context) {
  const q = question.toLowerCase();
  
  // Detect question type and provide accurate answer
  if (q.includes('omset') || q.includes('penjualan') || q.includes('performa') || q.includes('pendapatan') || q.includes('revenue')) {
    return generateOmsetAnswer(businessData);
  }
  
  if (q.includes('promo') || q.includes('diskon') || q.includes('promosi')) {
    return generatePromoAnswer(businessData);
  }
  
  if (q.includes('stok') || q.includes('inventory') || q.includes('persediaan')) {
    return generateStockAnswer(businessData);
  }
  
  if (q.includes('produk') || q.includes('terlaris') || q.includes('laris') || q.includes('populer')) {
    return generateProductAnswer(businessData);
  }
  
  if (q.includes('meningkat') || q.includes('tingkat') || q.includes('cara') || q.includes('strategi')) {
    return generateStrategyAnswer(businessData);
  }
  
  if (q.includes('transaksi') || q.includes('pembeli') || q.includes('customer')) {
    return generateTransactionAnswer(businessData);
  }
  
  if (q.includes('bayar') || q.includes('payment') || q.includes('metode')) {
    return generatePaymentAnswer(businessData);
  }
  
  if (q.includes('jam') || q.includes('waktu') || q.includes('ramai') || q.includes('sepi')) {
    return generateTimeAnswer(businessData);
  }
  
  // Default: comprehensive overview
  return generateOverviewAnswer(businessData);
}

// Specific answer generators for fallback mode

function generateOmsetAnswer(businessData) {
  const trendEmoji = businessData.trend.direction === 'naik' ? '📈' : businessData.trend.direction === 'turun' ? '📉' : '➡️';
  const trendColor = businessData.trend.direction === 'naik' ? 'positif' : businessData.trend.direction === 'turun' ? 'perlu perhatian' : 'stabil';
  
  let answer = `${trendEmoji} **Performa Penjualan Bisnis Kamu**\n\n`;
  
  answer += `**Omset:**\n`;
  answer += `• Hari ini: ${formatRupiah(businessData.omset.today)}\n`;
  answer += `• 7 hari terakhir: ${formatRupiah(businessData.omset.last7days)}\n`;
  answer += `• 30 hari terakhir: ${formatRupiah(businessData.omset.last30days)}\n`;
  answer += `• Rata-rata per hari: ${formatRupiah(businessData.omset.avgDaily30d)}\n\n`;
  
  answer += `**Trend:**\n`;
  answer += `• Status: ${businessData.trend.direction.toUpperCase()} ${Math.abs(businessData.trend.percentage)}% (${trendColor})\n`;
  
  if (businessData.trend.direction === 'naik') {
    answer += `• 🎉 Bagus! Penjualan meningkat ${Math.abs(businessData.trend.percentage)}%\n`;
    answer += `• Pertahankan momentum dengan fokus pada produk terlaris\n`;
  } else if (businessData.trend.direction === 'turun') {
    answer += `• ⚠️ Penjualan menurun ${Math.abs(businessData.trend.percentage)}%\n`;
    answer += `• Saatnya buat strategi promo untuk boost penjualan\n`;
  } else {
    answer += `• Penjualan stabil, ada peluang untuk growth\n`;
  }
  
  answer += `\n**Transaksi:**\n`;
  answer += `• Hari ini: ${businessData.transactions.today}x\n`;
  answer += `• 7 hari: ${businessData.transactions.last7days}x\n`;
  answer += `• 30 hari: ${businessData.transactions.last30days}x\n`;
  
  if (businessData.transactions.last30days > 0) {
    const avgValue = businessData.omset.last30days / businessData.transactions.last30days;
    answer += `• Rata-rata nilai transaksi: ${formatRupiah(avgValue)}\n`;
  }
  
  return answer;
}

function generatePromoAnswer(businessData) {
  let answer = `🎯 **Rekomendasi Promo Berdasarkan Data**\n\n`;
  
  const topProduct = businessData.products.topSellers[0];
  const slowProducts = businessData.products.slowMoving.slice(0, 3);
  
  if (topProduct) {
    answer += `**1. Bundle Deal - Produk Terlaris**\n`;
    answer += `• Paket ${topProduct.nama} + produk lain\n`;
    answer += `• Diskon 15-20%\n`;
    answer += `• Target: Tingkatkan nilai transaksi\n`;
    answer += `• Potensi: +25% revenue\n\n`;
  }
  
  if (slowProducts.length > 0) {
    answer += `**2. Flash Sale - Slow Moving**\n`;
    answer += `• Produk: ${slowProducts.map(p => p.nama).join(', ')}\n`;
    answer += `• Diskon 25-30%\n`;
    answer += `• Target: Habiskan stok lama\n`;
    answer += `• Durasi: 3-7 hari\n\n`;
  }
  
  if (businessData.peakHour) {
    const offPeakHour = (parseInt(businessData.peakHour.hour) + 3) % 24;
    answer += `**3. Happy Hour - Jam Sepi**\n`;
    answer += `• Waktu: Sekitar jam ${offPeakHour}:00\n`;
    answer += `• Diskon 10-15%\n`;
    answer += `• Target: Ratakan traffic pelanggan\n`;
    answer += `• Benefit: Maksimalkan kapasitas\n\n`;
  }
  
  answer += `**4. Loyalty Program**\n`;
  answer += `• Beli 5 gratis 1 untuk produk pilihan\n`;
  answer += `• Kartu member dengan diskon 10%\n`;
  answer += `• Target: Repeat customer\n`;
  answer += `• Potensi: +30% customer retention\n\n`;
  
  answer += `💡 **Tips:** Kombinasikan 2-3 promo untuk hasil maksimal!`;
  
  return answer;
}

function generateStockAnswer(businessData) {
  let answer = `📦 **Status Inventory & Stok**\n\n`;
  
  answer += `**Overview:**\n`;
  answer += `• Total produk: ${businessData.products.totalProducts} item\n`;
  answer += `• Stok rendah: ${businessData.products.lowStock.length} item\n`;
  answer += `• Slow moving: ${businessData.products.slowMoving.length} item\n\n`;
  
  if (businessData.products.lowStock.length > 0) {
    answer += `⚠️ **URGENT - Stok Rendah (Segera Restock):**\n`;
    businessData.products.lowStock.forEach(p => {
      answer += `• **${p.nama}**\n`;
      answer += `  - Stok saat ini: ${p.stok} unit\n`;
      answer += `  - Minimum: ${p.stok_minimum} unit\n`;
      answer += `  - Harga: ${formatRupiah(p.harga)}\n`;
      answer += `  - Kategori: ${p.kategori}\n`;
    });
    answer += `\n`;
  } else {
    answer += `✅ **Stok Aman:** Semua produk stok di atas minimum\n\n`;
  }
  
  if (businessData.products.slowMoving.length > 0) {
    answer += `🐌 **Slow Moving (Tidak Laku 30 Hari):**\n`;
    businessData.products.slowMoving.slice(0, 5).forEach(p => {
      answer += `• **${p.nama}**\n`;
      answer += `  - Stok: ${p.stok} unit\n`;
      answer += `  - Harga: ${formatRupiah(p.harga)}\n`;
      answer += `  - Rekomendasi: Promo atau kurangi stok\n`;
    });
    answer += `\n`;
  }
  
  // Rekomendasi produk yang perlu ditambah stok (best sellers)
  const topSellers = businessData.products.topSellers.slice(0, 3);
  if (topSellers.length > 0) {
    answer += `🔥 **Prioritas Stok (Produk Laris):**\n`;
    topSellers.forEach(p => {
      answer += `• ${p.nama} - Terjual ${p.qty}x (pastikan stok cukup)\n`;
    });
  }
  
  return answer;
}

function generateProductAnswer(businessData) {
  let answer = `🔥 **Analisis Produk Terlaris**\n\n`;
  
  const topSellers = businessData.products.topSellers.slice(0, 10);
  
  if (topSellers.length === 0) {
    return `Belum ada data penjualan produk dalam 30 hari terakhir.`;
  }
  
  answer += `**Top 10 Produk (30 Hari Terakhir):**\n\n`;
  
  topSellers.forEach((p, i) => {
    answer += `**${i + 1}. ${p.nama}**\n`;
    answer += `• Kategori: ${p.kategori}\n`;
    answer += `• Harga: ${formatRupiah(p.harga)}\n`;
    answer += `• Terjual: ${p.qty}x\n`;
    answer += `• Revenue: ${formatRupiah(p.total)}\n`;
    answer += `• Frekuensi: ${p.transactions}x transaksi\n`;
    
    // Calculate average per transaction
    const avgPerTrans = p.qty / p.transactions;
    answer += `• Rata-rata per transaksi: ${avgPerTrans.toFixed(1)} unit\n\n`;
  });
  
  // Insights
  const totalRevenue = topSellers.reduce((sum, p) => sum + p.total, 0);
  const top3Revenue = topSellers.slice(0, 3).reduce((sum, p) => sum + p.total, 0);
  const top3Percentage = ((top3Revenue / totalRevenue) * 100).toFixed(1);
  
  answer += `💡 **Insights:**\n`;
  answer += `• Top 3 produk menyumbang ${top3Percentage}% dari total revenue\n`;
  answer += `• Fokus promosi pada produk-produk ini\n`;
  answer += `• Pastikan stok selalu tersedia\n`;
  
  return answer;
}

function generateStrategyAnswer(businessData) {
  let answer = `🚀 **Strategi Meningkatkan Omset**\n\n`;
  
  const topProduct = businessData.products.topSellers[0];
  const avgTransValue = businessData.transactions.last30days > 0 
    ? businessData.omset.last30days / businessData.transactions.last30days 
    : 0;
  
  answer += `**1. Maksimalkan Produk Terlaris**\n`;
  if (topProduct) {
    answer += `• Fokus: ${topProduct.nama}\n`;
    answer += `• Pastikan stok selalu ready\n`;
    answer += `• Buat variasi atau paket bundle\n`;
    answer += `• Promosi di media sosial\n\n`;
  }
  
  answer += `**2. Tingkatkan Nilai Transaksi**\n`;
  answer += `• Nilai transaksi saat ini: ${formatRupiah(avgTransValue)}\n`;
  answer += `• Target: Tingkatkan 20-30%\n`;
  answer += `• Cara: Cross-selling & upselling\n`;
  answer += `• Contoh: "Tambah X hanya Rp Y"\n\n`;
  
  answer += `**3. Promo Strategis**\n`;
  answer += `• Happy hour di jam sepi\n`;
  answer += `• Flash sale untuk slow moving\n`;
  answer += `• Bundle deal produk terlaris\n`;
  answer += `• Loyalty program untuk repeat customer\n\n`;
  
  answer += `**4. Marketing & Promosi**\n`;
  answer += `• WhatsApp blast ke pelanggan\n`;
  answer += `• Instagram/TikTok untuk awareness\n`;
  answer += `• Program referral (ajak teman dapat diskon)\n`;
  answer += `• Google My Business untuk local SEO\n\n`;
  
  answer += `**5. Optimasi Operasional**\n`;
  if (businessData.peakHour) {
    answer += `• Jam ramai: ${businessData.peakHour.hour}:00\n`;
    answer += `• Pastikan staff cukup di jam ramai\n`;
  }
  answer += `• Proses checkout yang cepat\n`;
  answer += `• Stok management yang baik\n\n`;
  
  answer += `🎯 **Target:** Tingkatkan omset 20-30% dalam 1 bulan!`;
  
  return answer;
}

function generateTransactionAnswer(businessData) {
  let answer = `💳 **Analisis Transaksi**\n\n`;
  
  answer += `**Volume Transaksi:**\n`;
  answer += `• Hari ini: ${businessData.transactions.today}x\n`;
  answer += `• 7 hari terakhir: ${businessData.transactions.last7days}x\n`;
  answer += `• 30 hari terakhir: ${businessData.transactions.last30days}x\n`;
  answer += `• Rata-rata per hari: ${(businessData.transactions.last30days / 30).toFixed(1)}x\n\n`;
  
  if (businessData.transactions.last30days > 0) {
    const avgValue = businessData.omset.last30days / businessData.transactions.last30days;
    answer += `**Nilai Transaksi:**\n`;
    answer += `• Rata-rata per transaksi: ${formatRupiah(avgValue)}\n`;
    answer += `• Total omset 30 hari: ${formatRupiah(businessData.omset.last30days)}\n\n`;
    
    answer += `💡 **Cara Tingkatkan:**\n`;
    answer += `• Cross-selling: Tawarkan produk komplementer\n`;
    answer += `• Upselling: Tawarkan size/variant lebih besar\n`;
    answer += `• Bundle: Paket hemat untuk multiple items\n`;
    answer += `• Minimum purchase: Free item untuk pembelian > Rp X\n`;
  }
  
  return answer;
}

function generatePaymentAnswer(businessData) {
  let answer = `💰 **Analisis Metode Pembayaran**\n\n`;
  
  const totalPayments = Object.values(businessData.paymentMethods).reduce((sum, count) => sum + count, 0);
  
  answer += `**Distribusi Pembayaran (30 Hari):**\n`;
  Object.entries(businessData.paymentMethods)
    .sort((a, b) => b[1] - a[1])
    .forEach(([method, count]) => {
      const percentage = ((count / totalPayments) * 100).toFixed(1);
      answer += `• ${method.toUpperCase()}: ${count}x (${percentage}%)\n`;
    });
  
  answer += `\n💡 **Insights:**\n`;
  const topMethod = Object.entries(businessData.paymentMethods).sort((a, b) => b[1] - a[1])[0];
  if (topMethod) {
    answer += `• Metode terpopuler: ${topMethod[0].toUpperCase()}\n`;
  }
  
  // Recommendations
  answer += `\n**Rekomendasi:**\n`;
  if (!businessData.paymentMethods.qris && !businessData.paymentMethods.QRIS) {
    answer += `• Tambahkan QRIS untuk kemudahan pembayaran digital\n`;
  }
  answer += `• Pastikan semua metode pembayaran berfungsi dengan baik\n`;
  answer += `• Berikan insentif untuk metode pembayaran tertentu\n`;
  
  return answer;
}

function generateTimeAnswer(businessData) {
  let answer = `⏰ **Analisis Waktu & Traffic**\n\n`;
  
  if (businessData.peakHour) {
    answer += `**Jam Ramai:**\n`;
    answer += `• Jam tersibuk: ${businessData.peakHour.hour}:00\n`;
    answer += `• Jumlah transaksi: ${businessData.peakHour.count}x\n\n`;
    
    answer += `💡 **Rekomendasi:**\n`;
    answer += `• Pastikan staff cukup di jam ${businessData.peakHour.hour}:00\n`;
    answer += `• Siapkan stok produk terlaris sebelum jam ramai\n`;
    answer += `• Proses checkout yang cepat untuk menghindari antrian\n\n`;
    
    const offPeakHour = (parseInt(businessData.peakHour.hour) + 3) % 24;
    answer += `**Strategi Jam Sepi:**\n`;
    answer += `• Buat happy hour sekitar jam ${offPeakHour}:00\n`;
    answer += `• Diskon 10-15% untuk meratakan traffic\n`;
    answer += `• Promosi khusus di jam-jam sepi\n`;
  } else {
    answer += `Belum ada data yang cukup untuk analisis jam ramai.\n`;
    answer += `Kumpulkan data lebih banyak untuk insights yang lebih baik.`;
  }
  
  return answer;
}

function generateOverviewAnswer(businessData) {
  let answer = `📊 **Overview Bisnis Lengkap**\n\n`;
  
  answer += `**Performa Penjualan:**\n`;
  answer += `• Omset 30 hari: ${formatRupiah(businessData.omset.last30days)}\n`;
  answer += `• Trend: ${businessData.trend.direction.toUpperCase()} ${Math.abs(businessData.trend.percentage)}%\n`;
  answer += `• Transaksi: ${businessData.transactions.last30days}x\n\n`;
  
  if (businessData.products.topSellers.length > 0) {
    answer += `**Produk Terlaris:**\n`;
    businessData.products.topSellers.slice(0, 3).forEach((p, i) => {
      answer += `${i + 1}. ${p.nama} - ${p.qty}x terjual\n`;
    });
    answer += `\n`;
  }
  
  if (businessData.products.lowStock.length > 0) {
    answer += `⚠️ **Perhatian:** ${businessData.products.lowStock.length} produk stok rendah\n\n`;
  }
  
  answer += `💡 **Pertanyaan yang bisa kamu tanyakan:**\n`;
  answer += `• "Bagaimana performa penjualan saya?"\n`;
  answer += `• "Produk apa yang paling laris?"\n`;
  answer += `• "Promo apa yang cocok?"\n`;
  answer += `• "Stok apa yang perlu saya perhatikan?"\n`;
  answer += `• "Bagaimana cara meningkatkan omset?"\n`;
  answer += `• "Metode pembayaran apa yang paling banyak digunakan?"\n`;
  answer += `• "Jam berapa toko paling ramai?"\n`;
  
  return answer;
}

// Simple answer generator for fallback (deprecated, use specific generators above)
function generateSimpleAnswer(question, businessData, context = '') {
  const q = question.toLowerCase();
  
  if (q.includes('omset') || q.includes('penjualan') || q.includes('performa')) {
    const trendEmoji = businessData.trend.direction === 'naik' ? '📈' : businessData.trend.direction === 'turun' ? '📉' : '➡️';
    const trendText = businessData.trend.direction === 'naik' 
      ? `Bagus! Penjualan naik ${Math.abs(businessData.trend.percentage)}%. Pertahankan momentum ini dengan fokus pada produk terlaris!` 
      : businessData.trend.direction === 'turun'
      ? `Penjualan turun ${Math.abs(businessData.trend.percentage)}%. Saatnya buat promo menarik untuk meningkatkan penjualan.`
      : 'Penjualan stabil. Coba strategi baru untuk meningkatkan penjualan.';
    
    return `${trendEmoji} **Performa Penjualan**\n\n` +
           `• Omset hari ini: ${formatRupiah(businessData.omset.today)}\n` +
           `• Omset 7 hari: ${formatRupiah(businessData.omset.last7days)}\n` +
           `• Omset 30 hari: ${formatRupiah(businessData.omset.last30days)}\n` +
           `• Trend: ${businessData.trend.direction.toUpperCase()} ${Math.abs(businessData.trend.percentage)}%\n\n` +
           `💡 ${trendText}`;
  }
  
  if (q.includes('promo') || q.includes('diskon')) {
    const topProduct = businessData.products.topSellers[0];
    const slowProduct = businessData.products.slowMoving[0];
    let answer = `🎯 **Rekomendasi Promo**\n\n`;
    
    if (topProduct) {
      answer += `1. **Bundle Deal**: Paket ${topProduct.nama} + produk lain, diskon 15%\n`;
    }
    if (slowProduct) {
      answer += `2. **Flash Sale**: Diskon 25% untuk ${slowProduct.nama} (slow moving)\n`;
    }
    answer += `3. **Happy Hour**: Diskon 10% di jam sepi untuk meratakan traffic\n`;
    answer += `4. **Loyalty Card**: Beli 5 gratis 1 untuk produk pilihan\n\n`;
    answer += `💰 Promo yang tepat bisa meningkatkan omset 20-30%!`;
    
    return answer;
  }
  
  if (q.includes('stok')) {
    let answer = `📦 **Status Stok**\n\n`;
    
    if (businessData.products.lowStock.length > 0) {
      answer += `⚠️ **STOK RENDAH** (segera restock):\n`;
      businessData.products.lowStock.forEach(p => {
        answer += `• ${p.nama}: ${p.stok} unit (min: ${p.stok_minimum})\n`;
      });
      answer += `\n`;
    } else {
      answer += `✅ Semua stok masih aman!\n\n`;
    }
    
    if (businessData.products.slowMoving.length > 0) {
      answer += `🐌 **Slow Moving** (tidak laku 30 hari):\n`;
      businessData.products.slowMoving.slice(0, 3).forEach(p => {
        answer += `• ${p.nama} (stok: ${p.stok})\n`;
      });
      answer += `\n💡 Pertimbangkan promo atau kurangi stok produk ini.`;
    }
    
    return answer || '✅ Stok kamu masih aman. Pantau terus produk terlaris agar tidak kehabisan.';
  }
  
  if (q.includes('produk') || q.includes('terlaris') || q.includes('laris')) {
    const top5 = businessData.products.topSellers.slice(0, 5);
    let answer = `🔥 **Produk Terlaris**\n\n`;
    
    top5.forEach((p, i) => {
      answer += `${i + 1}. **${p.nama}**\n`;
      answer += `   • Terjual: ${p.qty}x\n`;
      answer += `   • Revenue: ${formatRupiah(p.total)}\n`;
      answer += `   • Kategori: ${p.kategori}\n\n`;
    });
    
    answer += `💡 **Tips**: Fokus promosi pada produk-produk ini dan pastikan stok selalu tersedia!`;
    
    return answer;
  }
  
  if (q.includes('meningkat') || q.includes('tingkat') || q.includes('cara')) {
    return `🚀 **Strategi Meningkatkan Omset**\n\n` +
           `1. **Fokus Produk Terlaris**\n` +
           `   • Pastikan ${businessData.products.topSellers[0]?.nama || 'produk terlaris'} selalu ready\n` +
           `   • Buat variasi atau paket bundle\n\n` +
           `2. **Cross-Selling**\n` +
           `   • Tawarkan produk komplementer saat checkout\n` +
           `   • Contoh: Kopi + Roti, Minuman + Snack\n\n` +
           `3. **Promo Strategis**\n` +
           `   • Happy hour di jam sepi\n` +
           `   • Flash sale untuk slow moving\n` +
           `   • Loyalty program untuk repeat customer\n\n` +
           `4. **Marketing**\n` +
           `   • Promosi di media sosial\n` +
           `   • WhatsApp blast ke pelanggan\n` +
           `   • Program referral\n\n` +
           `💰 Target: Tingkatkan omset 20-30% dalam 1 bulan!`;
  }
  
  // Default response
  return `📊 **Data Bisnis Kamu**\n\n` +
         `• Omset hari ini: ${formatRupiah(businessData.omset.today)}\n` +
         `• Omset 7 hari: ${formatRupiah(businessData.omset.last7days)}\n` +
         `• Trend: ${businessData.trend.direction.toUpperCase()} ${Math.abs(businessData.trend.percentage)}%\n` +
         `• Transaksi hari ini: ${businessData.transactions.today}x\n\n` +
         `💡 Coba tanya:\n` +
         `• "Bagaimana performa penjualan saya?"\n` +
         `• "Produk apa yang paling laris?"\n` +
         `• "Promo apa yang cocok?"\n` +
         `• "Bagaimana cara meningkatkan omset?"`;
}
