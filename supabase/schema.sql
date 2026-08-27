-- ============================================================
-- Quanta - نظام إدارة المخازن
-- سكربت إنشاء قاعدة البيانات على Supabase (PostgreSQL)
-- طريقة الاستخدام: افتح مشروعك على supabase.com -> SQL Editor -> الصق هذا الملف كاملاً -> Run
-- ============================================================

create extension if not exists pgcrypto;

-- ------------------------------------------------------------
-- جدول المنتجات
-- ------------------------------------------------------------
create table if not exists products (
  id               uuid primary key default gen_random_uuid(),
  name             text not null,
  barcode          text unique,
  category         text,
  purchase_price   numeric(12,2) not null default 0,
  sale_price       numeric(12,2) not null default 0,
  stock_quantity   integer not null default 0 check (stock_quantity >= 0),
  min_alert_limit  integer not null default 0 check (min_alert_limit >= 0),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create index if not exists idx_products_barcode  on products (barcode);
create index if not exists idx_products_name     on products using gin (to_tsvector('simple', name));

-- ------------------------------------------------------------
-- جدول الحركات (الصادر والوارد)
-- ------------------------------------------------------------
create table if not exists transactions (
  id           uuid primary key default gen_random_uuid(),
  product_id   uuid not null references products (id) on delete cascade,
  type         text not null check (type in ('in', 'out')),
  quantity     integer not null check (quantity > 0),
  note         text,
  created_at   timestamptz not null default now()
);

create index if not exists idx_transactions_product_id  on transactions (product_id);
create index if not exists idx_transactions_created_at  on transactions (created_at desc);

-- ------------------------------------------------------------
-- دالة RPC ذرّية: تسجيل حركة صادر/وارد + تحديث الرصيد دفعة واحدة
-- تمنع نهائياً صرف كمية أكبر من الرصيد المتاح، حتى في حال حدوث
-- طلبات متزامنة من أكثر من جهاز في نفس اللحظة (لأنها تستخدم قفل صف
-- عبر "for update" داخل معاملة واحدة في قاعدة البيانات).
-- ------------------------------------------------------------
create or replace function create_transaction(
  p_product_id uuid,
  p_type       text,
  p_quantity   integer,
  p_note       text default null
) returns transactions
language plpgsql
security definer
as $$
declare
  v_current_stock integer;
  v_new_stock     integer;
  v_transaction   transactions;
begin
  if p_quantity <= 0 then
    raise exception 'الكمية يجب أن تكون أكبر من صفر';
  end if;

  if p_type not in ('in', 'out') then
    raise exception 'نوع الحركة غير صحيح';
  end if;

  -- قفل صف المنتج حتى نهاية المعاملة لمنع أي تعارض بين طلبات متزامنة
  select stock_quantity into v_current_stock
  from products
  where id = p_product_id
  for update;

  if not found then
    raise exception 'المنتج غير موجود';
  end if;

  if p_type = 'out' then
    if v_current_stock < p_quantity then
      raise exception
        'الكمية المطلوبة (%) أكبر من الرصيد المتاح (%)', p_quantity, v_current_stock;
    end if;
    v_new_stock := v_current_stock - p_quantity;
  else
    v_new_stock := v_current_stock + p_quantity;
  end if;

  update products
  set stock_quantity = v_new_stock,
      updated_at     = now()
  where id = p_product_id;

  insert into transactions (product_id, type, quantity, note)
  values (p_product_id, p_type, p_quantity, p_note)
  returning * into v_transaction;

  return v_transaction;
end;
$$;

-- ------------------------------------------------------------
-- Row Level Security
-- ملاحظة: السياسات أدناه مفتوحة بالكامل (لتسهيل التجربة والتطوير).
-- عند نشر التطبيق فعلياً، فعّل نظام مصادقة Supabase Auth وقيّد
-- هذه السياسات بحيث "using (auth.uid() is not null)" على الأقل،
-- أو حسب صلاحيات المستخدمين داخل شركتك.
-- ------------------------------------------------------------
alter table products     enable row level security;
alter table transactions enable row level security;

create policy "allow all on products"     on products     for all using (true) with check (true);
create policy "allow all on transactions" on transactions for all using (true) with check (true);

-- ------------------------------------------------------------
-- تفعيل التحديث اللحظي (Realtime) - اختياري
-- ------------------------------------------------------------
alter publication supabase_realtime add table products;
alter publication supabase_realtime add table transactions;
