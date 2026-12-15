"use server";

import { headers } from "next/headers";
import { createClient } from "@/lib/supabase/server";

export type LoginState = { status: "idle" | "terkirim" | "gagal"; pesan?: string };

export async function kirimTautan(_prev: LoginState, formData: FormData): Promise<LoginState> {
  const email = String(formData.get("email") ?? "").trim();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return { status: "gagal", pesan: "Format email belum benar." };
  }

  const origin = (await headers()).get("origin");
  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithOtp({
    email,
    // Alamat ini harus terdaftar di Supabase > Authentication > URL Configuration.
    options: { emailRedirectTo: `${origin}/auth/confirm` },
  });

  if (error) {
    return {
      status: "gagal",
      pesan: error.status === 429 ? "Terlalu sering. Coba lagi beberapa menit lagi." : "Tautan gagal dikirim. Coba lagi.",
    };
  }
  return { status: "terkirim", pesan: email };
}
