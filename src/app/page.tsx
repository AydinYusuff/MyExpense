import { Suspense } from "react";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export default function Home() {
  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-2 bg-mint p-6 text-center">
      <h1 className="text-3xl font-semibold tracking-tight text-brand">Catat</h1>
      <p className="text-muted">Dashboard pengeluaran. Sedang dibangun.</p>
      <Suspense>
        <Akun />
      </Suspense>
    </main>
  );
}

async function Akun() {
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  const email = data?.claims.email;

  async function keluar() {
    "use server";
    const supabase = await createClient();
    await supabase.auth.signOut();
    redirect("/login");
  }

  return (
    <form action={keluar} className="mt-4 space-y-2 text-sm">
      {email && <p className="text-muted">Masuk sebagai {email}</p>}
      <button type="submit" className="rounded-2xl border border-line px-4 py-2 font-medium">
        Keluar
      </button>
    </form>
  );
}
