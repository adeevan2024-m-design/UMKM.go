create type public.business_role as enum (
  'owner',
  'cashier',
  'warehouse',
  'purchasing'
);

create type public.payment_method as enum (
  'cash',
  'qris',
  'bank_transfer'
);

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  full_name text not null default '',
  created_at timestamptz not null default now()
);

create table public.businesses (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 2 and 120),
  business_type text not null default 'other',
  phone text not null default '',
  tax_status text not null default 'non_pkp'
    check (tax_status in ('pkp', 'non_pkp')),
  tax_rate numeric(5, 2) not null default 11.00
    check (tax_rate >= 0 and tax_rate <= 100),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now()
);

create table public.branches (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 120),
  address text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (business_id, name),
  unique (business_id, id)
);

create table public.business_memberships (
  business_id uuid not null references public.businesses (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  branch_id uuid,
  role public.business_role not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  primary key (business_id, user_id),
  foreign key (business_id, branch_id)
    references public.branches (business_id, id)
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  sku text not null,
  name text not null check (length(trim(name)) between 1 and 160),
  category text not null default 'Umum',
  unit text not null default 'pcs',
  cost_price numeric(18, 2) not null default 0 check (cost_price >= 0),
  sell_price numeric(18, 2) not null check (sell_price >= 0),
  minimum_stock numeric(18, 3) not null default 0 check (minimum_stock >= 0),
  tracks_inventory boolean not null default true,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (business_id, sku),
  unique (business_id, id)
);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 160),
  phone text not null default '',
  email text not null default '',
  address text not null default '',
  credit_limit numeric(18, 2) not null default 0 check (credit_limit >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (business_id, id)
);

create table public.suppliers (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 160),
  phone text not null default '',
  email text not null default '',
  address text not null default '',
  payment_terms_days integer not null default 0
    check (payment_terms_days between 0 and 365),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (business_id, id)
);

create table public.inventory_batches (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  branch_id uuid not null,
  product_id uuid not null,
  batch_code text not null,
  expiry_date date,
  quantity numeric(18, 3) not null default 0 check (quantity >= 0),
  unit_cost numeric(18, 2) not null check (unit_cost >= 0),
  created_at timestamptz not null default now(),
  foreign key (business_id, branch_id)
    references public.branches (business_id, id),
  foreign key (business_id, product_id)
    references public.products (business_id, id),
  unique (business_id, branch_id, product_id, batch_code),
  unique (business_id, id)
);

create index inventory_batches_fefo_idx
  on public.inventory_batches (business_id, branch_id, product_id, expiry_date);

create table public.stock_movements (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null,
  branch_id uuid not null,
  product_id uuid not null,
  batch_id uuid not null,
  movement_type text not null
    check (movement_type in ('receipt', 'sale', 'adjustment', 'return', 'transfer')),
  quantity_delta numeric(18, 3) not null check (quantity_delta <> 0),
  reference_id uuid,
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  foreign key (business_id, branch_id)
    references public.branches (business_id, id),
  foreign key (business_id, product_id)
    references public.products (business_id, id),
  foreign key (business_id, batch_id)
    references public.inventory_batches (business_id, id)
);

create table public.sales (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  branch_id uuid not null,
  customer_id uuid,
  invoice_number text not null,
  subtotal numeric(18, 2) not null check (subtotal >= 0),
  discount_amount numeric(18, 2) not null default 0 check (discount_amount >= 0),
  tax_amount numeric(18, 2) not null default 0 check (tax_amount >= 0),
  total_amount numeric(18, 2) not null check (total_amount >= 0),
  outstanding_amount numeric(18, 2) not null default 0
    check (outstanding_amount >= 0),
  status text not null default 'posted'
    check (status in ('posted', 'void')),
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  foreign key (business_id, branch_id)
    references public.branches (business_id, id),
  foreign key (business_id, customer_id)
    references public.customers (business_id, id),
  unique (business_id, invoice_number),
  unique (business_id, id)
);

create table public.sale_items (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null,
  sale_id uuid not null,
  product_id uuid,
  product_name text not null,
  unit text not null,
  quantity numeric(18, 3) not null check (quantity > 0),
  unit_price numeric(18, 2) not null check (unit_price >= 0),
  unit_cost numeric(18, 2) not null default 0 check (unit_cost >= 0),
  line_total numeric(18, 2) not null check (line_total >= 0),
  foreign key (business_id, sale_id)
    references public.sales (business_id, id) on delete cascade,
  foreign key (business_id, product_id)
    references public.products (business_id, id),
  unique (business_id, id)
);

create table public.sale_item_batches (
  business_id uuid not null,
  sale_item_id uuid not null,
  batch_id uuid not null,
  quantity numeric(18, 3) not null check (quantity > 0),
  primary key (sale_item_id, batch_id),
  foreign key (business_id, sale_item_id)
    references public.sale_items (business_id, id) on delete cascade,
  foreign key (business_id, batch_id)
    references public.inventory_batches (business_id, id)
);

