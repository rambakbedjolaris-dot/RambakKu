-- Jalankan setelah schema.sql (tb_bakul + kolom bakul di tb_penjualan)

create table if not exists public.tb_bakul (
  id uuid primary key default gen_random_uuid(),
  pasar_id uuid references public.tb_pasar (id) on delete set null,
  pasar_nama text,
  nama text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.tb_penjualan add column if not exists bakul_id uuid references public.tb_bakul (id) on delete set null;
alter table public.tb_penjualan add column if not exists bakul_nama text;

-- Insert bakul by nama pasar (idempotent per pasar+nama)
insert into public.tb_bakul (pasar_id, pasar_nama, nama, is_active)
select p.id, p.nama, v.nama_bakul, true
from public.tb_pasar p
cross join (values
  ('Pasar Nusukan', 'Endang'),
  ('Pasar Nusukan', 'Maryati'),
  ('Pasar Nusukan', 'Sutrisno'),
  ('Pasar Gemblegan', 'Wagino'),
  ('Pasar Gemblegan', 'Tuminah'),
  ('Pasar Jongke', 'Joko'),
  ('Pasar Jongke', 'Suminah'),
  ('Pasar Kleco', 'Heri'),
  ('Pasar Kleco', 'Wati')
) as v(nama_pasar, nama_bakul)
where p.nama = v.nama_pasar
  and not exists (
    select 1 from public.tb_bakul b
    where b.pasar_id = p.id and b.nama = v.nama_bakul
  );