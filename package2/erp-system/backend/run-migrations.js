import { createClient } from '@supabase/supabase-js';
import 'dotenv/config';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY,
  {
    auth: {
      autoRefreshToken: false,
      persistSession: false
    }
  }
);

async function runMigrations() {
  console.log('🚀 Starting database migrations...\n');
  
  const migrationsDir = path.join(__dirname, '..', 'supabase', 'migrations');
  const files = fs.readdirSync(migrationsDir)
    .filter(f => f.endsWith('.sql') && !f.includes('ALTERNATIVE'))
    .sort();

  console.log(`Found ${files.length} migration file(s):\n`);
  files.forEach((file, i) => console.log(`  ${i + 1}. ${file}`));
  console.log('');

  for (const file of files) {
    console.log(`📝 Running: ${file}...`);
    const sql = fs.readFileSync(path.join(migrationsDir, file), 'utf8');
    
    try {
      // Use Supabase REST API to execute SQL
      const response = await fetch(`${process.env.SUPABASE_URL}/rest/v1/rpc/exec_sql`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'apikey': process.env.SUPABASE_SERVICE_ROLE_KEY,
          'Authorization': `Bearer ${process.env.SUPABASE_SERVICE_ROLE_KEY}`
        },
        body: JSON.stringify({ query: sql })
      });

      if (!response.ok) {
        // If exec_sql doesn't exist, we need to tell user to run manually
        console.log(`⚠️  Cannot execute SQL via API (this is normal)`);
        console.log(`   Please run this migration manually in Supabase SQL Editor:\n`);
        console.log(`   File: supabase/migrations/${file}\n`);
        continue;
      }

      console.log(`✅ ${file} completed\n`);
    } catch (error) {
      console.log(`⚠️  ${file} - Need manual execution`);
      console.log(`   Error: ${error.message}\n`);
    }
  }

  console.log('\n📋 MANUAL STEPS REQUIRED:');
  console.log('Since Supabase JS client cannot execute raw SQL directly,');
  console.log('please run the migration files manually:\n');
  console.log('1. Open Supabase Dashboard → SQL Editor');
  console.log('2. Run each file in order from: supabase/migrations/\n');
  
  files.forEach((file, i) => {
    console.log(`   ${i + 1}. ${file}`);
  });
  
  console.log('\n💡 TIP: You can copy-paste the SQL content from each file.');
}

runMigrations().catch(console.error);