create table public.sale_payments (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null,
  sale_id uuid not null,
  method public.payment_method not null,
  amount numeric(18, 2) not null check (amount > 0),
  reference text not null default '',
  manually_verified boolean not null default false,
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  foreign key (business_id, sale_id)
    references public.sales (business_id, id) on delete cascade
);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  branch_id uuid not null,
  description text not null check (length(trim(description)) between 1 and 240),
  amount numeric(18, 2) not null check (amount > 0),
  expense_date date not null default current_date,
  payment_method public.payment_method not null default 'cash',
  reference text not null default '',
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  foreign key (business_id, branch_id)
    references public.branches (business_id, id),
  unique (business_id, id)
);

create table public.chart_of_accounts (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  code text not null,
  name text not null,
  account_type text not null
    check (account_type in ('asset', 'liability', 'equity', 'revenue', 'expense')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (business_id, code),
  unique (business_id, id)
);

create table public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  branch_id uuid not null,
  entry_number text not null,
  source_type text not null,
  source_id uuid not null,
  memo text not null default '',
  entry_date date not null default current_date,
  posted_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  foreign key (business_id, branch_id)
    references public.branches (business_id, id),
  unique (business_id, entry_number),
  unique (business_id, source_type, source_id),
  unique (business_id, id)
);

create table public.journal_lines (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null,
  journal_entry_id uuid not null,
  account_id uuid not null,
  memo text not null default '',
  debit numeric(18, 2) not null default 0 check (debit >= 0),
  credit numeric(18, 2) not null default 0 check (credit >= 0),
  check ((debit > 0 and credit = 0) or (credit > 0 and debit = 0)),
  foreign key (business_id, journal_entry_id)
    references public.journal_entries (business_id, id) on delete cascade,
  foreign key (business_id, account_id)
    references public.chart_of_accounts (business_id, id)
);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  business_id uuid not null references public.businesses (id) on delete cascade,
  actor_id uuid references auth.users (id),
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.has_business_role(
  p_business_id uuid,
  p_roles text[] default array['owner', 'cashier', 'warehouse', 'purchasing']
)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.business_memberships m
    where m.business_id = p_business_id
      and m.user_id = auth.uid()
      and m.is_active
      and m.role::text = any (p_roles)
  );
$$;

revoke all on function public.has_business_role(uuid, text[]) from public;
grant execute on function public.has_business_role(uuid, text[]) to authenticated;

create or replace function public.has_business_branch_role(
  p_business_id uuid,
  p_branch_id uuid,
  p_roles text[]
)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
    from public.business_memberships m
    where m.business_id = p_business_id
      and m.user_id = auth.uid()
      and m.is_active
      and m.role::text = any (p_roles)
      and (
        m.role = 'owner'
        or m.branch_id is null
        or m.branch_id = p_branch_id
      )
  );
$$;

revoke all on function public.has_business_branch_role(uuid, uuid, text[])
  from public;
grant execute on function public.has_business_branch_role(uuid, uuid, text[])
  to authenticated;

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.profiles (id, email, full_name)
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data ->> 'full_name', '')
  )
  on conflict (id) do update
    set email = excluded.email,
        full_name = coalesce(nullif(excluded.full_name, ''), profiles.full_name);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert or update of email on auth.users
  for each row execute function public.handle_new_auth_user();

create or replace function public.create_business(
  p_name text,
  p_business_type text,
  p_phone text,
  p_tax_status text
)
returns uuid
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_business_id uuid;
  v_branch_id uuid;
  v_tax_status text := lower(trim(coalesce(p_tax_status, 'non_pkp')));
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;
  if length(trim(coalesce(p_name, ''))) < 2 then
    raise exception 'Business name must contain at least 2 characters'
      using errcode = '22023';
  end if;
  if v_tax_status not in ('pkp', 'non_pkp') then
    raise exception 'Invalid tax status' using errcode = '22023';
  end if;
  if exists (
    select 1 from public.business_memberships
    where user_id = v_user_id and is_active
  ) then
    raise exception 'An active business membership already exists'
      using errcode = '23505';
  end if;

  insert into public.businesses (
    name, business_type, phone, tax_status, created_by
  )
  values (
    trim(p_name),
    coalesce(nullif(trim(p_business_type), ''), 'other'),
    coalesce(trim(p_phone), ''),
    v_tax_status,
    v_user_id
  )
  returning id into v_business_id;

  insert into public.branches (business_id, name)
  values (v_business_id, 'Cabang Utama')
  returning id into v_branch_id;

  insert into public.business_memberships (
    business_id, user_id, branch_id, role
  )
  values (v_business_id, v_user_id, v_branch_id, 'owner');

  insert into public.chart_of_accounts (business_id, code, name, account_type)
  values
    (v_business_id, '1000', 'Kas', 'asset'),
    (v_business_id, '1010', 'Bank / QRIS', 'asset'),
    (v_business_id, '1100', 'Piutang Usaha', 'asset'),
    (v_business_id, '1200', 'Persediaan', 'asset'),
    (v_business_id, '2100', 'Utang Usaha', 'liability'),
    (v_business_id, '2200', 'PPN Keluaran', 'liability'),
    (v_business_id, '3000', 'Modal Pemilik', 'equity'),
    (v_business_id, '4000', 'Penjualan', 'revenue'),
    (v_business_id, '5000', 'Harga Pokok Penjualan', 'expense'),
    (v_business_id, '6000', 'Beban Operasional', 'expense');

  insert into public.audit_logs (
    business_id, actor_id, action, entity_type, entity_id
  )
  values (v_business_id, v_user_id, 'business.created', 'business', v_business_id);

  return v_business_id;
