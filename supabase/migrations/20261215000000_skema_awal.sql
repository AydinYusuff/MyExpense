-- Skema awal Catat: kategori, transaksi, ingatan merchant, token Apps Script.
-- Pengguna = tabel bawaan auth.users (dibuat otomatis oleh Supabase Auth).
-- Semua tabel pakai RLS: setiap pengguna hanya bisa melihat dan mengubah datanya sendiri.

create schema if not exists private;
revoke all on schema private from public;

-- ---------------------------------------------------------------------------
-- Kategori. user_id null = kategori bawaan (dipakai semua pengguna, hanya baca).
-- ---------------------------------------------------------------------------
create table public.kategori (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users (id) on delete cascade,
  nama text not null check (char_length(nama) between 1 and 40),
  ikon text not null default 'tag', -- nama ikon Phosphor
  urutan smallint not null default 100,
  unique nulls not distinct (user_id, nama)
);

insert into public.kategori (nama, ikon, urutan) values
  ('Makan & minum', 'fork-knife', 1),
  ('Saldo GoPay', 'wallet', 2),
  ('Tagihan', 'receipt', 3),
  ('Belanja', 'shopping-bag', 4),
  ('Transportasi', 'motorcycle', 5),
  ('Lainnya', 'dots-three', 99);

-- ---------------------------------------------------------------------------
-- Transaksi. Nominal dalam rupiah (bilangan bulat, tanpa desimal).
-- biaya_admin terpisah; total = nominal + biaya_admin.
-- ---------------------------------------------------------------------------
create table public.transaksi (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  sumber text not null check (sumber in ('bsi', 'flip', 'manual')),
  jenis text not null default 'keluar' check (jenis in ('keluar', 'masuk', 'pindah')), -- pindah = antar rekening sendiri, tidak dihitung
  waktu timestamptz not null,
  merchant text not null check (char_length(merchant) <= 200),
  nominal bigint not null check (nominal > 0),
  biaya_admin bigint not null default 0 check (biaya_admin >= 0),
  total bigint generated always as (nominal + biaya_admin) stored,
  kategori_id bigint references public.kategori (id) on delete set null,
  catatan text check (char_length(catatan) <= 500),
  ref_email text, -- id pesan Gmail, mencegah email yang sama tercatat dua kali
  dibuat timestamptz not null default now(),
  unique (user_id, ref_email)
);

-- Laporan selalu difilter per pengguna dan rentang waktu.
create index transaksi_user_waktu_idx on public.transaksi (user_id, waktu desc);
create index transaksi_kategori_idx on public.transaksi (kategori_id);

-- Aturan bisnis: setiap transaksi Flip kena biaya admin Rp300.
create function private.flip_biaya_admin() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.sumber = 'flip' and new.biaya_admin = 0 then
    new.biaya_admin := 300;
  end if;
  return new;
end;
$$;

create trigger transaksi_flip_biaya_admin
  before insert on public.transaksi
  for each row execute function private.flip_biaya_admin();

-- ---------------------------------------------------------------------------
-- Ingatan merchant: merchant yang pernah dikategorikan, dipakai ulang otomatis.
-- merchant_kunci = nama merchant yang sudah dinormalkan (huruf kecil, spasi rapi).
-- ---------------------------------------------------------------------------
create table public.merchant_ingatan (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  merchant_kunci text not null check (char_length(merchant_kunci) between 1 and 200),
  kategori_id bigint not null references public.kategori (id) on delete cascade,
  diperbarui timestamptz not null default now(),
  primary key (user_id, merchant_kunci)
);

create index merchant_ingatan_kategori_idx on public.merchant_ingatan (kategori_id);

-- ---------------------------------------------------------------------------
-- Token untuk Google Apps Script. Satu token aktif per pengguna.
-- Yang disimpan hanya hash SHA-256; token asli ditampilkan sekali saat dibuat.
-- ---------------------------------------------------------------------------
create table public.ingest_token (
  user_id uuid primary key references auth.users (id) on delete cascade,
  token_hash text not null unique,
  dibuat timestamptz not null default now(),
  terakhir_dipakai timestamptz
);

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
alter table public.kategori enable row level security;
alter table public.transaksi enable row level security;
alter table public.merchant_ingatan enable row level security;
alter table public.ingest_token enable row level security;

