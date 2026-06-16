import { createClient } from '@supabase/supabase-js'
import dotenv from 'dotenv'

dotenv.config({ path: './backend/.env' })

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
)

async function checkProfiles() {
  console.log('Checking profiles table...')
  const { data, error } = await supabase.from('profiles').select('*').limit(5)
  
  if (error) {
    console.error('Error fetching profiles:', error)
  } else {
    console.log('Sample profiles:', data)
    console.log('Total profiles fetched:', data.length)
  }

  const { data: authUsers, error: authError } = await supabase.auth.admin.listUsers()
  if (authError) {
    console.error('Error fetching auth users:', authError)
  } else {
    console.log('Total auth users:', authUsers.users.length)
    // console.log('Auth users sample:', authUsers.users.map(u => ({ id: u.id, email: u.email })))
  }
}

checkProfiles()
