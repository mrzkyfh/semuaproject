"use client";

import { createContext, useContext, useEffect, useMemo, useState } from "react";
import { Toaster } from "react-hot-toast";
import { supabase } from "@/lib/supabase";

const AuthContext = createContext({
  user: null,
  loading: true,
  signIn: async () => {},
  signOut: async () => {},
});

export function Providers({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!supabase) {
      setLoading(false);
      return undefined;
    }

    supabase.auth.getUser().then(({ data }) => {
      setUser(data.user ?? null);
      setLoading(false);
    });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null);
      setLoading(false);
    });

    return () => subscription.unsubscribe();
  }, []);

  const value = useMemo(
    () => ({
      user,
      loading,
      signIn: async (email, password) => {
        if (!supabase) throw new Error("Supabase belum dikonfigurasi.");
        const result = await supabase.auth.signInWithPassword({ email, password });
        if (!result.error) {
          document.cookie = "kasirpos_session=1; path=/; max-age=86400; SameSite=Lax";
        }
        return result;
      },
      signOut: async () => {
        document.cookie = "kasirpos_session=; path=/; max-age=0; SameSite=Lax";
        if (supabase) await supabase.auth.signOut();
      },
    }),
    [loading, user]
  );

  return (
    <AuthContext.Provider value={value}>
      {children}
      <Toaster position="top-right" />
    </AuthContext.Provider>
  );
}

export const useUser = () => useContext(AuthContext);