end;
$$;

revoke all on function public.create_business(text, text, text, text) from public;
grant execute on function public.create_business(text, text, text, text)
  to authenticated;

create or replace function public.create_product_with_stock(
  p_business_id uuid,
  p_branch_id uuid,
  p_sku text,
  p_name text,
  p_category text,
  p_unit text,
  p_cost_price numeric,
  p_sell_price numeric,
  p_minimum_stock numeric,
  p_tracks_inventory boolean,
  p_initial_quantity numeric,
  p_batch_code text,
  p_expiry_date date
)
returns uuid
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_product_id uuid;
  v_batch_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;
  if not public.has_business_role(
    p_business_id, array['owner', 'warehouse', 'purchasing']
  ) then
    raise exception 'You do not have permission to create products'
      using errcode = '42501';
  end if;
  if length(trim(coalesce(p_sku, ''))) = 0
      or length(trim(coalesce(p_name, ''))) < 1
      or length(trim(coalesce(p_unit, ''))) = 0
      or p_cost_price < 0
      or p_sell_price < 0
      or p_minimum_stock < 0
      or coalesce(p_initial_quantity, 0) < 0 then
    raise exception 'Product details or stock quantity are invalid'
      using errcode = '22023';
  end if;
  if p_initial_quantity > 0 and not p_tracks_inventory then
    raise exception 'Non-inventory products cannot have opening stock'
      using errcode = '22023';
  end if;
  if p_initial_quantity > 0 and (
    p_branch_id is null or not exists (
      select 1 from public.branches
      where id = p_branch_id
        and business_id = p_business_id
        and is_active
    )
  ) then
    raise exception 'An active branch is required for opening stock'
      using errcode = '22023';
  end if;
  if p_initial_quantity > 0 and not public.has_business_branch_role(
    p_business_id, p_branch_id, array['owner', 'warehouse', 'purchasing']
  ) then
    raise exception 'You do not have permission to change stock in this branch'
      using errcode = '42501';
  end if;

  insert into public.products (
    business_id, sku, name, category, unit, cost_price, sell_price,
    minimum_stock, tracks_inventory
  )
  values (
    p_business_id, trim(p_sku), trim(p_name),
    coalesce(nullif(trim(p_category), ''), 'Umum'),
    trim(p_unit), p_cost_price, p_sell_price,
    p_minimum_stock, p_tracks_inventory
  )
  returning id into v_product_id;

  if p_initial_quantity > 0 then
    insert into public.inventory_batches (
      business_id, branch_id, product_id, batch_code, expiry_date,
      quantity, unit_cost
    )
    values (
      p_business_id, p_branch_id, v_product_id,
      coalesce(nullif(trim(p_batch_code), ''), 'OPENING'),
      p_expiry_date, p_initial_quantity, p_cost_price
    )
    returning id into v_batch_id;

    insert into public.stock_movements (
      business_id, branch_id, product_id, batch_id, movement_type,
      quantity_delta, reference_id, created_by
    )
    values (
      p_business_id, p_branch_id, v_product_id, v_batch_id,
      'receipt', p_initial_quantity, v_product_id, v_user_id
    );
  end if;

  insert into public.audit_logs (
    business_id, actor_id, action, entity_type, entity_id
  )
  values (
    p_business_id, v_user_id, 'product.created', 'product', v_product_id
  );
  return v_product_id;
end;
$$;

revoke all on function public.create_product_with_stock(
  uuid, uuid, text, text, text, text, numeric, numeric, numeric,
  boolean, numeric, text, date
) from public;
grant execute on function public.create_product_with_stock(
  uuid, uuid, text, text, text, text, numeric, numeric, numeric,
  boolean, numeric, text, date
) to authenticated;

