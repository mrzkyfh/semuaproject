#!/usr/bin/env node

/**
 * Script untuk menambahkan data demo ke database
 * Jalankan dengan: node scripts/add-demo-data.js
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

async function addDemoData() {
  console.log("🚀 Menambahkan data demo...\n");

  try {
    // 1. Tambah produk
    console.log("1️⃣ Menambahkan produk...");
    
    const demoProducts = [
      { nama: "Kopi Americano", harga: 25000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
      { nama: "Kopi Latte", harga: 30000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
      { nama: "Cappuccino", harga: 28000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
      { nama: "Espresso", harga: 20000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
      { nama: "Mocha", harga: 32000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
      { nama: "Teh Tarik", harga: 18000, stok: 100, stok_minimum: 10, kategori: "Minuman" },
      { nama: "Jus Jeruk", harga: 22000, stok: 50, stok_minimum: 5, kategori: "Minuman" },
      { nama: "Croissant", harga: 15000, stok: 50, stok_minimum: 5, kategori: "Makanan" },
      { nama: "Sandwich", harga: 35000, stok: 30, stok_minimum: 5, kategori: "Makanan" },
      { nama: "Cake Slice", harga: 25000, stok: 20, stok_minimum: 3, kategori: "Makanan" },
      { nama: "Donut", harga: 12000, stok: 40, stok_minimum: 5, kategori: "Makanan" },
      { nama: "Muffin", harga: 18000, stok: 35, stok_minimum: 5, kategori: "Makanan" },
    ];

    const { data: insertedProducts, error: insertError } = await supabase
      .from("products")
      .insert(demoProducts)
      .select();

    if (insertError) {
      console.error("❌ Error insert products:", insertError.message);
      return;
    }

    console.log(`✅ ${insertedProducts.length} produk berhasil ditambahkan!\n`);

    // 2. Tambah transaksi dengan items
    console.log("2️⃣ Menambahkan transaksi...");
    
    const today = new Date();
    const productIds = insertedProducts.map(p => p.id);
    let totalTransactions = 0;

    // Generate transaksi untuk 7 hari terakhir
    for (let day = 0; day < 7; day++) {
      const transactionsPerDay = Math.floor(Math.random() * 5) + 5; // 5-10 transaksi per hari
      
      for (let i = 0; i < transactionsPerDay; i++) {
        // Random waktu dalam hari tersebut
        const transDate = new Date(today);
        transDate.setDate(transDate.getDate() - day);
        transDate.setHours(Math.floor(Math.random() * 12) + 8); // 8 AM - 8 PM
        transDate.setMinutes(Math.floor(Math.random() * 60));

        // Random items (1-4 items per transaksi)
        const numItems = Math.floor(Math.random() * 4) + 1;
        const selectedProducts = [];
        const usedIndices = new Set();
        
        while (selectedProducts.length < numItems) {
          const idx = Math.floor(Math.random() * insertedProducts.length);
          if (!usedIndices.has(idx)) {
            usedIndices.add(idx);
            selectedProducts.push(insertedProducts[idx]);
          }
        }

        // Hitung total
        let total = 0;
        const items = selectedProducts.map(product => {
          const qty = Math.floor(Math.random() * 3) + 1; // 1-3 qty
          const subtotal = product.harga * qty;
          total += subtotal;
          return {
            product_id: product.id,
            qty: qty,
            harga_satuan: product.harga,
            subtotal: subtotal
          };
        });

        // Insert transaksi
        const metode = ["tunai", "qris", "transfer"][Math.floor(Math.random() * 3)];
        const { data: transaction, error: transError } = await supabase
          .from("transactions")
          .insert({
            total: total,
            metode_bayar: metode,
            status: "paid",
            created_at: transDate.toISOString(),
          })
          .select()
          .single();

        if (transError) {
          console.error("❌ Error insert transaction:", transError.message);
          continue;
        }

        // Insert transaction items
        const itemsWithTransId = items.map(item => ({
          ...item,
          transaction_id: transaction.id
        }));

        const { error: itemsError } = await supabase
          .from("transaction_items")
          .insert(itemsWithTransId);

        if (itemsError) {
          console.error("❌ Error insert transaction items:", itemsError.message);
          continue;
        }

        totalTransactions++;
      }
    }

    console.log(`✅ ${totalTransactions} transaksi berhasil ditambahkan!\n`);

    console.log("✨ Data demo berhasil ditambahkan!");
    console.log("🌐 Silakan refresh aplikasi di browser\n");

  } catch (error) {
    console.error("❌ Error:", error.message);
  }
}

addDemoData();
