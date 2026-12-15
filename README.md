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

## Rencana

1. Setup repo (langkah ini)
2. Database dan login
3. Apps Script dan parser email
4. Dashboard
5. AI kategori dan ringkasan, lalu deploy