create or replace function public.receive_stock(
  p_business_id uuid,
  p_branch_id uuid,
  p_product_id uuid,
  p_batch_code text,
  p_expiry_date date,
  p_quantity numeric,
  p_unit_cost numeric
)
returns uuid
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_batch_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;
  if not public.has_business_branch_role(
    p_business_id, p_branch_id, array['owner', 'warehouse', 'purchasing']
  ) then
    raise exception 'You do not have permission to receive stock in this branch'
      using errcode = '42501';
  end if;
  if p_quantity is null or p_quantity <= 0
      or p_unit_cost is null or p_unit_cost < 0
      or length(trim(coalesce(p_batch_code, ''))) = 0 then
    raise exception 'Batch, quantity, and cost are required'
      using errcode = '22023';
  end if;
  if not exists (
    select 1 from public.products
    where business_id = p_business_id
      and id = p_product_id
      and is_active
      and tracks_inventory
  ) then
    raise exception 'Product is unavailable or does not track stock'
      using errcode = '22023';
  end if;

  insert into public.inventory_batches (
    business_id, branch_id, product_id, batch_code, expiry_date,
    quantity, unit_cost
  )
  values (
    p_business_id, p_branch_id, p_product_id, trim(p_batch_code),
    p_expiry_date, p_quantity, p_unit_cost
  )
  returning id into v_batch_id;

  insert into public.stock_movements (
    business_id, branch_id, product_id, batch_id, movement_type,
    quantity_delta, reference_id, created_by
  )
  values (
    p_business_id, p_branch_id, p_product_id, v_batch_id,
    'receipt', p_quantity, v_batch_id, v_user_id
  );
  insert into public.audit_logs (
    business_id, actor_id, action, entity_type, entity_id, details
  )
  values (
    p_business_id, v_user_id, 'stock.received', 'inventory_batch', v_batch_id,
    jsonb_build_object('quantity', p_quantity, 'product_id', p_product_id)
  );
  return v_batch_id;
end;
$$;

revoke all on function public.receive_stock(
  uuid, uuid, uuid, text, date, numeric, numeric
) from public;
grant execute on function public.receive_stock(
  uuid, uuid, uuid, text, date, numeric, numeric
) to authenticated;

create or replace function public.record_customer_payment(
  p_business_id uuid,
  p_sale_id uuid,
  p_method public.payment_method,
  p_amount numeric,
  p_reference text,
  p_manually_verified boolean
)
returns uuid
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_sale public.sales%rowtype;
  v_payment_id uuid;
  v_journal_id uuid;
  v_account_id uuid;
  v_receivable_account uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;
  if p_method is null or p_amount is null or p_amount <= 0 then
    raise exception 'Payment method and a positive amount are required'
      using errcode = '22023';
  end if;
  if p_method <> 'cash' and not coalesce(p_manually_verified, false) then
    raise exception 'Confirm that the digital payment was received'
      using errcode = '22023';
  end if;

  select * into v_sale
  from public.sales
  where id = p_sale_id
    and business_id = p_business_id
    and status = 'posted'
  for update;
  if not found or v_sale.outstanding_amount <= 0 then
    raise exception 'Sale has no outstanding balance'
      using errcode = '22023';
  end if;
  if not public.has_business_branch_role(
    p_business_id, v_sale.branch_id, array['owner', 'cashier']
  ) then
    raise exception 'You do not have permission to record this payment'
      using errcode = '42501';
  end if;
  if p_amount > v_sale.outstanding_amount then
    raise exception 'Payment exceeds the outstanding balance'
      using errcode = '22023';
  end if;

  insert into public.sale_payments (
    business_id, sale_id, method, amount, reference,
    manually_verified, created_by
  )
  values (
    p_business_id, p_sale_id, p_method, p_amount,
    coalesce(p_reference, ''), p_method = 'cash' or p_manually_verified,
    v_user_id
  )
  returning id into v_payment_id;

  update public.sales
  set outstanding_amount = outstanding_amount - p_amount
  where id = p_sale_id;

  select id into strict v_account_id
  from public.chart_of_accounts
  where business_id = p_business_id
    and code = case when p_method = 'cash' then '1000' else '1010' end;
  select id into strict v_receivable_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '1100';

  insert into public.journal_entries (
    business_id, branch_id, entry_number, source_type, source_id,
    memo, posted_by
  )
  values (
    p_business_id, v_sale.branch_id,
    'JP-' || left(replace(gen_random_uuid()::text, '-', ''), 16),
    'receivable_payment', v_payment_id,
    'Penerimaan piutang ' || v_sale.invoice_number, v_user_id
  )
  returning id into v_journal_id;

  insert into public.journal_lines (
    business_id, journal_entry_id, account_id, memo, debit
  )
  values (
    p_business_id, v_journal_id, v_account_id,
    'Penerimaan ' || p_method::text, p_amount
  );
  insert into public.journal_lines (
    business_id, journal_entry_id, account_id, memo, credit
  )
  values (
    p_business_id, v_journal_id, v_receivable_account,
    'Pelunasan piutang pelanggan', p_amount
  );
  return v_payment_id;
end;
$$;

