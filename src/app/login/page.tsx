import type { Metadata } from "next";
import { Suspense } from "react";
import { LoginForm } from "./form";

export const metadata: Metadata = { title: "Masuk · Catat" };

export default function LoginPage({ searchParams }: PageProps<"/login">) {
  return (
    <main className="flex flex-1 items-center justify-center bg-mint px-5 py-10">
      <div className="w-full max-w-sm space-y-6">
        <div className="space-y-1 text-center">
          <h1 className="text-3xl font-semibold tracking-tight text-brand">Catat</h1>
          <p className="text-sm text-muted">Pengeluaran dari email transaksi kamu.</p>
        </div>
        <div className="rounded-3xl bg-card p-6">
          <Suspense>
            <GagalMasuk searchParams={searchParams} />
          </Suspense>
          <LoginForm />
        </div>
      </div>
    </main>
  );
}

async function GagalMasuk({ searchParams }: Pick<PageProps<"/login">, "searchParams">) {
  const { error } = await searchParams;
  if (!error) return null;
  return (
    <p className="mb-4 text-sm text-danger">Tautan sudah kedaluwarsa atau tidak valid. Minta tautan baru.</p>
  );
}
