-- Sinkronkan produk standar (kolom: harga_jual, is_active)
insert into public.tb_produk (nama, harga_jual, is_active)
select 'Rambak Stik A', 3500, true
where not exists (select 1 from public.tb_produk where nama = 'Rambak Stik A');

insert into public.tb_produk (nama, harga_jual, is_active)
select 'Rambak Stik B', 7000, true
where not exists (select 1 from public.tb_produk where nama = 'Rambak Stik B');

update public.tb_produk set harga_jual = 3500, is_active = true
where nama = 'Rambak Stik A' and (harga_jual is distinct from 3500 or is_active is distinct from true);

update public.tb_produk set harga_jual = 7000, is_active = true
where nama = 'Rambak Stik B' and (harga_jual is distinct from 7000 or is_active is distinct from true);