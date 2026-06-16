import { createClient } from '@supabase/supabase-js';
import 'dotenv/config';

console.log('🔍 Testing Supabase Connection...\n');
console.log('SUPABASE_URL:', process.env.SUPABASE_URL);
console.log('SUPABASE_ANON_KEY:', process.env.SUPABASE_ANON_KEY ? '✓ Set' : '✗ Not set');
console.log('SUPABASE_SERVICE_ROLE_KEY:', process.env.SUPABASE_SERVICE_ROLE_KEY ? '✓ Set' : '✗ Not set');
console.log('');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

async function testConnection() {
  try {
    // Test 1: Check auth users
    console.log('📝 Test 1: Checking auth users...');
    const { data: { users }, error: authError } = await supabase.auth.admin.listUsers();
    
    if (authError) {
      console.error('❌ Auth Error:', authError.message);
      return;
    }
    
    console.log(`✅ Found ${users.length} user(s) in auth.users`);
    users.forEach(user => {
      console.log(`   - ${user.email} (${user.id})`);
    });
    console.log('');

    // Test 2: Check profiles table
    console.log('📝 Test 2: Checking profiles table...');
    const { data: profiles, error: profileError } = await supabase
      .from('profiles')
      .select('*');
    
    if (profileError) {
      console.error('❌ Profile Error:', profileError.message);
      return;
    }
    
    console.log(`✅ Found ${profiles.length} profile(s) in profiles table`);
    profiles.forEach(profile => {
      console.log(`   - ${profile.email} (role: ${profile.role})`);
    });
    console.log('');

    // Test 3: Match users with profiles
    console.log('📝 Test 3: Matching users with profiles...');
    for (const user of users) {
      const profile = profiles.find(p => p.id === user.id);
      if (profile) {
        console.log(`✅ ${user.email} has profile (role: ${profile.role})`);
      } else {
        console.log(`❌ ${user.email} MISSING PROFILE!`);
      }
    }

    console.log('\n✨ Connection test completed!');
  } catch (error) {
    console.error('❌ Unexpected error:', error.message);
  }
}

testConnection();
