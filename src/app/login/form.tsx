"use client";

import { useActionState } from "react";
import { kirimTautan, type LoginState } from "./actions";

const awal: LoginState = { status: "idle" };

export function LoginForm() {
  const [state, action, pending] = useActionState(kirimTautan, awal);

  if (state.status === "terkirim") {
    return (
      <div className="space-y-2" aria-live="polite">
        <p className="font-semibold">Cek email kamu</p>
        <p className="text-sm text-muted">
          Tautan masuk sudah dikirim ke <span className="font-medium text-foreground">{state.pesan}</span>.
          Buka dari perangkat ini.
        </p>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-3">
      <label htmlFor="email" className="block text-sm font-medium">
        Email
      </label>
      <input
        id="email"
        name="email"
        type="email"
        inputMode="email"
        autoComplete="email"
        required
        placeholder="nama@gmail.com"
        className="w-full rounded-2xl border border-line bg-transparent px-4 py-3 text-base outline-none focus:border-brand"
      />
      {state.status === "gagal" && (
        <p className="text-sm text-danger" aria-live="polite">
          {state.pesan}
        </p>
      )}
      <button
        type="submit"
        disabled={pending}
        className="w-full rounded-2xl bg-brand px-4 py-3 font-semibold text-on-brand transition-opacity active:opacity-80 disabled:opacity-60"
      >
        {pending ? "Mengirim…" : "Kirim tautan masuk"}
      </button>
    </form>
  );
}
