#!/usr/bin/env node

/**
 * Script untuk test API dan database
 */

import { createClient } from "@supabase/supabase-js";
import { readFileSync } from "fs";
import { fileURLToPath } from "url";
import { dirname, join } from "path";

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// Load environment variables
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

const supabase = createClient(supabaseUrl, supabaseAnonKey);

async function testAPI() {
  console.log("🧪 Testing Database & API...\n");

  try {
    // 1. Test products
    console.log("1️⃣ Testing products table...");
    const { data: products, error: prodError } = await supabase
      .from("products")
      .select("*");
    
    if (prodError) {
      console.error("❌ Error:", prodError.message);
    } else {
      console.log(`✅ Products: ${products.length} items`);
      console.log(`   Sample: ${products[0]?.nama} - Rp ${products[0]?.harga}\n`);
    }

    // 2. Test transactions
    console.log("2️⃣ Testing transactions table...");
    const { data: transactions, error: transError } = await supabase
      .from("transactions")
      .select("*");
    
    if (transError) {
      console.error("❌ Error:", transError.message);
    } else {
      console.log(`✅ Transactions: ${transactions.length} items`);
      const total = transactions.reduce((sum, t) => sum + Number(t.total), 0);
      console.log(`   Total omset: Rp ${total.toLocaleString("id-ID")}\n`);
    }

    // 3. Test business_summary view
    console.log("3️⃣ Testing business_summary view...");
    const { data: summary, error: summaryError } = await supabase
      .from("business_summary")
      .select("*")
      .single();
    
    if (summaryError) {
      console.error("❌ Error:", summaryError.message);
      console.log("\n⚠️  View business_summary mungkin belum dibuat atau ada error.");
      console.log("   Silakan jalankan SQL di supabase/schema.sql di Supabase Dashboard\n");
    } else {
      console.log("✅ Business Summary:");
      console.log(`   Omset hari ini: Rp ${Number(summary.omset_hari_ini).toLocaleString("id-ID")}`);
      console.log(`   Transaksi hari ini: ${summary.transaksi_hari_ini}`);
      console.log(`   Rata-rata: Rp ${Number(summary.rata_rata_transaksi).toLocaleString("id-ID")}`);
      console.log(`   Metode terbanyak: ${summary.metode_bayar_terbanyak || "N/A"}`);
      console.log(`   Produk terlaris: ${summary.produk_terlaris?.length || 0} items`);
      console.log(`   Stok rendah: ${summary.stok_rendah?.length || 0} items\n`);
    }

    // 4. Test transaksi hari ini
    console.log("4️⃣ Testing today's transactions...");
    const today = new Date().toISOString().split("T")[0];
    const { data: todayTrans, error: todayError } = await supabase
      .from("transactions")
      .select("*")
      .gte("created_at", `${today}T00:00:00`)
      .lte("created_at", `${today}T23:59:59`)
      .eq("status", "paid");
    
    if (todayError) {
      console.error("❌ Error:", todayError.message);
    } else {
      console.log(`✅ Today's transactions: ${todayTrans.length} items`);
      const todayTotal = todayTrans.reduce((sum, t) => sum + Number(t.total), 0);
      console.log(`   Total: Rp ${todayTotal.toLocaleString("id-ID")}\n`);
    }

    console.log("✨ Test selesai!\n");

  } catch (error) {
    console.error("❌ Error:", error.message);
  }
}

testAPI();
