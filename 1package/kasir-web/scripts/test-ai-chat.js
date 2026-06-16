#!/usr/bin/env node

/**
 * Test script untuk AI Chat endpoint
 * Usage: node scripts/test-ai-chat.js
 */

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'https://omzetai-backend.mrzkyfh.workers.dev';

async function testAIChat() {
  console.log('🧪 Testing AI Chat Endpoint...\n');
  console.log(`API URL: ${API_URL}\n`);

  const testMessages = [
    'Bagaimana performa penjualan saya?',
    'Produk apa yang paling laris?',
    'Stok apa yang perlu saya perhatikan?',
    'Bagaimana cara meningkatkan omset?',
  ];

  for (const message of testMessages) {
    console.log(`📤 Sending: "${message}"`);
    
    try {
      const response = await fetch(`${API_URL}/api/ai-chat`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ message }),
      });

      console.log(`📊 Status: ${response.status} ${response.statusText}`);

      if (!response.ok) {
        const errorText = await response.text();
        console.error(`❌ Error: ${errorText}\n`);
        continue;
      }

      const data = await response.json();
      
      if (data.success && data.answer) {
        console.log(`✅ Success!`);
        console.log(`📝 Answer (first 200 chars):`);
        console.log(data.answer.substring(0, 200) + '...\n');
      } else {
        console.error(`❌ Invalid response format:`, data, '\n');
      }
    } catch (error) {
      console.error(`❌ Request failed:`, error.message, '\n');
    }
  }

  console.log('✅ Test completed!');
}

testAIChat().catch(console.error);
