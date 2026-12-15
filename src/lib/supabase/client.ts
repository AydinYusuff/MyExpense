import { createBrowserClient } from "@supabase/ssr";

// Klien Supabase untuk komponen yang jalan di browser ("use client").
export function createClient() {
  return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY!,
  );
}
