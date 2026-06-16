create extension if not exists "pgcrypto";

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  nama text not null unique,
  warna text default '#dbeafe',
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  harga numeric(14, 2) not null check (harga >= 0),
  stok integer not null default 0 check (stok >= 0),
  stok_minimum integer not null default 5 check (stok_minimum >= 0),
  kategori text not null,
  gambar_url text,
  barcode text,
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  kasir_id uuid references auth.users(id),
  total numeric(14, 2) not null check (total >= 0),
  metode_bayar text not null check (metode_bayar in ('tunai', 'qris', 'transfer')),
  status text not null default 'paid' check (status in ('draft', 'paid', 'void')),
  created_at timestamptz not null default now()
);

create table if not exists public.transaction_items (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid not null references public.transactions(id) on delete cascade,
  product_id uuid not null references public.products(id),
  qty integer not null check (qty > 0),
  harga_satuan numeric(14, 2) not null check (harga_satuan >= 0),
  subtotal numeric(14, 2) not null check (subtotal >= 0)
);

alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.transactions enable row level security;
alter table public.transaction_items enable row level security;

create policy "Allow anonymous read categories"
on public.categories for select
to anon
using (true);

create policy "Authenticated users can read categories"
on public.categories for select
to authenticated
using (true);

create policy "Authenticated users can manage categories"
on public.categories for all
to authenticated
using (true)
with check (true);

create policy "Allow anonymous read products"
on public.products for select
to anon
using (true);

create policy "Authenticated users can read products"
on public.products for select
to authenticated
using (true);

create policy "Authenticated users can manage products"
on public.products for all
to authenticated
using (true)
with check (true);

create policy "Allow anonymous insert products"
on public.products for insert
to anon
with check (true);

create policy "Allow anonymous update products"
on public.products for update
to anon
using (true)
with check (true);

create policy "Allow anonymous delete products"
on public.products for delete
to anon
using (true);

create policy "Authenticated users can read transactions"
on public.transactions for select
to authenticated
using (true);

create policy "Authenticated users can insert transactions"
on public.transactions for insert
to authenticated
with check (auth.uid() = kasir_id);

create policy "Allow anonymous insert transactions"
on public.transactions for insert
to anon
with check (true);

create policy "Authenticated users can read transaction items"
on public.transaction_items for select
to authenticated
using (true);

create policy "Authenticated users can insert transaction items"
on public.transaction_items for insert
to authenticated
with check (true);

create policy "Allow anonymous read transaction items"
on public.transaction_items for select
to anon
using (true);

create policy "Allow anonymous insert transaction items"
on public.transaction_items for insert
to anon
with check (true);

create or replace function public.create_paid_transaction(
  p_items jsonb,
  p_total numeric,
  p_metode_bayar text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_transaction_id uuid;
  v_item jsonb;
begin
  insert into public.transactions (kasir_id, total, metode_bayar, status)
  values (auth.uid(), p_total, p_metode_bayar, 'paid')
  returning id into v_transaction_id;

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    insert into public.transaction_items (
      transaction_id,
      product_id,
      qty,
      harga_satuan,
      subtotal
    )
    values (
      v_transaction_id,
      (v_item->>'product_id')::uuid,
      (v_item->>'qty')::integer,
      (v_item->>'harga_satuan')::numeric,
      (v_item->>'subtotal')::numeric
    );

    update public.products
    set stok = greatest(0, stok - (v_item->>'qty')::integer)
    where id = (v_item->>'product_id')::uuid;
  end loop;

  return v_transaction_id;
end;
$$;

create or replace view public.business_summary as
select
  coalesce(sum(t.total) filter (where t.created_at::date = current_date), 0) as omset_hari_ini,
  count(t.id) filter (where t.created_at::date = current_date) as transaksi_hari_ini,
  coalesce(avg(t.total) filter (where t.created_at::date = current_date), 0) as rata_rata_transaksi,
  (
    select metode_bayar
    from public.transactions
    where created_at::date = current_date
    group by metode_bayar
    order by count(*) desc
    limit 1
  ) as metode_bayar_terbanyak,
  (
    select jsonb_agg(row_to_json(p))
    from (
      select id, nama, stok, stok_minimum
      from public.products
      where stok <= stok_minimum
      order by stok asc
      limit 10
    ) p
  ) as stok_rendah,
  (
    select jsonb_agg(row_to_json(b))
    from (
      select p.nama, sum(ti.qty) as qty_terjual, sum(ti.subtotal) as total_omset
      from public.transaction_items ti
      join public.products p on p.id = ti.product_id
      group by p.nama
      order by qty_terjual desc
      limit 10
    ) b
  ) as produk_terlaris
from public.transactions t;
