"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import toast from "react-hot-toast";
import { useUser } from "@/app/providers";
import { isSupabaseConfigured } from "@/lib/supabase";

export default function LoginPage() {
  const router = useRouter();
  const { signIn } = useUser();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");

  const submit = async (event) => {
    event.preventDefault();
    try {
      const { error } = await signIn(email, password);
      if (error) throw error;
      router.push("/");
    } catch (error) {
      toast.error(error.message);
    }
  };

  return (
    <main className="login-page">
      <form className="login-card form-grid" onSubmit={submit}>
        <div className="brand">
          <span className="brand-mark">O</span>
          <span>OmzetAi</span>
        </div>
        <div>
          <h1>Masuk</h1>
          <p>Gunakan email dan password Supabase Auth.</p>
        </div>
        {!isSupabaseConfigured ? (
          <div className="notice">
            Supabase belum dikonfigurasi. Isi `.env.local` dari `.env.example` untuk login nyata.
          </div>
        ) : null}
        <input
          autoComplete="email"
          onChange={(event) => setEmail(event.target.value)}
          placeholder="Email"
          type="email"
          value={email}
        />
        <input
          autoComplete="current-password"
          onChange={(event) => setPassword(event.target.value)}
          placeholder="Password"
          type="password"
          value={password}
        />
        <button className="primary" disabled={!isSupabaseConfigured} type="submit">
          Login
        </button>
      </form>
    </main>
  );
}
