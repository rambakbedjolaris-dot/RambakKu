-- RambakKu — jalankan di Supabase SQL Editor (seluruh script sekaligus)
-- Project: https://supabase.com/dashboard → SQL → New query

-- =============================================================================
-- TABEL
-- =============================================================================

create table if not exists public.tb_setting (
  id uuid primary key default gen_random_uuid(),
  modal_awal numeric(15, 2) not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.tb_pasar (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  tipe text not null default 'pasar'
    check (tipe in ('pasar', 'catering', 'rumah')),
  created_at timestamptz not null default now()
);

create table if not exists public.tb_produk (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  harga numeric(15, 2) not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.tb_kategori_belanja (
  id uuid primary key default gen_random_uuid(),
  nama text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.tb_penjualan (
  id uuid primary key default gen_random_uuid(),
  tanggal date not null default (timezone('Asia/Jakarta', now()))::date,
  pasar_id uuid references public.tb_pasar (id) on delete set null,
  pasar_nama text,
  produk_nama text,
  jumlah numeric(12, 2) not null default 0,
  satuan text not null default 'Bungkus',
  harga_jual numeric(15, 2) not null default 0,
  total numeric(15, 2) not null default 0,
  cara_bayar text not null default 'Cash',
  status_bayar text not null default 'Lunas',
  keterangan text,
  created_at timestamptz not null default now()
);

create table if not exists public.tb_belanja (
  id uuid primary key default gen_random_uuid(),
  tanggal date not null default (timezone('Asia/Jakarta', now()))::date,
  kategori_id uuid references public.tb_kategori_belanja (id) on delete set null,
  kategori_nama text,
  nama_barang text not null,
  jumlah numeric(12, 2) not null default 0,
  satuan text not null default 'Kg',
  harga_satuan numeric(15, 2) not null default 0,
  total numeric(15, 2) not null default 0,
  dibayar_dari text not null default 'Kas Tunai',
  keterangan text,
  created_at timestamptz not null default now()
);

create index if not exists idx_penjualan_tanggal on public.tb_penjualan (tanggal desc);
create index if not exists idx_belanja_tanggal on public.tb_belanja (tanggal desc);

-- =============================================================================
-- DATA AWAL (kategori untuk laporan laba rugi)
-- =============================================================================

insert into public.tb_kategori_belanja (nama)
values
  ('Rambak Mentah'),
  ('Minyak Goreng'),
  ('Plastik Kemasan'),
  ('Label / Stiker'),
  ('Tali / Karet'),
  ('Upah Bungkus Rambak')
on conflict (nama) do nothing;

insert into public.tb_setting (modal_awal)
select 0
where not exists (select 1 from public.tb_setting limit 1);

-- =============================================================================
-- RLS — izinkan anon key (app tanpa login pengguna)
-- Untuk produksi publik, ganti dengan auth + policy per user.
-- =============================================================================

alter table public.tb_setting enable row level security;
alter table public.tb_pasar enable row level security;
alter table public.tb_produk enable row level security;
alter table public.tb_kategori_belanja enable row level security;
alter table public.tb_penjualan enable row level security;
alter table public.tb_belanja enable row level security;

drop policy if exists "rambakku_anon_all" on public.tb_setting;
drop policy if exists "rambakku_anon_all" on public.tb_pasar;
drop policy if exists "rambakku_anon_all" on public.tb_produk;
drop policy if exists "rambakku_anon_all" on public.tb_kategori_belanja;
drop policy if exists "rambakku_anon_all" on public.tb_penjualan;
drop policy if exists "rambakku_anon_all" on public.tb_belanja;

create policy "rambakku_anon_all" on public.tb_setting
  for all to anon, authenticated using (true) with check (true);

create policy "rambakku_anon_all" on public.tb_pasar
  for all to anon, authenticated using (true) with check (true);

create policy "rambakku_anon_all" on public.tb_produk
  for all to anon, authenticated using (true) with check (true);

create policy "rambakku_anon_all" on public.tb_kategori_belanja
  for all to anon, authenticated using (true) with check (true);

create policy "rambakku_anon_all" on public.tb_penjualan
  for all to anon, authenticated using (true) with check (true);

create policy "rambakku_anon_all" on public.tb_belanja
  for all to anon, authenticated using (true) with check (true);

-- Hak akses API (PostgREST)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to anon, authenticated;
alter default privileges in schema public
  grant select, insert, update, delete on tables to anon, authenticated;