revoke all on function public.record_customer_payment(
  uuid, uuid, public.payment_method, numeric, text, boolean
) from public;
grant execute on function public.record_customer_payment(
  uuid, uuid, public.payment_method, numeric, text, boolean
) to authenticated;
grant execute on function public.receive_stock(
  uuid, uuid, uuid, text, date, numeric, numeric
) to authenticated;



create or replace function public.record_sale(
  p_business_id uuid,
  p_branch_id uuid,
  p_customer_id uuid,
  p_discount_amount numeric,
  p_items jsonb,
  p_payments jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_item jsonb;
  v_payment jsonb;
  v_product public.products%rowtype;
  v_batch public.inventory_batches%rowtype;
  v_business public.businesses%rowtype;
  v_sale_id uuid;
  v_sale_item_id uuid;
  v_journal_id uuid;
  v_invoice_number text;
  v_product_id uuid;
  v_quantity numeric(18, 3);
  v_subtotal numeric(18, 2) := 0;
  v_cost_total numeric(18, 2) := 0;
  v_discount numeric(18, 2) := coalesce(p_discount_amount, 0);
  v_tax numeric(18, 2) := 0;
  v_total numeric(18, 2) := 0;
  v_paid numeric(18, 2) := 0;
  v_due numeric(18, 2) := 0;
  v_line_total numeric(18, 2);
  v_item_cost numeric(18, 2);
  v_remaining numeric(18, 3);
  v_from_batch numeric(18, 3);
  v_available numeric(18, 3);
  v_method public.payment_method;
  v_amount numeric(18, 2);
  v_payment_summary record;
  v_reference text;
  v_confirmed boolean;
  v_cash_account uuid;
  v_digital_account uuid;
  v_receivable_account uuid;
  v_inventory_account uuid;
  v_revenue_account uuid;
  v_tax_account uuid;
  v_cogs_account uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;
  if not public.has_business_branch_role(
    p_business_id, p_branch_id, array['owner', 'cashier']
  ) then
    raise exception 'You do not have permission to record sales'
      using errcode = '42501';
  end if;
  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'A sale must contain at least one item'
      using errcode = '22023';
  end if;
  if p_discount_amount is null or p_discount_amount < 0 then
    raise exception 'Discount must be zero or a positive amount'
      using errcode = '22023';
  end if;
  if p_payments is null or jsonb_typeof(p_payments) <> 'array' then
    raise exception 'Payments must be an array' using errcode = '22023';
  end if;
  if not exists (
    select 1 from public.branches
    where id = p_branch_id and business_id = p_business_id and is_active
  ) then
    raise exception 'Branch is not available in this business'
      using errcode = '22023';
  end if;

  select * into strict v_business
  from public.businesses where id = p_business_id;

  if p_customer_id is not null and not exists (
    select 1 from public.customers
    where id = p_customer_id
      and business_id = p_business_id
      and is_active
  ) then
    raise exception 'Customer does not belong to this business'
      using errcode = '22023';
  end if;

  for v_item in select value from jsonb_array_elements(p_items)
  loop
    begin
      v_product_id := (v_item ->> 'product_id')::uuid;
      v_quantity := (v_item ->> 'quantity')::numeric;
    exception when others then
      raise exception 'Each sale item needs a valid product and quantity'
        using errcode = '22023';
    end;
    if v_quantity is null or v_quantity <= 0 then
      raise exception 'Sale quantities must be positive' using errcode = '22023';
    end if;

    select * into v_product
    from public.products
    where id = v_product_id
      and business_id = p_business_id
      and is_active
    for update;
    if not found then
      raise exception 'A product is unavailable in this business'
        using errcode = '22023';
    end if;
    v_subtotal := v_subtotal + round(v_product.sell_price * v_quantity, 2);

    if v_product.tracks_inventory then
      select coalesce(sum(quantity), 0) into v_available
      from public.inventory_batches
      where business_id = p_business_id
        and branch_id = p_branch_id
        and product_id = v_product_id;
      if v_available < v_quantity then
        raise exception 'Insufficient stock for product %', v_product.name
          using errcode = '23514';
      end if;
    end if;
  end loop;

  if v_discount > v_subtotal then
    raise exception 'Discount cannot exceed subtotal' using errcode = '22023';
  end if;
  if v_business.tax_status = 'pkp' then
    v_tax := round((v_subtotal - v_discount) * v_business.tax_rate / 100, 2);
  end if;
  v_total := v_subtotal - v_discount + v_tax;

  for v_payment in select value from jsonb_array_elements(p_payments)
  loop
    begin
      v_method := (v_payment ->> 'method')::public.payment_method;
      v_amount := (v_payment ->> 'amount')::numeric;
    exception when others then
      raise exception 'Each payment needs a supported method and amount'
        using errcode = '22023';
    end;
    if v_amount is null or v_amount <= 0 then
      raise exception 'Payment amounts must be positive' using errcode = '22023';
    end if;
    v_confirmed := coalesce((v_payment ->> 'manually_verified')::boolean, false);
    if v_method in ('qris', 'bank_transfer') and not v_confirmed then
      raise exception 'Confirm digital payment was received before posting'
        using errcode = '22023';
    end if;
    v_paid := v_paid + v_amount;
  end loop;

  if v_paid > v_total then
    raise exception 'Payments cannot exceed the sale total'
      using errcode = '22023';
  end if;
  v_due := v_total - v_paid;
  if v_due > 0 and p_customer_id is null then
    raise exception 'Choose a customer before recording a receivable'
      using errcode = '22023';
  end if;

  v_invoice_number := 'U-' ||
    to_char(clock_timestamp(), 'YYYYMMDDHH24MISSMS') || '-' ||
    left(replace(gen_random_uuid()::text, '-', ''), 5);

  insert into public.sales (
    business_id, branch_id, customer_id, invoice_number, subtotal,
    discount_amount, tax_amount, total_amount, outstanding_amount, created_by
  )
  values (
    p_business_id, p_branch_id, p_customer_id, v_invoice_number, v_subtotal,
    v_discount, v_tax, v_total, v_due, v_user_id
  )
  returning id into v_sale_id;

  for v_item in select value from jsonb_array_elements(p_items)
  loop
    v_product_id := (v_item ->> 'product_id')::uuid;
    v_quantity := (v_item ->> 'quantity')::numeric;

    select * into strict v_product
    from public.products
    where id = v_product_id and business_id = p_business_id;

    v_line_total := round(v_product.sell_price * v_quantity, 2);
    v_item_cost := 0;

    insert into public.sale_items (
      business_id, sale_id, product_id, product_name, unit,
      quantity, unit_price, unit_cost, line_total
    )
    values (
      p_business_id, v_sale_id, v_product.id, v_product.name, v_product.unit,
      v_quantity, v_product.sell_price, v_product.cost_price, v_line_total
    )
    returning id into v_sale_item_id;

    if v_product.tracks_inventory then
      v_remaining := v_quantity;
      for v_batch in
        select *
        from public.inventory_batches
        where business_id = p_business_id
          and branch_id = p_branch_id
          and product_id = v_product_id
          and quantity > 0
        order by expiry_date nulls last, created_at, id
        for update
      loop
        exit when v_remaining <= 0;
        v_from_batch := least(v_batch.quantity, v_remaining);
        update public.inventory_batches
        set quantity = quantity - v_from_batch
        where id = v_batch.id;
        insert into public.sale_item_batches (
          business_id, sale_item_id, batch_id, quantity
        )
        values (
          p_business_id, v_sale_item_id, v_batch.id, v_from_batch
        );
        insert into public.stock_movements (
          business_id, branch_id, product_id, batch_id,
          movement_type, quantity_delta, reference_id, created_by
        )
        values (
          p_business_id, p_branch_id, v_product_id, v_batch.id,
          'sale', -v_from_batch, v_sale_id, v_user_id
        );
        v_item_cost := v_item_cost + round(v_from_batch * v_batch.unit_cost, 2);
        v_remaining := v_remaining - v_from_batch;
      end loop;
      if v_remaining > 0 then
        raise exception 'Stock changed while posting the sale'
          using errcode = '40001';
      end if;
      update public.sale_items set unit_cost = v_item_cost / v_quantity
      where id = v_sale_item_id;
      v_cost_total := v_cost_total + v_item_cost;
    end if;
  end loop;

  for v_payment in select value from jsonb_array_elements(p_payments)
  loop
    v_method := (v_payment ->> 'method')::public.payment_method;
    v_amount := (v_payment ->> 'amount')::numeric;
    v_reference := coalesce(v_payment ->> 'reference', '');
    v_confirmed := coalesce((v_payment ->> 'manually_verified')::boolean, false);
    insert into public.sale_payments (
      business_id, sale_id, method, amount, reference,
      manually_verified, created_by
    )
    values (
      p_business_id, v_sale_id, v_method, v_amount, v_reference,
      v_method = 'cash' or v_confirmed, v_user_id
    );
  end loop;

  select id into strict v_cash_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '1000';
  select id into strict v_digital_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '1010';
  select id into strict v_receivable_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '1100';
  select id into strict v_inventory_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '1200';
  select id into strict v_revenue_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '4000';
  select id into strict v_tax_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '2200';
  select id into strict v_cogs_account
  from public.chart_of_accounts
  where business_id = p_business_id and code = '5000';

  insert into public.journal_entries (
    business_id, branch_id, entry_number, source_type, source_id,
    memo, posted_by
  )
  values (
    p_business_id, p_branch_id,
    'J-' || replace(v_invoice_number, 'U-', ''),
    'sale', v_sale_id, 'Penjualan ' || v_invoice_number, v_user_id
  )
  returning id into v_journal_id;

  for v_payment_summary in
    select method, sum(amount) as amount
    from public.sale_payments
    where business_id = p_business_id and sale_id = v_sale_id
    group by method
  loop
    insert into public.journal_lines (
      business_id, journal_entry_id, account_id, memo, debit
    )
    values (
      p_business_id, v_journal_id,
      case when v_payment_summary.method = 'cash'
        then v_cash_account else v_digital_account end,
      'Pembayaran ' || v_payment_summary.method::text,
      v_payment_summary.amount
    );
  end loop;

  if v_due > 0 then
    insert into public.journal_lines (
      business_id, journal_entry_id, account_id, memo, debit
    )
    values (
      p_business_id, v_journal_id, v_receivable_account,
      'Piutang pelanggan', v_due
    );
  end if;

  if v_subtotal - v_discount > 0 then
    insert into public.journal_lines (
      business_id, journal_entry_id, account_id, memo, credit
    )
    values (
      p_business_id, v_journal_id, v_revenue_account,
      'Penjualan bersih', v_subtotal - v_discount
    );
  end if;

  if v_tax > 0 then
    insert into public.journal_lines (
      business_id, journal_entry_id, account_id, memo, credit
    )
    values (
      p_business_id, v_journal_id, v_tax_account, 'PPN keluaran', v_tax
    );
  end if;

  if v_cost_total > 0 then
    insert into public.journal_lines (
      business_id, journal_entry_id, account_id, memo, debit
    )
    values (
      p_business_id, v_journal_id, v_cogs_account, 'Harga pokok penjualan',
      v_cost_total
    );
    insert into public.journal_lines (
      business_id, journal_entry_id, account_id, memo, credit
    )
    values (
      p_business_id, v_journal_id, v_inventory_account, 'Pengurangan persediaan',
      v_cost_total
    );
  end if;

  insert into public.audit_logs (
    business_id, actor_id, action, entity_type, entity_id, details
  )
  values (
    p_business_id, v_user_id, 'sale.posted', 'sale', v_sale_id,
    jsonb_build_object('invoice_number', v_invoice_number, 'total', v_total)
  );

  return v_sale_id;
end;
$$;

create index sales_business_created_idx
  on public.sales (business_id, created_at desc);
create index sale_items_sale_idx
  on public.sale_items (business_id, sale_id);
create index customers_business_name_idx
  on public.customers (business_id, name);

alter table public.profiles enable row level security;
alter table public.businesses enable row level security;
alter table public.branches enable row level security;
alter table public.business_memberships enable row level security;
alter table public.products enable row level security;
alter table public.customers enable row level security;
alter table public.suppliers enable row level security;
alter table public.inventory_batches enable row level security;
alter table public.stock_movements enable row level security;
alter table public.sales enable row level security;
alter table public.sale_items enable row level security;
alter table public.sale_item_batches enable row level security;
alter table public.sale_payments enable row level security;
alter table public.expenses enable row level security;
alter table public.chart_of_accounts enable row level security;
alter table public.journal_entries enable row level security;
alter table public.journal_lines enable row level security;
alter table public.audit_logs enable row level security;

create policy "Profiles are visible to their owner"
  on public.profiles for select to authenticated using (id = auth.uid());
create policy "Profiles can be updated by their owner"
  on public.profiles for update to authenticated using (id = auth.uid())
  with check (id = auth.uid());

create policy "Members can read their businesses"
  on public.businesses for select to authenticated
  using (public.has_business_role(id));
create policy "Members can read assigned business branches"
  on public.branches for select to authenticated
  using (
    public.has_business_branch_role(
      business_id, id, array['owner', 'cashier', 'warehouse', 'purchasing']
    )
  );
create policy "Owners can manage business branches"
  on public.branches for all to authenticated
  using (public.has_business_role(business_id, array['owner']))
  with check (public.has_business_role(business_id, array['owner']));

create policy "Users can read their memberships"
  on public.business_memberships for select to authenticated
  using (
    user_id = auth.uid()
    or public.has_business_role(business_id, array['owner'])
  );
create policy "Owners can manage memberships"
  on public.business_memberships for all to authenticated
  using (public.has_business_role(business_id, array['owner']))
  with check (public.has_business_role(business_id, array['owner']));

create policy "Members can read products"
  on public.products for select to authenticated
  using (public.has_business_role(business_id));
create policy "Owners, warehouse, and purchasing can create products"
  on public.products for insert to authenticated
  with check (public.has_business_role(business_id, array['owner', 'warehouse', 'purchasing']));
create policy "Owners and warehouse can update products"
  on public.products for update to authenticated
  using (public.has_business_role(business_id, array['owner', 'warehouse']))
  with check (public.has_business_role(business_id, array['owner', 'warehouse']));

create policy "Members can read customers"
  on public.customers for select to authenticated
  using (public.has_business_role(business_id));
create policy "Owners and cashiers can create customers"
  on public.customers for insert to authenticated
  with check (public.has_business_role(business_id, array['owner', 'cashier']));
create policy "Owners and cashiers can update customers"
  on public.customers for update to authenticated
  using (public.has_business_role(business_id, array['owner', 'cashier']))
  with check (public.has_business_role(business_id, array['owner', 'cashier']));

create policy "Members can read suppliers"
  on public.suppliers for select to authenticated
  using (public.has_business_role(business_id));
create policy "Owners and purchasing can manage suppliers"
  on public.suppliers for all to authenticated
  using (public.has_business_role(business_id, array['owner', 'purchasing']))
  with check (public.has_business_role(business_id, array['owner', 'purchasing']));

create policy "Members can read inventory batches"
  on public.inventory_batches for select to authenticated
  using (
    public.has_business_branch_role(
      business_id, branch_id, array['owner', 'cashier', 'warehouse', 'purchasing']
    )
  );
create policy "Members can read stock movements"
  on public.stock_movements for select to authenticated
  using (
    public.has_business_branch_role(
      business_id, branch_id, array['owner', 'cashier', 'warehouse', 'purchasing']
    )
  );

create policy "Owners and cashiers can read sales"
  on public.sales for select to authenticated
  using (
    public.has_business_branch_role(
      business_id, branch_id, array['owner', 'cashier']
    )
  );
create policy "Owners and cashiers can read sale items"
  on public.sale_items for select to authenticated
  using (
    exists (
      select 1 from public.sales s
      where s.business_id = sale_items.business_id
        and s.id = sale_items.sale_id
        and public.has_business_branch_role(
          s.business_id, s.branch_id, array['owner', 'cashier']
        )
    )
  );
create policy "Owners and cashiers can read sale batch allocations"
  on public.sale_item_batches for select to authenticated
  using (
    exists (
      select 1
      from public.sale_items i
      join public.sales s
        on s.business_id = i.business_id and s.id = i.sale_id
      where i.business_id = sale_item_batches.business_id
        and i.id = sale_item_batches.sale_item_id
        and public.has_business_branch_role(
          s.business_id, s.branch_id, array['owner', 'cashier']
        )
    )
  );
create policy "Owners and cashiers can read sale payments"
  on public.sale_payments for select to authenticated
  using (
    exists (
      select 1 from public.sales s
      where s.business_id = sale_payments.business_id
        and s.id = sale_payments.sale_id
        and public.has_business_branch_role(
          s.business_id, s.branch_id, array['owner', 'cashier']
        )
    )
  );

create policy "Owners can manage expenses"
  on public.expenses for all to authenticated
  using (public.has_business_role(business_id, array['owner']))
  with check (public.has_business_role(business_id, array['owner']));
create policy "Members can read chart of accounts"
  on public.chart_of_accounts for select to authenticated
  using (public.has_business_role(business_id));
create policy "Owners can manage chart of accounts"
  on public.chart_of_accounts for all to authenticated
  using (public.has_business_role(business_id, array['owner']))
  with check (public.has_business_role(business_id, array['owner']));
create policy "Owners can read journal entries"
  on public.journal_entries for select to authenticated
  using (
    public.has_business_branch_role(
      business_id, branch_id, array['owner']
    )
  );
create policy "Owners can read journal lines"
  on public.journal_lines for select to authenticated
  using (public.has_business_role(business_id, array['owner']));
create policy "Owners can read audit logs"
  on public.audit_logs for select to authenticated
  using (public.has_business_role(business_id, array['owner']));

grant select, update on public.profiles to authenticated;
grant select on public.businesses to authenticated;
grant select, insert, update, delete on public.branches to authenticated;
grant select, insert, update, delete on public.business_memberships to authenticated;
grant select, insert, update on public.products to authenticated;
grant select, insert, update on public.customers to authenticated;
grant select, insert, update, delete on public.suppliers to authenticated;
grant select on public.inventory_batches, public.stock_movements to authenticated;
grant select on public.sales, public.sale_items, public.sale_item_batches,
  public.sale_payments to authenticated;
grant select, insert, update, delete on public.expenses to authenticated;
grant select, insert, update, delete on public.chart_of_accounts to authenticated;
grant select on public.journal_entries, public.journal_lines, public.audit_logs
  to authenticated;
grant execute on function public.record_sale(uuid, uuid, uuid, numeric, jsonb, jsonb)
  to authenticated;
revoke all on function public.record_sale(uuid, uuid, uuid, numeric, jsonb, jsonb)
  from public;
grant execute on function public.create_product_with_stock(
  uuid, uuid, text, text, text, text, numeric, numeric, numeric,
  boolean, numeric, text, date
) to authenticated;
grant execute on function public.record_customer_payment(
  uuid, uuid, public.payment_method, numeric, text, boolean
) to authenticated;
