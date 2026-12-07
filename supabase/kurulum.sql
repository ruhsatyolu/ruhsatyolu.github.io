-- =====================================================================
-- Ruhsat Yolu · Supabase kurulumu
-- Supabase panelinde: SQL Editor → New query → bu dosyanın tamamını
-- yapıştırın → Run. (İlk yöneticiyi tanımlamak için en alttaki 8. adıma bakın.)
-- Bir kez çalıştırmak yeterli. Tekrar çalıştırmak zarar vermez.
-- =====================================================================

-- 1) Uygulamaya girebilecek kişiler (ofisteki 8 kişi)
create table if not exists public.uyeler (
  email      text primary key,
  ad         text not null,
  gorev      text,
  yonetici   boolean not null default false,
  aktif      boolean not null default true,
  created_at timestamptz not null default now()
);

-- 2) Projeler: her proje tek satır; evraklar, malikler ve durumlar "veri" içinde
create table if not exists public.projeler (
  id          text primary key,
  veri        jsonb not null,
  surum       integer not null default 1,      -- aynı anda iki kişi kaydederse çakışmayı yakalar
  guncelleyen text,
  updated_at  timestamptz not null default now()
);

-- 3) Kim, ne zaman, neyi değiştirdi
create table if not exists public.gecmis (
  id       bigserial primary key,
  proje_id text,
  kim      text not null default (auth.jwt() ->> 'email'),
  ne       text not null,
  zaman    timestamptz not null default now()
);
alter table public.gecmis add column if not exists ad text;  -- ortak girişte seçilen kişi adı
create index if not exists gecmis_proje_idx on public.gecmis (proje_id, zaman desc);

-- 4) Yardımcı kontroller: giriş yapan kişi listede mi, yönetici mi?
create or replace function public.uye_mi() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.uyeler
    where lower(email) = lower(auth.jwt() ->> 'email') and aktif
  );
$$;

create or replace function public.yonetici_mi() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.uyeler
    where lower(email) = lower(auth.jwt() ->> 'email') and aktif and yonetici
  );
$$;

-- 5) Erişim kuralları: listede olmayan kimse hiçbir şey göremez
alter table public.uyeler   enable row level security;
alter table public.projeler enable row level security;
alter table public.gecmis   enable row level security;

drop policy if exists "uyeler_oku"      on public.uyeler;
drop policy if exists "uyeler_yonet"    on public.uyeler;
drop policy if exists "projeler_oku"    on public.projeler;
drop policy if exists "projeler_ekle"   on public.projeler;
drop policy if exists "projeler_guncel" on public.projeler;
drop policy if exists "projeler_sil"    on public.projeler;
drop policy if exists "gecmis_oku"      on public.gecmis;
drop policy if exists "gecmis_ekle"     on public.gecmis;

create policy "uyeler_oku"      on public.uyeler   for select to authenticated using (public.uye_mi());
create policy "uyeler_yonet"    on public.uyeler   for all    to authenticated using (public.yonetici_mi()) with check (public.yonetici_mi());
create policy "projeler_oku"    on public.projeler for select to authenticated using (public.uye_mi());
create policy "projeler_ekle"   on public.projeler for insert to authenticated with check (public.uye_mi());
create policy "projeler_guncel" on public.projeler for update to authenticated using (public.uye_mi()) with check (public.uye_mi());
create policy "projeler_sil"    on public.projeler for delete to authenticated using (public.yonetici_mi());
create policy "gecmis_oku"      on public.gecmis   for select to authenticated using (public.uye_mi());
create policy "gecmis_ekle"     on public.gecmis   for insert to authenticated with check (public.uye_mi() and kim = (auth.jwt() ->> 'email'));

-- Uygulamanın tablolara ulaşabilmesi için izin (kurallar yukarıda; listede olmayan yine göremez)
grant select, insert, update, delete on public.uyeler, public.projeler, public.gecmis to authenticated;
grant usage, select on sequence public.gecmis_id_seq to authenticated;
grant all on public.uyeler, public.projeler, public.gecmis to service_role;   -- uye-yonet fonksiyonu için
grant usage, select on sequence public.gecmis_id_seq to service_role;
revoke all on public.uyeler, public.projeler, public.gecmis from anon;
revoke execute on function public.uye_mi(), public.yonetici_mi() from public, anon;
grant execute on function public.uye_mi(), public.yonetici_mi() to authenticated;

-- 6) Belgeler için gizli dosya alanı (herkese açık değil, en fazla 20 MB, sadece PDF ve fotoğraf)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('belgeler', 'belgeler', false, 20971520, array['application/pdf','image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "belge_oku"  on storage.objects;
drop policy if exists "belge_ekle" on storage.objects;
drop policy if exists "belge_sil"  on storage.objects;
create policy "belge_oku"  on storage.objects for select to authenticated using (bucket_id = 'belgeler' and public.uye_mi());
create policy "belge_ekle" on storage.objects for insert to authenticated with check (bucket_id = 'belgeler' and public.uye_mi());
create policy "belge_sil"  on storage.objects for delete to authenticated using (bucket_id = 'belgeler' and public.yonetici_mi());

-- 7) Biri kaydedince diğer telefonlar anında güncellensin
do $$ begin
  alter publication supabase_realtime add table public.projeler;
exception when duplicate_object then null; end $$;

-- 8) İLK YÖNETİCİ: Authentication → Users bölümünden ilk kullanıcıyı ekledikten sonra
--    sadece aşağıdaki komutu çalıştırın; o ilk kullanıcı yönetici olur.
-- insert into public.uyeler (email, ad, gorev, yonetici)
-- select email, 'Yönetici', 'Yönetici', true from auth.users order by created_at limit 1
-- on conflict (email) do update set yonetici = true, aktif = true;
