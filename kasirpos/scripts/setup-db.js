#!/usr/bin/env node

/**
 * Script untuk setup database Supabase
 * Jalankan dengan: node scripts/setup-db.js
 */

import { createClient } from "@supabase/supabase-js";
import { readFileSync } from "fs";
import { fileURLToPath } from "url";
import { dirname, join } from "path";

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Load environment variables from .env.local
const envPath = join(__dirname, "../.env.local");
const envContent = readFileSync(envPath, "utf-8");
const envVars = {};
envContent.split("\n").forEach(line => {
  const [key, ...valueParts] = line.split("=");
  if (key && valueParts.length) {
    envVars[key.trim()] = valueParts.join("=").trim();
  }
});

const supabaseUrl = envVars.NEXT_PUBLIC_SUPABASE_URL;
const supabaseAnonKey = envVars.NEXT_PUBLIC_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  console.error("❌ Supabase credentials tidak ditemukan di .env.local");
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseAnonKey);

async function setupDatabase() {
  console.log("🚀 Memulai setup database...\n");

  try {
    // 1. Cek koneksi
    console.log("1️⃣ Mengecek koneksi ke Supabase...");
    const { data: testData, error: testError } = await supabase
      .from("products")
      .select("count")
      .limit(1);
    
    if (testError && testError.code === "42P01") {
      console.log("⚠️  Tabel belum ada. Silakan jalankan SQL schema di Supabase Dashboard:");
      console.log("   Dashboard > SQL Editor > Paste isi file supabase/schema.sql\n");
      return;
    }

    console.log("✅ Koneksi berhasil!\n");

    // 2. Cek apakah sudah ada data
    console.log("2️⃣ Mengecek data yang ada...");
    const { data: products, error: productsError } = await supabase
      .from("products")
      .select("*");

    if (productsError) {
      console.error("❌ Error mengecek products:", productsError.message);
      return;
    }

    console.log(`   📦 Produk: ${products.length} items`);

    // 3. Insert data demo jika belum ada
    if (products.length === 0) {
      console.log("\n3️⃣ Menambahkan data demo...");
      
      const demoProducts = [
        { nama: "Kopi Americano", harga: 25000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
        { nama: "Kopi Latte", harga: 30000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
        { nama: "Cappuccino", harga: 28000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
        { nama: "Espresso", harga: 20000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
        { nama: "Croissant", harga: 15000, stok: 50, stok_minimum: 5, kategori: "Makanan" },
        { nama: "Sandwich", harga: 35000, stok: 30, stok_minimum: 5, kategori: "Makanan" },
        { nama: "Cake Slice", harga: 25000, stok: 20, stok_minimum: 3, kategori: "Makanan" },
        { nama: "Donut", harga: 12000, stok: 40, stok_minimum: 5, kategori: "Makanan" },
      ];

      const { error: insertError } = await supabase
        .from("products")
        .insert(demoProducts);

      if (insertError) {
        console.error("❌ Error insert products:", insertError.message);
        return;
      }

      console.log("✅ Data demo berhasil ditambahkan!");
    } else {
      console.log("ℹ️  Data sudah ada, skip insert demo");
    }

    // 4. Cek transaksi
    const { data: transactions, error: transError } = await supabase
      .from("transactions")
      .select("*");

    if (transError) {
      console.error("❌ Error mengecek transactions:", transError.message);
      return;
    }

    console.log(`   💳 Transaksi: ${transactions.length} items`);

    // 5. Insert transaksi demo jika belum ada
    if (transactions.length === 0) {
      console.log("\n4️⃣ Menambahkan transaksi demo...");
      
      const today = new Date();
      const demoTransactions = [];
      
      // Generate 10 transaksi untuk hari ini
      for (let i = 0; i < 10; i++) {
        const total = Math.floor(Math.random() * 100000) + 20000;
        const metode = ["tunai", "qris", "transfer"][Math.floor(Math.random() * 3)];
        
        demoTransactions.push({
          total: total,
          metode_bayar: metode,
          status: "paid",
          created_at: new Date(today.getTime() - Math.random() * 12 * 60 * 60 * 1000).toISOString(),
        });
      }

      const { error: transInsertError } = await supabase
        .from("transactions")
        .insert(demoTransactions);

      if (transInsertError) {
        console.error("❌ Error insert transactions:", transInsertError.message);
        return;
      }

      console.log("✅ Transaksi demo berhasil ditambahkan!");
    } else {
      console.log("ℹ️  Transaksi sudah ada, skip insert demo");
    }

    console.log("\n✨ Setup database selesai!");
    console.log("🌐 Silakan refresh aplikasi di browser\n");

  } catch (error) {
    console.error("❌ Error:", error.message);
  }
}

setupDatabase();
