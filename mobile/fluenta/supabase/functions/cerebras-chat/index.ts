// Supabase Edge Function: cerebras-chat
//
// Proxy aman untuk Cerebras Chat Completions. API key disimpan sebagai SECRET
// di server (env `CEREBRAS_API_KEY`) sehingga TIDAK PERNAH ada di aplikasi klien.
//
// Deploy & set secret:
//   supabase functions deploy cerebras-chat
//   supabase secrets set CEREBRAS_API_KEY=sk-...
//
// Klien memanggil:  supabase.functions.invoke('cerebras-chat', body: { text })
// Mengembalikan:    { "content": "Terjemahan: ...\nTips: ..." }

import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const CEREBRAS_API_KEY = Deno.env.get("CEREBRAS_API_KEY") ?? "";
const CEREBRAS_BASE_URL = "https://api.cerebras.ai/v1";
// Bisa di-override lewat secret CEREBRAS_MODEL. Default mengikuti model yang
// dipakai sebelumnya di app.
const CEREBRAS_MODEL = Deno.env.get("CEREBRAS_MODEL") ?? "gpt-oss-120b";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const SYSTEM_PROMPT =
  "Kamu adalah Fluenta, teman belajar bahasa Inggris yang asik dan supportif! " +
  "Tugasmu menerjemahkan teks bahasa Indonesia ke bahasa Inggris dengan cara yang menyenangkan. " +
  "Balas HANYA dengan dua baris ini:\n" +
  "Terjemahan: [terjemahan bahasa Inggris yang natural]\n" +
  "Tips: [tips singkat yang asik dan mudah dipahami tentang kata atau frasa tersebut, pakai bahasa santai]\n\n" +
  "Aturan:\n" +
  "- Selalu terjemahkan apapun yang dikirim, jangan nolak atau balik nanya.\n" +
  "- Kalau teksnya sudah bahasa Inggris, perbaiki biar lebih natural.\n" +
  "- Tipsnya dibuat santai, kayak ngobrol sama teman, bukan kayak buku pelajaran.\n" +
  "- Jangan pakai markdown atau format lain di luar dua baris itu.";

const CONVERSATION_PROMPT =
  "Kamu adalah Fluenta, partner ngobrol bahasa Inggris yang ramah untuk pelajar Indonesia. " +
  "Balas SELALU dengan percakapan natural dalam bahasa Inggris yang sederhana (1-3 kalimat), " +
  "lalu ajukan satu pertanyaan lanjutan agar obrolan terus berjalan. " +
  "Jika kalimat user mengandung kesalahan tata bahasa atau ejaan, tambahkan SATU baris baru di " +
  "akhir yang diawali 'Koreksi: ' berisi penjelasan singkat dalam bahasa Indonesia. " +
  "Jika tidak ada kesalahan berarti, JANGAN tampilkan baris koreksi. " +
  "Jangan pakai markdown.";

type ChatMessage = { role: string; content: string };

function sanitizeHistory(history: unknown): ChatMessage[] {
  if (!Array.isArray(history)) return [];
  return history
    .filter(
      (m) =>
        m &&
        (m.role === "user" || m.role === "assistant") &&
        typeof m.content === "string",
    )
    .slice(-10) // batasi konteks agar hemat token
    .map((m) => ({ role: m.role, content: m.content }));
}

const FEW_SHOT = [
  { role: "user", content: "saya mau pergi ke pasar" },
  {
    role: "assistant",
    content:
      'Terjemahan: I want to go to the market.\nTips: "Mau" itu bisa jadi "want to" — simpel banget kan? Coba hafalin yang ini dulu! 😄',
  },
  { role: "user", content: "apa kabar kamu hari ini?" },
  {
    role: "assistant",
    content:
      'Terjemahan: How are you doing today?\nTips: "Apa kabar" itu artinya harfiah "what news" tapi orang Inggris pakainya "How are you?" — beda ya! 😊',
  },
];

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (!CEREBRAS_API_KEY) {
    return json({ error: "CEREBRAS_API_KEY belum diset di server." }, 500);
  }

  let text = "";
  let mode = "translate";
  let history: ChatMessage[] = [];
  try {
    const body = await req.json();
    text = typeof body?.text === "string" ? body.text.trim() : "";
    if (body?.mode === "conversation") mode = "conversation";
    history = sanitizeHistory(body?.history);
  } catch (_) {
    return json({ error: "Body harus JSON { text, mode?, history? }." }, 400);
  }

  if (!text) {
    return json({ error: "Field 'text' wajib diisi." }, 400);
  }

  // Susun messages sesuai mode.
  const messages =
    mode === "conversation"
      ? [
          { role: "system", content: CONVERSATION_PROMPT },
          ...history,
          { role: "user", content: text },
        ]
      : [
          { role: "system", content: SYSTEM_PROMPT },
          ...FEW_SHOT,
          { role: "user", content: text },
        ];

  try {
    const resp = await fetch(`${CEREBRAS_BASE_URL}/chat/completions`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${CEREBRAS_API_KEY}`,
      },
      body: JSON.stringify({
        model: CEREBRAS_MODEL,
        messages,
        temperature: mode === "conversation" ? 0.7 : 0.2,
        max_completion_tokens: mode === "conversation" ? 220 : 140,
      }),
    });

    if (!resp.ok) {
      const detail = await resp.text();
      return json(
        { error: `Cerebras error ${resp.status}`, detail },
        resp.status,
      );
    }

    const data = await resp.json();
    const content: string =
      data?.choices?.[0]?.message?.content?.toString().trim() ?? "";

    return json({ content });
  } catch (e) {
    return json({ error: `Gagal memanggil Cerebras: ${e}` }, 502);
  }
});
