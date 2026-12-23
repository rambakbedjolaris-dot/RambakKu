-- RambakKu — jalankan di Supabase SQL Editor (seluruh script sekaligus)
-- Project: https://supabase.com/dashboard → SQL → New query

-- =============================================================================
-- TABEL
-- =============================================================================

create table if not exists public.tb_setting (
  id uuid primary key default gen_random_uuid(),
  modal_awal numeric(15, 2) not null default 0,
  persediaan_bahan numeric(15, 2) not null default 0,
  peralatan_produksi numeric(15, 2) not null default 0,
  utang_usaha numeric(15, 2) not null default 0,
  prive_periode numeric(15, 2) not null default 0,
  created_at timestamptz not null default now()
);

-- Jika tb_setting sudah ada tanpa kolom neraca:
-- alter table public.tb_setting add column if not exists persediaan_bahan numeric(15, 2) not null default 0;
-- alter table public.tb_setting add column if not exists peralatan_produksi numeric(15, 2) not null default 0;
-- alter table public.tb_setting add column if not exists utang_usaha numeric(15, 2) not null default 0;
-- alter table public.tb_setting add column if not exists prive_periode numeric(15, 2) not null default 0;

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
  harga_jual numeric(15, 2) not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Migrasi dari skema lama (kolom harga) — aman dijalankan jika sudah pakai harga_jual:
-- alter table public.tb_produk rename column harga to harga_jual;
-- alter table public.tb_produk add column if not exists is_active boolean not null default true;

create table if not exists public.tb_kategori_belanja (
  id uuid primary key default gen_random_uuid(),
  nama text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.tb_bakul (
  id uuid primary key default gen_random_uuid(),
  pasar_id uuid references public.tb_pasar (id) on delete set null,
  pasar_nama text,
  nama text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_bakul_pasar on public.tb_bakul (pasar_id);

create table if not exists public.tb_penjualan (
  id uuid primary key default gen_random_uuid(),
  tanggal date not null default (timezone('Asia/Jakarta', now()))::date,
  pasar_id uuid references public.tb_pasar (id) on delete set null,
  pasar_nama text,
  bakul_id uuid references public.tb_bakul (id) on delete set null,
  bakul_nama text,
  produk_nama text,
  jumlah numeric(12, 2) not null default 0,
  satuan text not null default 'Bungkus',
  harga_jual numeric(15, 2) not null default 0,
  total numeric(15, 2) generated always as (jumlah * harga_jual) stored,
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
  total numeric(15, 2) generated always as (jumlah * harga_satuan) stored,
  dibayar_dari text not null default 'Kas Tunai',
  keterangan text,
  created_at timestamptz not null default now()
);

-- Jika tb_penjualan sudah ada tanpa kolom bakul:
-- alter table public.tb_penjualan add column if not exists bakul_id uuid references public.tb_bakul (id) on delete set null;
-- alter table public.tb_penjualan add column if not exists bakul_nama text;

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

insert into public.tb_produk (nama, harga_jual, is_active)
select 'Rambak Stik A', 3500, true
where not exists (select 1 from public.tb_produk where nama = 'Rambak Stik A');

insert into public.tb_produk (nama, harga_jual, is_active)
select 'Rambak Stik B', 7000, true
where not exists (select 1 from public.tb_produk where nama = 'Rambak Stik B');

-- =============================================================================
-- RLS — izinkan anon key (app tanpa login pengguna)
-- Untuk produksi publik, ganti dengan auth + policy per user.
-- =============================================================================

alter table public.tb_setting enable row level security;
alter table public.tb_pasar enable row level security;
alter table public.tb_produk enable row level security;
alter table public.tb_kategori_belanja enable row level security;
alter table public.tb_bakul enable row level security;
alter table public.tb_penjualan enable row level security;
alter table public.tb_belanja enable row level security;

drop policy if exists "rambakku_anon_all" on public.tb_setting;
drop policy if exists "rambakku_anon_all" on public.tb_pasar;
drop policy if exists "rambakku_anon_all" on public.tb_produk;
drop policy if exists "rambakku_anon_all" on public.tb_kategori_belanja;
drop policy if exists "rambakku_anon_all" on public.tb_bakul;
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

create policy "rambakku_anon_all" on public.tb_bakul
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