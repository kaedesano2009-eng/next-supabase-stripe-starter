-- =====================================================================
-- CMS foundation（コンテンツ管理の基盤）— 標準 §30
-- 下書き → 確認依頼 → 承認／差し戻し → 公開（公開予約可）→ 非公開。変更履歴はリビジョンで保持。
--   * 確認依頼以降のリビジョンは内容を変更できない（修正は新しいリビジョンで行う）
--   * 状態遷移は DB 関数のみで行う（直接 UPDATE で状態を変えられない）
--   * 重要な種別（PLAN_PUBLIC / LEGAL / CAMPAIGN）は作成者と別の承認者が必須
--   * 公開予約は publish_at で表現し、閲覧用ビューが現在時刻で判定する（スケジューラ不要）
--   * 既存会員の契約条件（membership_plan_versions）とは分離する。PLAN_PUBLIC は公開用の説明文のみ
-- =====================================================================

create type public.content_type as enum (
  'NEWS', 'FAQ', 'FACILITY', 'SERVICE', 'PLAN_PUBLIC', 'HOURS', 'STAFF', 'CAREERS',
  'PHOTO', 'CAMPAIGN', 'BOOKING_STATUS', 'LEGAL'
);
create type public.revision_status as enum ('DRAFT', 'IN_REVIEW', 'CHANGES_REQUESTED', 'APPROVED', 'PUBLISHED', 'SUPERSEDED');

-- 重要な種別（承認は作成者以外が必須）
create or replace function private.cms_is_critical(t public.content_type) returns boolean
language sql immutable set search_path = '' as $$
  select t in ('PLAN_PUBLIC', 'LEGAL', 'CAMPAIGN');
$$;

create table public.content_items (
  id uuid primary key default gen_random_uuid(),
  type public.content_type not null,
  slug text not null check (slug ~ '^[a-z0-9][a-z0-9-]{0,79}$'),
  locale text not null check (locale in ('ja', 'en')),
  sort_order integer not null default 0,
  is_published boolean not null default false,
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (type, slug, locale)
);
create trigger content_items_updated before update on public.content_items for each row execute function private.set_updated_at();

create table public.content_revisions (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.content_items (id) on delete restrict,
  revision_no integer not null check (revision_no > 0),
  status public.revision_status not null default 'DRAFT',
  title text not null check (char_length(title) between 1 and 200),
  -- 本文は構造化データ（段落・リスト等）。HTML は保存しない（表示時にエスケープされる）
  body jsonb not null default '{}'::jsonb check (pg_column_size(body) <= 65536),
  change_note text check (char_length(change_note) <= 500),
  author_id uuid not null references auth.users (id),
  submitted_at timestamptz,
  reviewed_by uuid references auth.users (id),
  reviewed_at timestamptz,
  review_note text check (char_length(review_note) <= 1000),
  publish_at timestamptz,
  published_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (item_id, revision_no),
  check (status <> 'PUBLISHED' or (publish_at is not null and published_by is not null)),
  check (status not in ('APPROVED', 'PUBLISHED') or reviewed_by is not null)
);
create index content_revisions_item_idx on public.content_revisions (item_id, revision_no desc);
create index content_revisions_status_idx on public.content_revisions (status, publish_at);
create trigger content_revisions_updated before update on public.content_revisions for each row execute function private.set_updated_at();

-- 直接 UPDATE の制限: 状態遷移は関数経由のみ。確認依頼以降は内容を変更できない
create or replace function private.cms_guard_revision() returns trigger
language plpgsql set search_path = '' as $$
begin
  if tg_op = 'DELETE' then
    if old.status <> 'DRAFT' then raise exception 'only draft revisions can be deleted' using errcode = '42501'; end if;
    return old;
  end if;
  -- 状態遷移は SECURITY DEFINER の cms_* 関数（関数所有者のロールで実行）からのみ許可する。
  -- 利用者のロール（anon / authenticated）や service_role からの直接 UPDATE では状態を変更できない。
  -- ※ セッション変数による判定は利用者が自ら設定できるため使用しない
  if current_user not in ('anon', 'authenticated', 'service_role') then
    return new;
  end if;
  if new.status is distinct from old.status or new.reviewed_by is distinct from old.reviewed_by
     or new.publish_at is distinct from old.publish_at or new.published_by is distinct from old.published_by
     or new.item_id <> old.item_id or new.revision_no <> old.revision_no or new.author_id <> old.author_id then
    raise exception 'status and workflow fields change only via cms_* functions' using errcode = '42501';
  end if;
  if old.status not in ('DRAFT', 'CHANGES_REQUESTED') then
    raise exception 'revision % is locked (status %)', old.id, old.status using errcode = '42501';
  end if;
  return new;
