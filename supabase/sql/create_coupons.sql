-- Run once in the Supabase SQL Editor. Coupons are shared and read-only for app users.
create table public.coupons (
	code text primary key check (code ~ '^[a-z0-9_-]{1,64}$'),
	discount_percentage smallint not null check (discount_percentage between 1 and 100),
	product_id bigint not null references public.products(id) on delete cascade
);

create index coupons_product_id_idx on public.coupons (product_id);

alter table public.coupons enable row level security;

revoke all on table public.coupons from anon, authenticated;
grant select on table public.coupons to anon, authenticated;
grant all on table public.coupons to service_role;

create policy "Anyone can read coupons"
	on public.coupons for select
	to anon, authenticated
	using (true);

-- Replace 123 with the target product ID:
-- insert into public.coupons (code, discount_percentage, product_id)
-- values ('boots20', 20, 123);
