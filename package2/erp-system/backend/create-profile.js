import { createClient } from '@supabase/supabase-js';
import 'dotenv/config';

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

async function createProfile() {
  console.log('🔍 Mengecek users di auth...\n');
  
  // Get all users from auth
  const { data: { users }, error: authError } = await supabase.auth.admin.listUsers();
  
  if (authError) {
    console.error('❌ Error mengambil users:', authError.message);
    return;
  }

  if (users.length === 0) {
    console.log('⚠️  Tidak ada user di auth.users');
    console.log('Silakan buat user terlebih dahulu di Supabase Dashboard → Authentication → Users');
    return;
  }

  console.log(`✅ Ditemukan ${users.length} user(s):\n`);
  users.forEach((user, index) => {
    console.log(`${index + 1}. Email: ${user.email}`);
    console.log(`   ID: ${user.id}`);
    console.log(`   Created: ${new Date(user.created_at).toLocaleString('id-ID')}\n`);
  });

  // Check existing profiles
  const { data: profiles, error: profileError } = await supabase
    .from('profiles')
    .select('*');

  if (profileError) {
    console.error('❌ Error mengambil profiles:', profileError.message);
    return;
  }

  console.log(`📋 Profile yang sudah ada: ${profiles.length}\n`);

  // Create profiles for users that don't have one
  for (const user of users) {
    const existingProfile = profiles.find(p => p.id === user.id);
    
    if (existingProfile) {
      console.log(`✓ Profile sudah ada untuk ${user.email} (role: ${existingProfile.role})`);
      continue;
    }

    console.log(`➕ Membuat profile untuk ${user.email}...`);
    
    const { data, error } = await supabase
      .from('profiles')
      .insert({
        id: user.id,
        email: user.email,
        full_name: user.email.split('@')[0], // Use email prefix as name
        role: 'owner', // Default role
        nik: null,
        phone: null,
        address: null,
        photo_url: null
      })
      .select()
      .single();

    if (error) {
      console.error(`❌ Error membuat profile untuk ${user.email}:`, error.message);
    } else {
      console.log(`✅ Profile berhasil dibuat untuk ${user.email} dengan role: ${data.role}`);
    }
  }

  console.log('\n✨ Selesai! Silakan coba login kembali.');
}

createProfile().catch(console.error);