-- Kategori milik sendiri atau bawaan (RLS kategori ikut berlaku di sini).
create function private.kategori_boleh(p_kategori_id bigint) returns boolean
language sql stable set search_path = '' as $$
  select exists (
    select 1 from public.kategori k
    where k.id = p_kategori_id
      and (k.user_id is null or k.user_id = (select auth.uid()))
  );
$$;
grant usage on schema private to authenticated;
revoke all on function private.kategori_boleh(bigint) from public;
grant execute on function private.kategori_boleh(bigint) to authenticated;

create policy "kategori: lihat bawaan dan milik sendiri" on public.kategori
  for select to authenticated
  using (user_id is null or user_id = (select auth.uid()));
create policy "kategori: tambah milik sendiri" on public.kategori
  for insert to authenticated
  with check (user_id = (select auth.uid()));
create policy "kategori: ubah milik sendiri" on public.kategori
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy "kategori: hapus milik sendiri" on public.kategori
  for delete to authenticated
  using (user_id = (select auth.uid()));

create policy "transaksi: lihat milik sendiri" on public.transaksi
  for select to authenticated
  using (user_id = (select auth.uid()));
create policy "transaksi: tambah milik sendiri" on public.transaksi
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and (kategori_id is null or private.kategori_boleh(kategori_id))
  );
create policy "transaksi: ubah milik sendiri" on public.transaksi
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and (kategori_id is null or private.kategori_boleh(kategori_id))
  );
create policy "transaksi: hapus milik sendiri" on public.transaksi
  for delete to authenticated
  using (user_id = (select auth.uid()));

create policy "merchant: lihat milik sendiri" on public.merchant_ingatan
  for select to authenticated
  using (user_id = (select auth.uid()));
create policy "merchant: tambah milik sendiri" on public.merchant_ingatan
  for insert to authenticated
  with check (user_id = (select auth.uid()) and private.kategori_boleh(kategori_id));
create policy "merchant: ubah milik sendiri" on public.merchant_ingatan
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and private.kategori_boleh(kategori_id));
create policy "merchant: hapus milik sendiri" on public.merchant_ingatan
  for delete to authenticated
  using (user_id = (select auth.uid()));

-- Token hanya bisa dilihat (tanpa hash); dibuat lewat fungsi di bawah.
create policy "token: lihat milik sendiri" on public.ingest_token
  for select to authenticated
  using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------------
-- Hak akses API. Pengunjung tanpa login (anon) tidak dapat akses tabel apa pun.
-- ---------------------------------------------------------------------------
revoke all on public.kategori, public.transaksi, public.merchant_ingatan, public.ingest_token from anon, authenticated;
grant select, insert, update, delete on public.kategori, public.transaksi, public.merchant_ingatan to authenticated;
grant select (user_id, dibuat, terakhir_dipakai) on public.ingest_token to authenticated;

-- ---------------------------------------------------------------------------
-- Fungsi token
-- ---------------------------------------------------------------------------

-- Buat (atau ganti) token Apps Script milik pengguna yang login.
-- Token lama otomatis tidak berlaku. Hasilnya hanya muncul sekali.
create function public.buat_token_ingest() returns text
language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := (select auth.uid());
  v_token text;
begin
  if v_user is null then
    raise exception 'harus login' using errcode = '42501';
  end if;

  v_token := 'ctt_' || encode(extensions.gen_random_bytes(32), 'hex');

  insert into public.ingest_token (user_id, token_hash)
  values (v_user, encode(extensions.digest(v_token, 'sha256'), 'hex'))
  on conflict (user_id) do update
    set token_hash = excluded.token_hash, dibuat = now(), terakhir_dipakai = null;

  return v_token;
end;
$$;
revoke all on function public.buat_token_ingest() from public, anon;
grant execute on function public.buat_token_ingest() to authenticated;

-- Cari pemilik token. Dipakai fungsi impor email di tahap berikutnya.
-- Ada di skema private, jadi tidak bisa dipanggil langsung lewat API.
create function private.user_dari_token(p_token text) returns uuid
language sql security definer set search_path = '' as $$
  update public.ingest_token
     set terakhir_dipakai = now()
   where token_hash = encode(extensions.digest(p_token, 'sha256'), 'hex')
  returning user_id;
$$;
revoke all on function private.user_dari_token(text) from public, anon, authenticated;
