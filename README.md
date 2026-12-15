# Catat

Dashboard pengeluaran pribadi. Data transaksi diambil otomatis dari email (Byond by BSI dan Flip), lalu ditampilkan sebagai laporan harian, mingguan, dan bulanan.

Proyek portofolio. Semua layanan memakai paket gratis.

## Teknologi

- Next.js (App Router) + TypeScript
- Tailwind CSS
- Supabase (database + login)
- Google Apps Script (membaca email Gmail)
- Vercel (hosting di `*.vercel.app`)

## Struktur folder

```
src/
  app/              halaman dan API (App Router)
  lib/supabase/     klien Supabase (browser dan server)
  proxy.ts          cek login di setiap halaman
supabase/migrations/  skema database (SQL)
.claude/skills/     skill untuk Claude Code saat mengembangkan proyek
.env.example        contoh variabel lingkungan
```

Folder lain (komponen, parser email, Apps Script) ditambahkan di langkah berikutnya.

## Menjalankan di komputer sendiri

Butuh Node.js 20 atau lebih baru.

```bash
npm install
cp .env.example .env.local   # lalu isi nilai Supabase
npm run dev
```

Buka http://localhost:3000.

## Setup Supabase (sekali saja)

1. **Database**: buka Supabase > SQL Editor, tempel isi `supabase/migrations/20261215000000_skema_awal.sql`, lalu Run.
2. **Alamat situs**: Authentication > URL Configuration. Site URL = alamat situs (sementara `http://localhost:3000`), lalu tambahkan `http://localhost:3000/auth/confirm` (dan nanti alamat Vercel) di Redirect URLs.
3. **Email login**: Authentication > Emails > Magic Link. Ganti tautan di template menjadi:
   `{{ .SiteURL }}/auth/confirm?token_hash={{ .TokenHash }}&type=email`
   Supaya tautan tetap jalan walau dibuka dari aplikasi Gmail di HP.

Isi database: `kategori` (6 bawaan + buatan sendiri), `transaksi` (BSI/Flip/manual, Flip otomatis +Rp300 di `biaya_admin`), `merchant_ingatan`, dan `ingest_token` (token Apps Script, disimpan sebagai hash). Semua tabel memakai RLS.

## Rencana

1. Setup repo (langkah ini)
2. Database dan login
3. Apps Script dan parser email
4. Dashboard
5. AI kategori dan ringkasan, lalu deploy