end $$;
create trigger content_revisions_guard before update or delete on public.content_revisions
  for each row execute function private.cms_guard_revision();

-- 公開中のコンテンツ（各項目について、公開済みかつ公開時刻を過ぎた最新リビジョン）
create view public.published_content with (security_invoker = true) as
select distinct on (r.item_id)
  i.id as item_id, i.type, i.slug, i.locale, i.sort_order, r.id as revision_id, r.revision_no,
  r.title, r.body, r.publish_at
from public.content_items i
join public.content_revisions r on r.item_id = i.id
where i.is_published and r.status = 'PUBLISHED' and r.publish_at <= now()
order by r.item_id, r.revision_no desc;

-- ---------------------------------------------------------------------
-- 権限判定
-- ---------------------------------------------------------------------
create or replace function private.cms_can_edit() returns boolean
language sql stable security definer set search_path = '' as $$
  select private.has_role(array['CONTENT_EDITOR', 'CONTENT_APPROVER']::public.app_role[]);
$$;
create or replace function private.cms_can_approve() returns boolean
language sql stable security definer set search_path = '' as $$
  select private.has_role(array['CONTENT_APPROVER']::public.app_role[]);
$$;
revoke all on function private.cms_can_edit(), private.cms_can_approve() from public;
grant execute on function private.cms_can_edit(), private.cms_can_approve() to authenticated, service_role;

