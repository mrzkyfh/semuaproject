#!/usr/bin/env node

/**
 * Script untuk test Reports API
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

async function testReports() {
  console.log("🧪 Testing Reports API...\n");

  try {
    // Test today's transactions
    const today = new Date();
    const startDate = new Date(today.setHours(0, 0, 0, 0));
    const endDate = new Date(today.setHours(23, 59, 59, 999));

    console.log("1️⃣ Testing today's transactions...");
    const { data: transactions, error: transError } = await supabase
      .from("transactions")
      .select("*")
      .gte("created_at", startDate.toISOString())
      .lte("created_at", endDate.toISOString())
      .eq("status", "paid");
    
    if (transError) {
      console.error("❌ Error:", transError.message);
      return;
    }

    console.log(`✅ Found ${transactions.length} transactions today`);
    const totalOmset = transactions.reduce((sum, t) => sum + Number(t.total), 0);
    console.log(`   Total omset: Rp ${totalOmset.toLocaleString("id-ID")}\n`);

    // Test transaction items
    console.log("2️⃣ Testing transaction items...");
    const ids = transactions.map(t => t.id);
    
    if (ids.length > 0) {
      const { data: items, error: itemsError } = await supabase
        .from("transaction_items")
        .select(`
          qty,
          subtotal,
          product_id,
          products (nama)
        `)
        .in("transaction_id", ids);

      if (itemsError) {
        console.error("❌ Error:", itemsError.message);
        return;
      }

      console.log(`✅ Found ${items.length} transaction items`);
      
      // Group by product
      const productStats = {};
      items.forEach((item) => {
        const productName = item.products?.nama || "Unknown";
        if (!productStats[productName]) {
          productStats[productName] = { nama: productName, qty: 0, total: 0 };
        }
        productStats[productName].qty += item.qty;
        productStats[productName].total += Number(item.subtotal);
      });

      const produkTerlaris = Object.values(productStats)
        .sort((a, b) => b.qty - a.qty)
        .slice(0, 5);

      console.log("\n📊 Top 5 Produk Terlaris:");
      produkTerlaris.forEach((p, i) => {
        console.log(`   ${i + 1}. ${p.nama} - ${p.qty} qty - Rp ${p.total.toLocaleString("id-ID")}`);
      });
    } else {
      console.log("⚠️  No transactions today");
    }

    console.log("\n✨ Test selesai!\n");

  } catch (error) {
    console.error("❌ Error:", error.message);
  }
}

testReports();
