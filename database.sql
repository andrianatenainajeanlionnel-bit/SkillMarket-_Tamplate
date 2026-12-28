create table if not exists services (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  category text not null,
  description text,
  seller_name text not null,
  seller_email text,
  seller_id uuid references auth.users(id),
  seller_net_price numeric not null,
  payment_link text not null,
  created_at timestamp with time zone default now()
);

create table if not exists wallets (
  user_id uuid primary key references auth.users(id),
  balance numeric default 0 not null
);

create table if not exists orders (
  id uuid default gen_random_uuid() primary key,
  service_title text not null,
  buyer_id uuid references auth.users(id),
  seller_id uuid references auth.users(id),
  seller_net_price numeric not null,
  commission numeric not null,
  total_paid numeric not null,
  payment_method text,
  transaction_ref text,
  status text default 'completed',
  created_at timestamp with time zone default now()
);

create table if not exists withdrawals (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id),
  user_email text,
  amount numeric not null,
  method text not null,
  account_details text not null,
  status text default 'pending',
  created_at timestamp with time zone default now()
);

create table if not exists app_settings (
  id int primary key default 1,
  admin_pin text default '123456',
  local_method_name text default 'Mobile Money / Bank Transfer',
  mvola_number text default '000 00 000 00',
  mvola_name text default 'OWNER NAME',
  airtm_tag text default '@owner',
  external_payment_link text default '',
  local_currency_symbol text default '',
  exchange_rate_mga int default 1
);

insert into app_settings (id) values (1) on conflict (id) do nothing;

alter table services enable row level security;
alter table wallets enable row level security;
alter table orders enable row level security;
alter table withdrawals enable row level security;
alter table app_settings enable row level security;

create policy "Public read services" on services for select using (true);
create policy "Auth insert services" on services for insert with check (auth.role() = 'authenticated');
create policy "All wallets" on wallets for all using (true) with check (true);
create policy "All orders" on orders for all using (true) with check (true);
create policy "All withdrawals" on withdrawals for all using (true) with check (true);
create policy "All settings" on app_settings for all using (true) with check (true);

create or replace function process_order(
  p_service_title text,
  p_seller_id uuid,
  p_net_price numeric,
  p_commission numeric,
  p_total_paid numeric,
  p_payment_method text default 'Local',
  p_transaction_ref text default ''
) returns void as $$
begin
  insert into orders (service_title, buyer_id, seller_id, seller_net_price, commission, total_paid, payment_method, transaction_ref)
  values (p_service_title, auth.uid(), p_seller_id, p_net_price, p_commission, p_total_paid, p_payment_method, p_transaction_ref);

  if p_seller_id is not null then
    insert into wallets (user_id, balance)
    values (p_seller_id, p_net_price)
    on conflict (user_id)
    do update set balance = wallets.balance + p_net_price;
  end if;
end;
$$ language plpgsql security definer;

create or replace function request_withdrawal(
  p_amount numeric,
  p_method text,
  p_account_details text
) returns void as $$
declare
  current_bal numeric;
begin
  select balance into current_bal from wallets where user_id = auth.uid();
  if current_bal is null or current_bal < p_amount then
    raise exception 'Insufficient balance';
  end if;

  update wallets set balance = balance - p_amount where user_id = auth.uid();

  insert into withdrawals (user_id, user_email, amount, method, account_details)
  values (auth.uid(), auth.email(), p_amount, p_method, p_account_details);
end;
$$ language plpgsql security definer;

grant usage on schema public to anon, authenticated;
grant all on all tables in schema public to anon, authenticated;
grant all on all sequences in schema public to anon, authenticated;
grant execute on all functions in schema public to anon, authenticated;