-- ---------------------------------------------------------------------
-- 状態遷移関数（すべて監査ログに記録）
-- ---------------------------------------------------------------------
create or replace function public.cms_submit_for_review(p_revision_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare r public.content_revisions;
begin
  select * into r from public.content_revisions where id = p_revision_id for update;
  if not found then raise exception 'revision not found' using errcode = 'P0002'; end if;
  if not private.cms_can_edit() or r.author_id <> (select auth.uid()) then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  if r.status not in ('DRAFT', 'CHANGES_REQUESTED') then raise exception 'invalid transition from %', r.status using errcode = '22023'; end if;
  update public.content_revisions set status = 'IN_REVIEW', submitted_at = now() where id = p_revision_id;
  perform private.write_audit('cms.submit', 'content_revisions', p_revision_id::text, 'SUCCESS', null, '{}'::jsonb);
end $$;

create or replace function public.cms_review(p_revision_id uuid, p_approve boolean, p_note text default null) returns void
language plpgsql security definer set search_path = '' as $$
declare r public.content_revisions; t public.content_type;
begin
  select * into r from public.content_revisions where id = p_revision_id for update;
  if not found then raise exception 'revision not found' using errcode = 'P0002'; end if;
  select type into t from public.content_items where id = r.item_id;
  if not private.cms_can_approve() then raise exception 'not allowed' using errcode = '42501'; end if;
  if private.cms_is_critical(t) and r.author_id = (select auth.uid()) then
    raise exception 'critical content requires approval by someone other than the author' using errcode = '42501';
  end if;
  if r.status <> 'IN_REVIEW' then raise exception 'invalid transition from %', r.status using errcode = '22023'; end if;
  if not p_approve and coalesce(trim(p_note), '') = '' then raise exception 'a note is required when requesting changes' using errcode = '22023'; end if;
  update public.content_revisions
     set status = case when p_approve then 'APPROVED'::public.revision_status else 'CHANGES_REQUESTED'::public.revision_status end,
         reviewed_by = (select auth.uid()), reviewed_at = now(), review_note = p_note
   where id = p_revision_id;
  perform private.write_audit(case when p_approve then 'cms.approve' else 'cms.request_changes' end,
    'content_revisions', p_revision_id::text, 'SUCCESS', p_note, jsonb_build_object('type', t));
end $$;

-- 公開（p_publish_at が未来なら公開予約）。以前の公開リビジョンは SUPERSEDED に変わる（予約時刻の到来で切り替わるため、予約中は旧版が表示され続ける）
create or replace function public.cms_publish(p_revision_id uuid, p_publish_at timestamptz default now()) returns void
language plpgsql security definer set search_path = '' as $$
declare r public.content_revisions; t public.content_type;
begin
  select * into r from public.content_revisions where id = p_revision_id for update;
  if not found then raise exception 'revision not found' using errcode = 'P0002'; end if;
  select type into t from public.content_items where id = r.item_id;
  if not private.cms_can_approve() then raise exception 'not allowed' using errcode = '42501'; end if;
  if r.status <> 'APPROVED' then raise exception 'only approved revisions can be published (status %)', r.status using errcode = '22023'; end if;
  if p_publish_at is null or p_publish_at < now() - interval '1 minute' then raise exception 'publish_at must not be in the past' using errcode = '22023'; end if;
  update public.content_revisions set status = 'PUBLISHED', publish_at = p_publish_at, published_by = (select auth.uid())
   where id = p_revision_id;
  -- 予約公開でない場合のみ旧版を即時に置き換え済みとする（予約中は旧版を表示し続ける）
  if p_publish_at <= now() then
    update public.content_revisions set status = 'SUPERSEDED'
     where item_id = r.item_id and status = 'PUBLISHED' and id <> p_revision_id and revision_no < r.revision_no;
  end if;
  update public.content_items set is_published = true where id = r.item_id;
  perform private.write_audit('cms.publish', 'content_revisions', p_revision_id::text, 'SUCCESS', null,
    jsonb_build_object('type', t, 'publish_at', p_publish_at));
end $$;

create or replace function public.cms_unpublish(p_item_id uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not private.cms_can_approve() then raise exception 'not allowed' using errcode = '42501'; end if;
  if coalesce(trim(p_reason), '') = '' then raise exception 'reason is required' using errcode = '22023'; end if;
  update public.content_items set is_published = false where id = p_item_id;
  if not found then raise exception 'item not found' using errcode = 'P0002'; end if;
  perform private.write_audit('cms.unpublish', 'content_items', p_item_id::text, 'SUCCESS', p_reason, '{}'::jsonb);
end $$;

revoke all on function public.cms_submit_for_review(uuid), public.cms_review(uuid, boolean, text),
  public.cms_publish(uuid, timestamptz), public.cms_unpublish(uuid, text) from public, anon;
grant execute on function public.cms_submit_for_review(uuid), public.cms_review(uuid, boolean, text),
  public.cms_publish(uuid, timestamptz), public.cms_unpublish(uuid, text) to authenticated;

-- ---------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------
alter table public.content_items enable row level security;
alter table public.content_revisions enable row level security;

-- 公開: 公開中の項目と、公開時刻を過ぎた公開リビジョンのみ
create policy content_items_public_read on public.content_items for select to anon, authenticated using (is_published);
create policy content_revisions_public_read on public.content_revisions for select to anon, authenticated
  using (status = 'PUBLISHED' and publish_at <= now()
         and exists (select 1 from public.content_items i where i.id = item_id and i.is_published));

-- 編集者・承認者: 全件参照
create policy content_items_staff_read on public.content_items for select to authenticated using (private.cms_can_edit());
create policy content_revisions_staff_read on public.content_revisions for select to authenticated using (private.cms_can_edit());

-- 項目の作成: 編集者（作成者は本人）
create policy content_items_staff_insert on public.content_items for insert to authenticated
  with check (private.cms_can_edit() and created_by = (select auth.uid()) and not is_published);
-- 表示順の変更のみ（公開状態は関数で変更）
create policy content_items_staff_update on public.content_items for update to authenticated
  using (private.cms_can_edit()) with check (private.cms_can_edit());

-- リビジョンの作成: 本人を作成者とする下書きのみ
create policy content_revisions_staff_insert on public.content_revisions for insert to authenticated
  with check (private.cms_can_edit() and author_id = (select auth.uid()) and status = 'DRAFT'
              and reviewed_by is null and publish_at is null and published_by is null);
-- 下書き・差し戻し中の本人のリビジョンのみ編集可（状態の変更はトリガーで拒否）
create policy content_revisions_author_update on public.content_revisions for update to authenticated
  using (private.cms_can_edit() and author_id = (select auth.uid()) and status in ('DRAFT', 'CHANGES_REQUESTED'))
  with check (private.cms_can_edit() and author_id = (select auth.uid()));
create policy content_revisions_author_delete on public.content_revisions for delete to authenticated
  using (private.cms_can_edit() and author_id = (select auth.uid()) and status = 'DRAFT');

-- is_published の直接変更を禁止（公開・非公開は関数のみ）
create or replace function private.cms_guard_item() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.is_published is distinct from old.is_published
     and current_user in ('anon', 'authenticated', 'service_role') then
    raise exception 'publication state changes only via cms_* functions' using errcode = '42501';
  end if;
  if new.type <> old.type or new.created_by <> old.created_by then
    raise exception 'type and author are immutable' using errcode = '42501';
  end if;
  return new;
end $$;
create trigger content_items_guard before update on public.content_items for each row execute function private.cms_guard_item();
create trigger content_items_no_delete before delete on public.content_items for each row execute function private.reject_mutation();

grant select on public.content_items, public.content_revisions, public.published_content to anon;
revoke insert, update, delete on public.content_items, public.content_revisions from anon;
